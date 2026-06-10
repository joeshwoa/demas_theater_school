-- Demas Theater School - Initial Schema
-- Enums
CREATE TYPE public.user_role AS ENUM ('admin', 'student');
CREATE TYPE public.wave_status AS ENUM ('draft', 'active', 'archived');
CREATE TYPE public.material_block_type AS ENUM ('image', 'video', 'link', 'richtext', 'pdf', 'composite');
CREATE TYPE public.attendance_status AS ENUM ('on_time', 'late', 'attended_no_credit', 'absent');
CREATE TYPE public.announcement_priority AS ENUM ('low', 'normal', 'high', 'urgent');

-- Helper: check admin role from JWT app_metadata
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT COALESCE(
    (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin',
    false
  );
$$;

-- Attendance points computation
CREATE OR REPLACE FUNCTION public.compute_attendance_points(
  p_minutes_late integer,
  p_default_points integer
)
RETURNS TABLE(status public.attendance_status, points integer)
LANGUAGE plpgsql
IMMUTABLE
AS $$
BEGIN
  IF p_minutes_late <= 0 THEN
    RETURN QUERY SELECT 'on_time'::public.attendance_status, p_default_points;
  ELSIF p_minutes_late < 30 THEN
    RETURN QUERY SELECT 'late'::public.attendance_status,
      GREATEST(0, ROUND(p_default_points * (1.0 - p_minutes_late / 30.0))::integer);
  ELSE
    RETURN QUERY SELECT 'attended_no_credit'::public.attendance_status, 0;
  END IF;
END;
$$;

-- Profiles
CREATE TABLE public.profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email text NOT NULL,
  full_name text,
  avatar_url text,
  qr_token uuid NOT NULL DEFAULT gen_random_uuid() UNIQUE,
  locale text NOT NULL DEFAULT 'ar',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- Invitation codes
CREATE TABLE public.invitation_codes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE,
  created_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  max_uses integer NOT NULL DEFAULT 1,
  uses_count integer NOT NULL DEFAULT 0,
  expires_at timestamptz,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE public.invitation_code_uses (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  invitation_code_id uuid NOT NULL REFERENCES public.invitation_codes(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  used_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (invitation_code_id, user_id)
);

-- Level templates
CREATE TABLE public.level_templates (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title_ar text NOT NULL,
  title_en text NOT NULL,
  description text,
  sort_order integer NOT NULL DEFAULT 0,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- Lesson templates
CREATE TABLE public.lesson_templates (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  level_id uuid NOT NULL REFERENCES public.level_templates(id) ON DELETE CASCADE,
  title_ar text NOT NULL,
  title_en text NOT NULL,
  description text,
  thumbnail_url text,
  duration_minutes integer NOT NULL DEFAULT 60,
  sort_order integer NOT NULL DEFAULT 0,
  default_attendance_points integer NOT NULL DEFAULT 10,
  tags text[] DEFAULT '{}',
  instructor_name text,
  instructor_avatar_url text,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- Lesson material blocks
CREATE TABLE public.lesson_material_blocks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  lesson_template_id uuid NOT NULL REFERENCES public.lesson_templates(id) ON DELETE CASCADE,
  sort_order integer NOT NULL DEFAULT 0,
  block_type public.material_block_type NOT NULL,
  payload jsonb NOT NULL DEFAULT '{}',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- Waves
CREATE TABLE public.waves (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  description text,
  status public.wave_status NOT NULL DEFAULT 'draft',
  started_at timestamptz,
  ended_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- Wave enrollments
CREATE TABLE public.wave_enrollments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  wave_id uuid NOT NULL REFERENCES public.waves(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  current_level_id uuid REFERENCES public.level_templates(id) ON DELETE SET NULL,
  enrolled_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (wave_id, user_id)
);

-- Helper: check enrollment in wave (after table exists)
CREATE OR REPLACE FUNCTION public.is_enrolled_in_wave(p_wave_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.wave_enrollments
    WHERE wave_id = p_wave_id AND user_id = auth.uid()
  );
$$;

-- Wave lessons (scheduled instances)
CREATE TABLE public.wave_lessons (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  wave_id uuid NOT NULL REFERENCES public.waves(id) ON DELETE CASCADE,
  lesson_template_id uuid NOT NULL REFERENCES public.lesson_templates(id) ON DELETE CASCADE,
  scheduled_at timestamptz NOT NULL,
  is_manually_unlocked boolean NOT NULL DEFAULT false,
  unlocked_at timestamptz,
  unlocked_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (wave_id, lesson_template_id)
);

-- Attendance records
CREATE TABLE public.attendance_records (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  wave_lesson_id uuid NOT NULL REFERENCES public.wave_lessons(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  scanned_at timestamptz NOT NULL DEFAULT now(),
  scanned_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  minutes_late integer NOT NULL DEFAULT 0,
  status public.attendance_status NOT NULL DEFAULT 'absent',
  attendance_points integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (wave_lesson_id, user_id)
);

-- Grade types
CREATE TABLE public.grade_types (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  wave_id uuid REFERENCES public.waves(id) ON DELETE CASCADE,
  name_ar text NOT NULL,
  name_en text NOT NULL,
  max_score numeric(10,2) NOT NULL DEFAULT 100,
  weight numeric(5,2) NOT NULL DEFAULT 1.0,
  is_primary boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- User grades
CREATE TABLE public.user_grades (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  wave_id uuid NOT NULL REFERENCES public.waves(id) ON DELETE CASCADE,
  grade_type_id uuid NOT NULL REFERENCES public.grade_types(id) ON DELETE CASCADE,
  wave_lesson_id uuid REFERENCES public.wave_lessons(id) ON DELETE SET NULL,
  score numeric(10,2) NOT NULL,
  notes text,
  graded_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  graded_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Announcements
CREATE TABLE public.announcements (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title_ar text NOT NULL,
  title_en text NOT NULL,
  body_ar text NOT NULL,
  body_en text NOT NULL,
  wave_id uuid REFERENCES public.waves(id) ON DELETE CASCADE,
  priority public.announcement_priority NOT NULL DEFAULT 'normal',
  published_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz,
  created_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Quizzes (optional)
CREATE TABLE public.quizzes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  lesson_template_id uuid NOT NULL REFERENCES public.lesson_templates(id) ON DELETE CASCADE,
  title_ar text NOT NULL DEFAULT '',
  title_en text NOT NULL DEFAULT '',
  time_limit_seconds integer NOT NULL DEFAULT 900,
  is_required boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE public.quiz_questions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  quiz_id uuid NOT NULL REFERENCES public.quizzes(id) ON DELETE CASCADE,
  question_ar text NOT NULL,
  question_en text NOT NULL,
  context_ar text,
  context_en text,
  sort_order integer NOT NULL DEFAULT 0,
  explanation_ar text,
  explanation_en text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE public.quiz_options (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  question_id uuid NOT NULL REFERENCES public.quiz_questions(id) ON DELETE CASCADE,
  option_ar text NOT NULL,
  option_en text NOT NULL,
  is_correct boolean NOT NULL DEFAULT false,
  sort_order integer NOT NULL DEFAULT 0
);

CREATE TABLE public.quiz_attempts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  quiz_id uuid NOT NULL REFERENCES public.quizzes(id) ON DELETE CASCADE,
  wave_id uuid NOT NULL REFERENCES public.waves(id) ON DELETE CASCADE,
  score numeric(10,2) NOT NULL DEFAULT 0,
  answers jsonb NOT NULL DEFAULT '[]',
  completed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- User score summary view
CREATE OR REPLACE VIEW public.user_score_summary
WITH (security_invoker = true)
AS
SELECT
  we.user_id,
  we.wave_id,
  COALESCE(SUM(ar.attendance_points), 0)::integer AS total_attendance_points,
  COALESCE(SUM(ug.score * gt.weight), 0)::numeric(10,2) AS total_grade_score,
  COALESCE(SUM(ar.attendance_points), 0)::numeric + COALESCE(SUM(ug.score * gt.weight), 0)::numeric AS overall_score
FROM public.wave_enrollments we
LEFT JOIN public.attendance_records ar ON ar.user_id = we.user_id
  AND ar.wave_lesson_id IN (SELECT id FROM public.wave_lessons WHERE wave_id = we.wave_id)
LEFT JOIN public.user_grades ug ON ug.user_id = we.user_id AND ug.wave_id = we.wave_id
LEFT JOIN public.grade_types gt ON gt.id = ug.grade_type_id
GROUP BY we.user_id, we.wave_id;

-- New user trigger
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.profiles (id, email, full_name, locale)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data ->> 'full_name', ''),
    COALESCE(NEW.raw_user_meta_data ->> 'locale', 'ar')
  );
  RETURN NEW;
END;
$$;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Attendance insert trigger: compute points
CREATE OR REPLACE FUNCTION public.handle_attendance_insert()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_default_points integer;
  v_result record;
BEGIN
  SELECT lt.default_attendance_points INTO v_default_points
  FROM public.wave_lessons wl
  JOIN public.lesson_templates lt ON lt.id = wl.lesson_template_id
  WHERE wl.id = NEW.wave_lesson_id;

  SELECT * INTO v_result
  FROM public.compute_attendance_points(NEW.minutes_late, COALESCE(v_default_points, 10));

  NEW.status := v_result.status;
  NEW.attendance_points := v_result.points;
  RETURN NEW;
END;
$$;

CREATE TRIGGER on_attendance_insert
  BEFORE INSERT ON public.attendance_records
  FOR EACH ROW EXECUTE FUNCTION public.handle_attendance_insert();

-- Updated_at trigger helper
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

CREATE TRIGGER profiles_updated_at BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER level_templates_updated_at BEFORE UPDATE ON public.level_templates
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER lesson_templates_updated_at BEFORE UPDATE ON public.lesson_templates
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER lesson_material_blocks_updated_at BEFORE UPDATE ON public.lesson_material_blocks
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER waves_updated_at BEFORE UPDATE ON public.waves
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- Indexes
CREATE INDEX idx_wave_enrollments_user ON public.wave_enrollments(user_id);
CREATE INDEX idx_wave_enrollments_wave ON public.wave_enrollments(wave_id);
CREATE INDEX idx_wave_lessons_wave ON public.wave_lessons(wave_id);
CREATE INDEX idx_wave_lessons_scheduled ON public.wave_lessons(scheduled_at);
CREATE INDEX idx_attendance_user ON public.attendance_records(user_id);
CREATE INDEX idx_attendance_wave_lesson ON public.attendance_records(wave_lesson_id);
CREATE INDEX idx_user_grades_user_wave ON public.user_grades(user_id, wave_id);
CREATE INDEX idx_lesson_templates_level ON public.lesson_templates(level_id);
CREATE INDEX idx_profiles_qr_token ON public.profiles(qr_token);

-- Enable RLS
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.invitation_codes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.invitation_code_uses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.level_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lesson_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lesson_material_blocks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.waves ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wave_enrollments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wave_lessons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attendance_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.grade_types ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_grades ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quizzes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_options ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_attempts ENABLE ROW LEVEL SECURITY;

-- RLS Policies: Profiles
CREATE POLICY "profiles_select_own_or_admin" ON public.profiles FOR SELECT
  USING (id = auth.uid() OR public.is_admin());
CREATE POLICY "profiles_update_own_or_admin" ON public.profiles FOR UPDATE
  USING (id = auth.uid() OR public.is_admin());
CREATE POLICY "profiles_insert_admin" ON public.profiles FOR INSERT
  WITH CHECK (public.is_admin() OR id = auth.uid());

-- Invitation codes
CREATE POLICY "invitation_codes_admin_all" ON public.invitation_codes FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "invitation_codes_validate" ON public.invitation_codes FOR SELECT
  USING (is_active = true AND (expires_at IS NULL OR expires_at > now()) AND uses_count < max_uses);

CREATE POLICY "invitation_code_uses_admin" ON public.invitation_code_uses FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "invitation_code_uses_own_insert" ON public.invitation_code_uses FOR INSERT
  WITH CHECK (user_id = auth.uid());

-- Level templates
CREATE POLICY "level_templates_read_all" ON public.level_templates FOR SELECT
  USING (auth.uid() IS NOT NULL);
CREATE POLICY "level_templates_admin_write" ON public.level_templates FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Lesson templates
CREATE POLICY "lesson_templates_read_all" ON public.lesson_templates FOR SELECT
  USING (auth.uid() IS NOT NULL);
CREATE POLICY "lesson_templates_admin_write" ON public.lesson_templates FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Material blocks
CREATE POLICY "material_blocks_read_enrolled" ON public.lesson_material_blocks FOR SELECT
  USING (
    public.is_admin() OR EXISTS (
      SELECT 1 FROM public.lesson_templates lt
      JOIN public.wave_lessons wl ON wl.lesson_template_id = lt.id
      JOIN public.wave_enrollments we ON we.wave_id = wl.wave_id
      WHERE lt.id = lesson_material_blocks.lesson_template_id
        AND we.user_id = auth.uid()
    )
  );
CREATE POLICY "material_blocks_admin_write" ON public.lesson_material_blocks FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Waves
CREATE POLICY "waves_read_enrolled_or_admin" ON public.waves FOR SELECT
  USING (public.is_admin() OR public.is_enrolled_in_wave(id));
CREATE POLICY "waves_admin_write" ON public.waves FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Wave enrollments
CREATE POLICY "wave_enrollments_read_own_or_admin" ON public.wave_enrollments FOR SELECT
  USING (user_id = auth.uid() OR public.is_admin());
CREATE POLICY "wave_enrollments_admin_write" ON public.wave_enrollments FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Wave lessons
CREATE POLICY "wave_lessons_read_enrolled_or_admin" ON public.wave_lessons FOR SELECT
  USING (public.is_admin() OR public.is_enrolled_in_wave(wave_id));
CREATE POLICY "wave_lessons_admin_write" ON public.wave_lessons FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Attendance
CREATE POLICY "attendance_read_own_or_admin" ON public.attendance_records FOR SELECT
  USING (user_id = auth.uid() OR public.is_admin());
CREATE POLICY "attendance_admin_insert" ON public.attendance_records FOR INSERT
  WITH CHECK (public.is_admin());
CREATE POLICY "attendance_admin_update" ON public.attendance_records FOR UPDATE
  USING (public.is_admin());
CREATE POLICY "attendance_admin_delete" ON public.attendance_records FOR DELETE
  USING (public.is_admin());

-- Grade types
CREATE POLICY "grade_types_read_auth" ON public.grade_types FOR SELECT
  USING (auth.uid() IS NOT NULL);
CREATE POLICY "grade_types_admin_write" ON public.grade_types FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

-- User grades
CREATE POLICY "user_grades_read_own_or_admin" ON public.user_grades FOR SELECT
  USING (user_id = auth.uid() OR public.is_admin());
CREATE POLICY "user_grades_admin_write" ON public.user_grades FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Announcements
CREATE POLICY "announcements_read" ON public.announcements FOR SELECT
  USING (
    public.is_admin()
    OR wave_id IS NULL
    OR public.is_enrolled_in_wave(wave_id)
  );
CREATE POLICY "announcements_admin_write" ON public.announcements FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Quizzes
CREATE POLICY "quizzes_read_auth" ON public.quizzes FOR SELECT USING (auth.uid() IS NOT NULL);
CREATE POLICY "quizzes_admin_write" ON public.quizzes FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "quiz_questions_read_auth" ON public.quiz_questions FOR SELECT USING (auth.uid() IS NOT NULL);
CREATE POLICY "quiz_questions_admin_write" ON public.quiz_questions FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "quiz_options_read_auth" ON public.quiz_options FOR SELECT USING (auth.uid() IS NOT NULL);
CREATE POLICY "quiz_options_admin_write" ON public.quiz_options FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "quiz_attempts_own_or_admin" ON public.quiz_attempts FOR ALL
  USING (user_id = auth.uid() OR public.is_admin())
  WITH CHECK (user_id = auth.uid() OR public.is_admin());

-- Storage buckets
INSERT INTO storage.buckets (id, name, public, file_size_limit)
VALUES
  ('lesson-media', 'lesson-media', true, 52428800),
  ('avatars', 'avatars', true, 5242880),
  ('pdfs', 'pdfs', false, 52428800)
ON CONFLICT (id) DO NOTHING;

-- Storage policies
CREATE POLICY "lesson_media_public_read" ON storage.objects FOR SELECT
  USING (bucket_id = 'lesson-media');
CREATE POLICY "lesson_media_admin_write" ON storage.objects FOR INSERT
  WITH CHECK (bucket_id = 'lesson-media' AND public.is_admin());
CREATE POLICY "lesson_media_admin_update" ON storage.objects FOR UPDATE
  USING (bucket_id = 'lesson-media' AND public.is_admin());
CREATE POLICY "lesson_media_admin_delete" ON storage.objects FOR DELETE
  USING (bucket_id = 'lesson-media' AND public.is_admin());

CREATE POLICY "avatars_public_read" ON storage.objects FOR SELECT
  USING (bucket_id = 'avatars');
CREATE POLICY "avatars_own_upload" ON storage.objects FOR INSERT
  WITH CHECK (bucket_id = 'avatars' AND (auth.uid()::text = (storage.foldername(name))[1] OR public.is_admin()));
CREATE POLICY "avatars_own_update" ON storage.objects FOR UPDATE
  USING (bucket_id = 'avatars' AND (auth.uid()::text = (storage.foldername(name))[1] OR public.is_admin()));
CREATE POLICY "avatars_own_delete" ON storage.objects FOR DELETE
  USING (bucket_id = 'avatars' AND (auth.uid()::text = (storage.foldername(name))[1] OR public.is_admin()));

CREATE POLICY "pdfs_auth_read" ON storage.objects FOR SELECT
  USING (bucket_id = 'pdfs' AND auth.uid() IS NOT NULL);
CREATE POLICY "pdfs_admin_write" ON storage.objects FOR INSERT
  WITH CHECK (bucket_id = 'pdfs' AND public.is_admin());
CREATE POLICY "pdfs_admin_update" ON storage.objects FOR UPDATE
  USING (bucket_id = 'pdfs' AND public.is_admin());
CREATE POLICY "pdfs_admin_delete" ON storage.objects FOR DELETE
  USING (bucket_id = 'pdfs' AND public.is_admin());

-- RPC: validate and use invitation code
CREATE OR REPLACE FUNCTION public.use_invitation_code(p_code text, p_user_id uuid)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_invite record;
BEGIN
  SELECT * INTO v_invite FROM public.invitation_codes
  WHERE code = p_code AND is_active = true
    AND (expires_at IS NULL OR expires_at > now())
    AND uses_count < max_uses
  FOR UPDATE;

  IF NOT FOUND THEN
    RETURN false;
  END IF;

  UPDATE public.invitation_codes SET uses_count = uses_count + 1 WHERE id = v_invite.id;
  INSERT INTO public.invitation_code_uses (invitation_code_id, user_id)
  VALUES (v_invite.id, p_user_id)
  ON CONFLICT DO NOTHING;

  RETURN true;
END;
$$;

-- RPC: record attendance by QR token
CREATE OR REPLACE FUNCTION public.record_attendance_by_qr(
  p_qr_token uuid,
  p_wave_lesson_id uuid
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id uuid;
  v_scheduled_at timestamptz;
  v_minutes_late integer;
  v_record public.attendance_records%ROWTYPE;
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;

  SELECT id INTO v_user_id FROM public.profiles WHERE qr_token = p_qr_token;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('success', false, 'error', 'invalid_qr');
  END IF;

  SELECT scheduled_at INTO v_scheduled_at FROM public.wave_lessons WHERE id = p_wave_lesson_id;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('success', false, 'error', 'invalid_lesson');
  END IF;

  v_minutes_late := GREATEST(0, EXTRACT(EPOCH FROM (now() - v_scheduled_at)) / 60)::integer;

  INSERT INTO public.attendance_records (wave_lesson_id, user_id, scanned_by, minutes_late)
  VALUES (p_wave_lesson_id, v_user_id, auth.uid(), v_minutes_late)
  RETURNING * INTO v_record;

  RETURN jsonb_build_object(
    'success', true,
    'status', v_record.status,
    'attendance_points', v_record.attendance_points,
    'minutes_late', v_record.minutes_late,
    'user_id', v_user_id
  );
EXCEPTION
  WHEN unique_violation THEN
    RETURN jsonb_build_object('success', false, 'error', 'already_recorded');
END;
$$;

-- Grant execute on functions
GRANT EXECUTE ON FUNCTION public.use_invitation_code(text, uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.record_attendance_by_qr(uuid, uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.is_admin() TO authenticated;
GRANT EXECUTE ON FUNCTION public.is_enrolled_in_wave(uuid) TO authenticated;
