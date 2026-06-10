# Database & Backend

## Supabase project

| Setting | Value |
|---------|-------|
| Project ref | `jqimosgfkgcmvvqkrbzy` |
| URL | `https://jqimosgfkgcmvvqkrbzy.supabase.co` |
| Client config | `lib/core/config/env.dart` |
| Migrations | `supabase/migrations/` |

---

## Migrations (apply in order)

| File | Purpose |
|------|---------|
| `20260609000001_initial_schema.sql` | Core tables, RLS, storage buckets, triggers |
| `20260609000002_dynamic_score_categories.sql` | Score categories, lesson grading, views |
| `20260610000001_extended_profiles.sql` | Profile fields, role column, trigger update |

---

## Enums

```sql
user_role: admin, student
wave_status: draft, active, archived
material_block_type: image, video, link, richtext, pdf, composite
attendance_status: on_time, late, attended_no_credit, absent
announcement_priority: low, normal, high, urgent
```

---

## Core tables

### `profiles`

Extended user record (1:1 with `auth.users`).

| Column | Type | Notes |
|--------|------|-------|
| id | uuid PK | FK → auth.users |
| email | text | |
| full_name | text | |
| avatar_url | text | Supabase storage public URL |
| qr_token | uuid UNIQUE | For attendance QR |
| locale | text | default `ar` |
| age | integer | 5–120 |
| address | text | |
| phone | text | |
| gender | text | male, female, other, prefer_not_to_say |
| role | user_role | default student; synced on signup |
| profile_completed | boolean | Gate for student app access |
| created_at, updated_at | timestamptz | |

### `invitation_codes` / `invitation_code_uses`

Signup gating — students need valid code.

### `level_templates`

Reusable curriculum levels (`title_ar`, `title_en`, `sort_order`, `is_active`).

### `lesson_templates`

Lessons belonging to a level.

| Notable columns |
|-----------------|
| `duration_minutes`, `default_attendance_points` |
| `grading_enabled` (bool) — skill grading on/off |
| `instructor_name`, `tags[]` |

### `lesson_material_blocks`

Ordered content blocks (`block_type`, `payload` jsonb).

### `waves`

Cohorts with `status`, `started_at`, `ended_at`.

### `wave_enrollments`

| Column | Notes |
|--------|-------|
| wave_id, user_id | UNIQUE together |
| current_level_id | FK → level_templates |

### `wave_lessons`

Scheduled lesson instance in a wave (`lesson_template_id`, `unlock_at`, `sort_order`).

### `attendance_records`

QR scan results with `status`, `points_awarded`, `scanned_by`.

### `score_categories`

Dynamic grading dimensions.

| Column | Notes |
|--------|-------|
| wave_id | NULL = global; set = wave override |
| base_category_id | Links override to global parent |
| is_attendance | true for attendance category |
| max_score, weight, sort_order | |

### `lesson_template_categories`

Many-to-many: which skill categories apply to a lesson.

### `user_lesson_scores`

Per user, per wave_lesson, per category skill score.

### `announcements`

Priority, body, wave scope (nullable = global).

### Quiz tables

`quizzes`, `quiz_questions`, `quiz_options`, `quiz_attempts`

---

## Views

| View | Purpose |
|------|---------|
| `user_wave_category_totals` | Aggregated scores per user/wave/category |
| `user_lesson_score_breakdown` | Per-lesson score lines |

**Important:** Do not use embedded `score_categories(*)` joins on views in Supabase client — fetch categories separately and merge in Dart (PGRST200 FK limitation on views).

---

## SQL functions & triggers

| Name | Purpose |
|------|---------|
| `is_admin()` | Reads JWT `app_metadata.role` |
| `is_enrolled_in_wave(uuid)` | Check student enrollment |
| `handle_new_user()` | Auto-insert profile on auth signup |
| `handle_attendance_insert()` | Compute points on attendance insert |
| `compute_attendance_points()` | Lateness → status + points |
| `record_attendance_by_qr()` | RPC for QR scan flow |

---

## Row Level Security (RLS)

All public tables have RLS enabled.

| Pattern | Policy |
|---------|--------|
| Profiles | Select/update own OR admin |
| Waves / lessons | Read if enrolled OR admin |
| Admin tables | Write admin only |
| Enrollments | Read own OR admin; write admin |
| Scores | Read own OR admin; write admin |

Admin detection uses `is_admin()` — **not** `profiles.role` alone for RLS.

---

## Storage buckets

| Bucket | Public | Purpose |
|--------|--------|---------|
| `avatars` | yes | Profile photos (`{userId}/{filename}`) |
| `lesson-media` | yes | Images/videos for lessons |
| `pdfs` | no (signed URLs) | PDF materials |

Policies: users upload own avatar path; admins can upload anywhere.

---

## Edge functions

### `admin-create-user`

**Path:** `supabase/functions/admin-create-user/index.ts`

| Input | `{ email, password, fullName, role: 'admin' \| 'student' }` |
| Auth | Caller JWT must have `app_metadata.role = admin` |
| Action | `auth.admin.createUser` + update `profiles` |
| Invoke from Flutter | `ProfileRepository.createUserAsAdmin()` |

Env vars (auto-injected by Supabase runtime): `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY`

---

## Auth & roles

| Source | Field | Used for |
|--------|-------|----------|
| JWT | `app_metadata.role` | Router redirects, RLS `is_admin()`, `AuthCubit.isAdmin` |
| profiles | `role` column | Admin UI lists, filters |

Promote user to admin (SQL):

```sql
UPDATE auth.users
SET raw_app_meta_data = raw_app_meta_data || '{"role":"admin"}'
WHERE email = 'admin@example.com';
```

---

## Seed scripts

| File | Purpose |
|------|---------|
| `seed_test_accounts.sql` | Test admin, students, wave, levels, lessons, enrollments |
| `seed_remove_test_accounts.sql` | Remove test data |
| `seed_admin.sql` | Admin promotion snippet |

---

## Attendance business rules

1. Admin selects wave + wave_lesson
2. Scans student QR (contains `qr_token`) or pastes manually
3. `record_attendance_by_qr` RPC validates + inserts
4. Trigger computes points from lateness vs lesson `default_attendance_points`
5. Duplicate scan → `already_recorded` error

Lateness tiers:

- ≤ 0 min late → `on_time` (full points)
- < 30 min late → `late` (partial points)
- ≥ 30 min late → `attended_no_credit` (0 points)

---

## Grading business rules

1. Admin defines global score categories (Grades → Categories tab)
2. Optional per-wave overrides
3. Per lesson: toggle `grading_enabled`, select category chips
4. Grade entry: only for enrolled students, only linked categories, only when grading enabled
5. Attendance category always separate (auto from QR)
