-- Run manually in Supabase SQL editor after creating first auth user:
-- 1. Create user in Auth dashboard (email/password)
-- 2. Set app_metadata role to admin:
--    UPDATE auth.users SET raw_app_meta_data = raw_app_meta_data || '{"role":"admin"}' WHERE email = 'admin@demas.school';
-- 3. Optional seed data:
INSERT INTO public.level_templates (title_ar, title_en, description, sort_order)
VALUES ('المستوى الأول', 'Level 1', 'مستوى المبتدئين في التمثيل الصوتي', 1)
ON CONFLICT DO NOTHING;

INSERT INTO public.invitation_codes (code, max_uses, is_active)
VALUES ('DEMAS2026', 100, true)
ON CONFLICT DO NOTHING;

INSERT INTO public.grade_types (name_ar, name_en, max_score, weight, is_primary)
VALUES ('التقييم الرئيسي', 'Main Grade', 100, 1, true)
ON CONFLICT DO NOTHING;
