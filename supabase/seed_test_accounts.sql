-- Test accounts seed (remove with seed_remove_test_accounts.sql when done testing)
-- Password for all test users documented below.

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Fixed IDs for easy cleanup
-- Admin:  11111111-1111-4111-8111-111111111101
-- Student1: 11111111-1111-4111-8111-111111111102
-- Student2: 11111111-1111-4111-8111-111111111103
-- Student3: 11111111-1111-4111-8111-111111111104

CREATE OR REPLACE FUNCTION public._seed_test_auth_user(
  p_id uuid,
  p_email text,
  p_password text,
  p_full_name text,
  p_role text DEFAULT NULL
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth, extensions
AS $$
DECLARE
  v_meta jsonb := jsonb_build_object(
    'provider', 'email',
    'providers', jsonb_build_array('email')
  );
BEGIN
  IF p_role IS NOT NULL THEN
    v_meta := v_meta || jsonb_build_object('role', p_role);
  END IF;

  INSERT INTO auth.users (
    instance_id,
    id,
    aud,
    role,
    email,
    encrypted_password,
    email_confirmed_at,
    raw_app_meta_data,
    raw_user_meta_data,
    created_at,
    updated_at,
    confirmation_token,
    email_change,
    email_change_token_new,
    recovery_token,
    is_sso_user,
    is_anonymous
  ) VALUES (
    '00000000-0000-0000-0000-000000000000',
    p_id,
    'authenticated',
    'authenticated',
    p_email,
    crypt(p_password, gen_salt('bf')),
    now(),
    v_meta,
    jsonb_build_object('full_name', p_full_name, 'locale', 'ar'),
    now(),
    now(),
    '',
    '',
    '',
    '',
    false,
    false
  )
  ON CONFLICT (id) DO NOTHING;

  INSERT INTO auth.identities (
    id,
    user_id,
    identity_data,
    provider,
    provider_id,
    last_sign_in_at,
    created_at,
    updated_at
  ) VALUES (
    gen_random_uuid(),
    p_id,
    jsonb_build_object('sub', p_id::text, 'email', p_email),
    'email',
    p_id::text,
    now(),
    now(),
    now()
  )
  ON CONFLICT DO NOTHING;
END;
$$;

SELECT public._seed_test_auth_user(
  '11111111-1111-4111-8111-111111111101',
  'admin@demas.test',
  'DemasAdmin123!',
  'Test Admin',
  'admin'
);
SELECT public._seed_test_auth_user(
  '11111111-1111-4111-8111-111111111102',
  'student1@demas.test',
  'DemasTest123!',
  'Student One'
);
SELECT public._seed_test_auth_user(
  '11111111-1111-4111-8111-111111111103',
  'student2@demas.test',
  'DemasTest123!',
  'Student Two'
);
SELECT public._seed_test_auth_user(
  '11111111-1111-4111-8111-111111111104',
  'student3@demas.test',
  'DemasTest123!',
  'Student Three'
);

DROP FUNCTION public._seed_test_auth_user(uuid, text, text, text, text);

-- Level + wave + lesson
INSERT INTO public.level_templates (id, title_ar, title_en, description, sort_order)
VALUES (
  '22222222-2222-4222-8222-222222222201',
  'المستوى الأول',
  'Level 1',
  'Test level for scoring and attendance',
  1
)
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.waves (id, name, description, status, started_at)
VALUES (
  '22222222-2222-4222-8222-222222222202',
  'Test Wave 2026',
  'Wave for QA testing — safe to delete',
  'active',
  now()
)
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.lesson_templates (
  id, level_id, title_ar, title_en, description,
  duration_minutes, sort_order, default_attendance_points, grading_enabled
)
VALUES (
  '22222222-2222-4222-8222-222222222203',
  '22222222-2222-4222-8222-222222222201',
  'درس تجريبي',
  'Test Lesson',
  'Lesson for score and attendance testing',
  60, 1, 10, true
)
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.wave_lessons (id, wave_id, lesson_template_id, scheduled_at, is_manually_unlocked, unlocked_at)
VALUES (
  '22222222-2222-4222-8222-222222222204',
  '22222222-2222-4222-8222-222222222202',
  '22222222-2222-4222-8222-222222222203',
  now() - interval '1 day',
  true,
  now()
)
ON CONFLICT (id) DO NOTHING;

-- Skill categories
INSERT INTO public.score_categories (id, name_ar, name_en, max_score, weight, sort_order)
VALUES
  ('33333333-3333-4333-8333-333333333301', 'الحركة', 'Movement', 10, 1.0, 1),
  ('33333333-3333-4333-8333-333333333302', 'رد الفعل', 'Reaction', 10, 1.0, 2),
  ('33333333-3333-4333-8333-333333333303', 'الإبداع', 'Creativity', 10, 1.0, 3)
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.lesson_template_categories (lesson_template_id, category_id)
VALUES
  ('22222222-2222-4222-8222-222222222203', '33333333-3333-4333-8333-333333333301'),
  ('22222222-2222-4222-8222-222222222203', '33333333-3333-4333-8333-333333333302')
ON CONFLICT DO NOTHING;

-- Enroll students
INSERT INTO public.wave_enrollments (wave_id, user_id, current_level_id)
VALUES
  ('22222222-2222-4222-8222-222222222202', '11111111-1111-4111-8111-111111111102', '22222222-2222-4222-8222-222222222201'),
  ('22222222-2222-4222-8222-222222222202', '11111111-1111-4111-8111-111111111103', '22222222-2222-4222-8222-222222222201'),
  ('22222222-2222-4222-8222-222222222202', '11111111-1111-4111-8111-111111111104', '22222222-2222-4222-8222-222222222201')
ON CONFLICT (wave_id, user_id) DO NOTHING;

-- Invitation codes for signup testing
INSERT INTO public.invitation_codes (code, max_uses, is_active)
VALUES ('DEMAS2026', 100, true), ('TEST2026', 50, true)
ON CONFLICT (code) DO UPDATE SET is_active = true, max_uses = GREATEST(invitation_codes.max_uses, EXCLUDED.max_uses);
