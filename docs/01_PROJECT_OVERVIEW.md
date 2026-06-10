# Project Overview — Demas Theater School

## Vision

**Demas Theater School** is a digital campus for a theater / voice-acting school. It replaces scattered spreadsheets and manual attendance with one platform where:

- **Students** enroll in a **wave** (cohort), progress through **levels**, consume **lessons** (video, PDF, quizzes), scan QR for **attendance**, and view **dynamic skill scores**.
- **Admins** configure curriculum, manage cohorts, assign students, scan attendance, enter grades, publish announcements, and export reports.

The product is **bilingual (Arabic primary, English secondary)** and **RTL-first** — the UI defaults to right-to-left layout and Arabic copy.

---

## Personas

### Student

- Signs up with an **invitation code**
- Completes an extended **profile** (name, age, phone, address, gender, photo)
- Waits for admin to assign **wave + level** (sees “Waiting for your wave” until then)
- Uses bottom navigation: Home, Lessons, Calendar, Scores, Profile
- Shows personal **QR code** for attendance scanning

### Administrator

- Logs in with `app_metadata.role = admin` in Supabase Auth
- Uses **sidebar navigation** (desktop) or **drawer** (mobile)
- Does **not** require wave/level enrollment — admin role bypasses student assignment
- Manages users, pending enrollments, curriculum, attendance, grades, reports

---

## Domain model (conceptual)

```
Wave (cohort, e.g. "Spring 2026")
  └── WaveEnrollment (student ↔ wave, current level)
        └── LevelTemplate (e.g. "Level 1")
              └── LessonTemplate (curriculum unit)
                    └── LessonMaterialBlocks (video, PDF, image, …)
                    └── ScoreCategories linked (skills)
              └── WaveLesson (scheduled instance of a lesson in this wave)
                    └── Attendance records (QR scan)
                    └── UserLessonScores (per skill category)
```

### Key concepts

| Term | Meaning |
|------|---------|
| **Wave** | A cohort / intake period. Students belong to one active wave enrollment. |
| **Level** | A curriculum stage (`level_templates`). Students have a `current_level_id` on enrollment. |
| **Lesson template** | Reusable lesson definition tied to a level. |
| **Wave lesson** | A lesson scheduled for a specific wave (unlock time, ordering). |
| **Score category** | Dynamic grading dimension (Attendance, Movement, Reaction, …). Global + optional per-wave overrides. |
| **Grading enabled** | Per-lesson toggle: if off, only attendance counts for that lesson. |

---

## Feature map

### Student app

| Feature | Description |
|---------|-------------|
| Onboarding | 3-slide intro (mobile only); web uses marketing landing page |
| Auth | Login, signup with invitation code |
| Complete profile | Mandatory extended profile after first login |
| Home | Daily tasks, enrolled lessons preview, announcements entry |
| Lessons | List + detail + rich materials + quizzes |
| Calendar | Schedule of wave lessons |
| Scores | Category breakdown per wave, optional lesson drill-down |
| Profile | Name, QR code, logout |
| QR attendance | Student displays QR; teacher scans |

### Admin app

| Section | Description |
|---------|-------------|
| Dashboard | Stats: users, waves, scores, attendance placeholder |
| Waves | CRUD waves, detail with scheduled lessons |
| Levels | CRUD level templates |
| Lessons | CRUD lesson templates, grading config, category chips |
| Users | List all profiles, create accounts, tap → full detail/edit |
| Pending users | Students without wave assignment; quick assign |
| Invitations | Generate invitation codes for signup |
| Attendance | Wave + lesson picker, QR scanner (web + mobile), manual token |
| Grades | Score categories tab + per-lesson grade entry tab |
| Reports | Charts and CSV export by category |
| Announcements | Global / wave-scoped announcements |

---

## User lifecycle

### Student signup flow

```
Invitation code → Signup (email, password, name)
  → Complete profile (age, phone, address, gender, photo)
  → Home (pending assignment state)
  → Admin assigns wave + level
  → Full access to lessons, calendar, scores
```

### Admin-created user flow

```
Admin → Users → Create account (student or admin)
  → Student logs in → Complete profile (if student)
  → Admin assigns wave + level from Pending Users or User detail
```

---

## Scoring system

Replaced legacy `grade_types` / `user_grades` with **dynamic score categories**:

- **Global categories** seeded (e.g. Attendance, Movement, Reaction, Creativity)
- **Per-wave overrides** optional via `base_category_id`
- **Per-lesson linking** via `lesson_template_categories`
- **Attendance** auto-computed on QR scan using `default_attendance_points` and lateness rules
- **Skill scores** entered manually by admin when `grading_enabled` on the lesson

Views:

- `user_wave_category_totals` — aggregated per user per wave per category
- `user_lesson_score_breakdown` — per-lesson detail

---

## Platform targets

| Platform | Entry | Notes |
|----------|-------|-------|
| **Web** | `/` landing → `/login` | QR scanner via `mobile_scanner`; pdf.js required in `web/index.html` |
| **iOS / Android** | `/onboarding` → `/login` | Native camera for QR |
| **Arabic RTL** | Always | `Directionality(textDirection: rtl)` in `app.dart` |

---

## External services

- **Supabase project:** `jqimosgfkgcmvvqkrbzy` (DemasTheaterSchool)
- **Config location:** `lib/core/config/env.dart`
- **Edge function:** `admin-create-user` — admin-only user creation with service role

---

## Test data

Scripts in `supabase/`:

- `seed_test_accounts.sql` — admin, 3 students, test wave/level/lesson
- `seed_remove_test_accounts.sql` — cleanup
- `seed_admin.sql` — promote user to admin via SQL

Example test admin: `admin@demas.test`  
Example students: `student1@demas.test`, etc. (see seed file for passwords)
