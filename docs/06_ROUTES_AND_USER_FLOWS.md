# Routes & User Flows

## Router configuration

- **File:** `lib/core/router/app_router.dart`
- **Initial location:** Web `/`, Mobile `/onboarding`
- **Auth refresh:** `GoRouterRefreshStream` listens to `AuthCubit`

---

## Public routes

| Path | Screen | Notes |
|------|--------|-------|
| `/` | `WebLandingScreen` (web) / `OnboardingScreen` (mobile) | |
| `/onboarding` | Same as above | Web redirects to `/` |
| `/login` | `LoginScreen` | |
| `/signup` | `SignupScreen` | Requires invitation code |
| `/complete-profile` | `CompleteProfileScreen` | Students only; gated by router |

---

## Student shell routes (`StatefulShellRoute`)

Bottom nav indices 0–4:

| Index | Path | Screen |
|-------|------|--------|
| 0 | `/home` | `HomeScreen` |
| 1 | `/lessons` | `LessonsListScreen` |
| 2 | `/calendar` | `CalendarScreen` |
| 3 | `/scores` | `ScoresScreen` |
| 4 | `/profile` | `ProfileScreen` |

### Student full-screen routes (outside shell)

| Path | Screen |
|------|--------|
| `/lesson/:waveLessonId` | `LessonDetailScreen` |
| `/lesson/:waveLessonId/materials` | `LessonMaterialScreen` |
| `/quiz/:quizId?waveId=` | `QuizScreen` |

---

## Admin shell routes (`StatefulShellRoute`)

Sidebar indices 0–10:

| Index | Path | Screen |
|-------|------|--------|
| 0 | `/admin` | `AdminDashboardScreen` |
| 1 | `/admin/waves` | `WavesScreen` |
| 2 | `/admin/levels` | `LevelsScreen` |
| 3 | `/admin/lessons` | `LessonsAdminScreen` |
| 4 | `/admin/users` | `AdminUsersScreen` |
| 5 | `/admin/pending-users` | `PendingUsersScreen` |
| 6 | `/admin/invitations` | `AdminInvitationsScreen` |
| 7 | `/admin/attendance` | `AttendanceScannerScreen` |
| 8 | `/admin/grades` | `AdminGradesScreen` |
| 9 | `/admin/reports` | `AdminReportsScreen` |
| 10 | `/admin/announcements` | `AdminAnnouncementsScreen` |

### Admin full-screen routes (outside shell)

| Path | Screen |
|------|--------|
| `/admin/scan-qr` | `AttendanceScannerScreen` (legacy direct link) |
| `/admin/waves/:id` | `WaveDetailScreen` |
| `/admin/levels/new` | `LevelFormRoute` (create) |
| `/admin/levels/:id` | `LevelFormRoute` (edit) |
| `/admin/lessons/new` | `LessonFormRoute` (create) |
| `/admin/lessons/:id` | `LessonFormRoute` (edit) |
| `/admin/users/new` | `CreateUserRoute` |
| `/admin/users/:id` | `UserDetailRoute` |

**Route order matters:** `/admin/users/new` is registered before `/admin/users/:id` so `new` is not captured as an ID.

---

## Auth redirects

### Authenticated admin

- Landing/login/signup → `/admin`
- Student routes → redirected to `/admin`

### Authenticated student

- Landing/login/signup → `/complete-profile` if `!profileCompleted`, else `/home`
- `/complete-profile` skipped once profile complete → `/home`
- Admin routes → redirected to `/home`

### Unauthenticated

- Protected routes → `/login` (web) or onboarding/login (mobile)

### Protected route prefixes

`/home`, `/lessons`, `/calendar`, `/scores`, `/profile`, `/complete-profile`, `/lesson`, `/quiz`, `/admin`

---

## Flow diagrams

### Student — first time

```mermaid
flowchart TD
    A[Signup + invitation] --> B[Complete profile]
    B --> C{Enrollment?}
    C -->|No| D[Home: Waiting for wave]
    C -->|Yes| E[Full app access]
    D --> F[Admin assigns wave+level]
    F --> E
```

### Admin — assign student

```mermaid
flowchart TD
    A[Pending Users] --> B[View profile card]
    B --> C[Assign wave + level]
    C --> D[Enrollment saved]
    E[Users list] --> F[Tap user]
    F --> G[User detail form]
    G --> H[Edit profile + assign]
```

### Attendance

```mermaid
flowchart TD
    A[Admin: Attendance tab] --> B[Select wave]
    B --> C[Select lesson]
    C --> D[Scan QR or manual token]
    D --> E[RPC record_attendance_by_qr]
    E --> F[Points computed by trigger]
```

---

## FAB hero tags (admin shell)

| Screen | heroTag |
|--------|---------|
| Waves | `fab-admin-waves` |
| Levels | `fab-admin-levels` |
| Lessons | `fab-admin-lessons` |
| Users | `fab-admin-users` |
| Invitations | `fab-admin-invitations` |
| Announcements | `fab-admin-announcements` |
| Score categories tab | `fab-admin-score-categories` |
| Wave detail | `fab-wave-detail` |

---

## Navigation code examples

```dart
// Push admin form
context.push('/admin/users/${profile.id}');
context.push('/admin/users/new');

// Go to student tab (from shell)
navigationShell.goBranch(1); // lessons tab

// After save
context.pop();
```

---

## Profile completion gate

`AuthAuthenticated.needsProfileCompletion`:

```dart
!isAdmin && (profile?.profileCompleted != true)
```

Students must fill: name, age, phone, address, gender (photo optional).  
`profile_completed` set true when all required fields present on save.

---

## Enrollment gate (student content)

`HomeCubit` emits `HomeStatus.noEnrollment` when:

- No active `wave_enrollments` row, OR
- `current_level_id` is null

Affects: Home, Lessons list, Calendar (via shared home cubit pattern).
