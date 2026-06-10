-- Dynamic score categories + per-lesson grading

-- 1. Score categories (replaces grade_types)
CREATE TABLE public.score_categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  wave_id uuid REFERENCES public.waves(id) ON DELETE CASCADE,
  base_category_id uuid REFERENCES public.score_categories(id) ON DELETE CASCADE,
  name_ar text NOT NULL,
  name_en text NOT NULL,
  max_score numeric(10,2) NOT NULL DEFAULT 10,
  weight numeric(5,2) NOT NULL DEFAULT 1.0,
  sort_order integer NOT NULL DEFAULT 0,
  is_attendance boolean NOT NULL DEFAULT false,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT score_categories_wave_base_unique UNIQUE (wave_id, base_category_id)
);

CREATE INDEX idx_score_categories_wave ON public.score_categories(wave_id);
CREATE INDEX idx_score_categories_base ON public.score_categories(base_category_id);

-- Seed attendance category (global)
INSERT INTO public.score_categories (name_ar, name_en, max_score, weight, sort_order, is_attendance, is_active)
VALUES ('الحضور', 'Attendance', 10, 1.0, 0, true, true);

-- Migrate existing grade_types to score_categories (skill categories)
INSERT INTO public.score_categories (wave_id, name_ar, name_en, max_score, weight, sort_order, is_attendance, is_active, created_at)
SELECT wave_id, name_ar, name_en, max_score, weight,
  ROW_NUMBER() OVER (ORDER BY created_at)::integer,
  false, true, created_at
FROM public.grade_types;

-- 2. Lesson template grading config
ALTER TABLE public.lesson_templates
  ADD COLUMN IF NOT EXISTS grading_enabled boolean NOT NULL DEFAULT true;

-- 3. Lesson ↔ category junction (global skill categories only)
CREATE TABLE public.lesson_template_categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  lesson_template_id uuid NOT NULL REFERENCES public.lesson_templates(id) ON DELETE CASCADE,
  category_id uuid NOT NULL REFERENCES public.score_categories(id) ON DELETE CASCADE,
  UNIQUE (lesson_template_id, category_id)
);

CREATE INDEX idx_lesson_template_categories_lesson ON public.lesson_template_categories(lesson_template_id);

-- 4. Per-lesson per-user skill scores (replaces user_grades)
CREATE TABLE public.user_lesson_scores (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  wave_lesson_id uuid NOT NULL REFERENCES public.wave_lessons(id) ON DELETE CASCADE,
  category_id uuid NOT NULL REFERENCES public.score_categories(id) ON DELETE CASCADE,
  score numeric(10,2) NOT NULL,
  notes text,
  graded_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  graded_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, wave_lesson_id, category_id)
);

CREATE INDEX idx_user_lesson_scores_user ON public.user_lesson_scores(user_id);
CREATE INDEX idx_user_lesson_scores_wave_lesson ON public.user_lesson_scores(wave_lesson_id);

-- Migrate user_grades that have wave_lesson_id
INSERT INTO public.user_lesson_scores (user_id, wave_lesson_id, category_id, score, notes, graded_by, graded_at, created_at)
SELECT ug.user_id, ug.wave_lesson_id,
  (SELECT sc.id FROM public.score_categories sc
   WHERE sc.name_ar = gt.name_ar AND sc.wave_id IS NOT DISTINCT FROM gt.wave_id
     AND sc.is_attendance = false LIMIT 1),
  ug.score, ug.notes, ug.graded_by, ug.graded_at, ug.created_at
FROM public.user_grades ug
JOIN public.grade_types gt ON gt.id = ug.grade_type_id
WHERE ug.wave_lesson_id IS NOT NULL;

-- 5. Drop old view and tables
DROP VIEW IF EXISTS public.user_score_summary;

DROP TABLE IF EXISTS public.user_grades;
DROP TABLE IF EXISTS public.grade_types;

-- 6. Wave category totals view
CREATE OR REPLACE VIEW public.user_wave_category_totals
WITH (security_invoker = true)
AS
WITH attendance_cat AS (
  SELECT id FROM public.score_categories WHERE is_attendance = true LIMIT 1
),
enrolled AS (
  SELECT user_id, wave_id FROM public.wave_enrollments
),
attendance_totals AS (
  SELECT we.user_id, we.wave_id, ac.id AS category_id,
    COALESCE(SUM(ar.attendance_points), 0)::numeric(10,2) AS total_score
  FROM enrolled we
  CROSS JOIN attendance_cat ac
  LEFT JOIN public.wave_lessons wl ON wl.wave_id = we.wave_id
  LEFT JOIN public.attendance_records ar ON ar.user_id = we.user_id AND ar.wave_lesson_id = wl.id
  GROUP BY we.user_id, we.wave_id, ac.id
),
skill_totals AS (
  SELECT we.user_id, we.wave_id, uls.category_id,
    COALESCE(SUM(uls.score), 0)::numeric(10,2) AS total_score
  FROM enrolled we
  JOIN public.wave_lessons wl ON wl.wave_id = we.wave_id
  JOIN public.user_lesson_scores uls ON uls.wave_lesson_id = wl.id AND uls.user_id = we.user_id
  JOIN public.score_categories sc ON sc.id = uls.category_id AND sc.is_attendance = false
  GROUP BY we.user_id, we.wave_id, uls.category_id
)
SELECT user_id, wave_id, category_id, total_score FROM attendance_totals
UNION ALL
SELECT user_id, wave_id, category_id, total_score FROM skill_totals;

-- 7. Per-lesson breakdown view
CREATE OR REPLACE VIEW public.user_lesson_score_breakdown
WITH (security_invoker = true)
AS
WITH attendance_cat AS (
  SELECT id FROM public.score_categories WHERE is_attendance = true LIMIT 1
),
attendance_rows AS (
  SELECT ar.user_id, ar.wave_lesson_id, ac.id AS category_id,
    ar.attendance_points::numeric(10,2) AS score,
    wl.wave_id
  FROM public.attendance_records ar
  CROSS JOIN attendance_cat ac
  JOIN public.wave_lessons wl ON wl.id = ar.wave_lesson_id
),
skill_rows AS (
  SELECT uls.user_id, uls.wave_lesson_id, uls.category_id, uls.score,
    wl.wave_id
  FROM public.user_lesson_scores uls
  JOIN public.wave_lessons wl ON wl.id = uls.wave_lesson_id
  JOIN public.score_categories sc ON sc.id = uls.category_id AND sc.is_attendance = false
)
SELECT user_id, wave_id, wave_lesson_id, category_id, score FROM attendance_rows
UNION ALL
SELECT user_id, wave_id, wave_lesson_id, category_id, score FROM skill_rows;

-- 8. RLS
ALTER TABLE public.score_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lesson_template_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_lesson_scores ENABLE ROW LEVEL SECURITY;

CREATE POLICY score_categories_read_auth ON public.score_categories FOR SELECT
  USING (auth.uid() IS NOT NULL);
CREATE POLICY score_categories_admin_write ON public.score_categories FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

CREATE POLICY lesson_template_categories_read_auth ON public.lesson_template_categories FOR SELECT
  USING (auth.uid() IS NOT NULL);
CREATE POLICY lesson_template_categories_admin_write ON public.lesson_template_categories FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

CREATE POLICY user_lesson_scores_read_own_or_admin ON public.user_lesson_scores FOR SELECT
  USING (user_id = auth.uid() OR public.is_admin());
CREATE POLICY user_lesson_scores_admin_write ON public.user_lesson_scores FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());
