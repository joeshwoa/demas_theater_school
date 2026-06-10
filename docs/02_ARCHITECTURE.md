# Architecture

## Tech stack

| Layer | Choice | Version (approx.) |
|-------|--------|-------------------|
| UI framework | Flutter | SDK ^3.10.1 |
| Backend | Supabase | supabase_flutter ^2.9 |
| State | flutter_bloc (Cubit) | ^9.1 |
| Navigation | go_router | ^14.8 |
| DI | get_it | ^8.0 |
| Localization | flutter gen-l10n | AR + EN |
| Fonts | google_fonts | Cairo (AR), Inter (EN) |
| Charts | fl_chart | Admin reports |
| QR | qr_flutter + mobile_scanner | Student QR + admin scan |
| Rich content | video_player, chewie, pdfx, flutter_quill | Lesson materials |

---

## Layered architecture

```
┌─────────────────────────────────────────────────────────┐
│  Presentation (features/*/view, shared/widgets)         │
│  - Screens, forms, shells                               │
│  - BlocBuilder / BlocConsumer                           │
├─────────────────────────────────────────────────────────┤
│  State (features/*/cubit)                               │
│  - Cubits + Equatable states                            │
│  - Orchestrates repos, emits UI states                  │
├─────────────────────────────────────────────────────────┤
│  Data (shared/repositories, shared/models)              │
│  - Supabase queries                                     │
│  - JSON ↔ Dart models                                   │
├─────────────────────────────────────────────────────────┤
│  Infrastructure (core/)                                 │
│  - Router, DI, theme, config, responsive                │
└─────────────────────────────────────────────────────────┘
         │
         ▼
   Supabase (Auth, Postgres, Storage, Functions)
```

---

## Folder structure

```
lib/
├── main.dart                 # Supabase init, DI, runApp
├── app.dart                  # MaterialApp.router, locale, RTL wrapper
│
├── core/
│   ├── config/env.dart       # Supabase URL + anon key (constants)
│   ├── di/injection.dart     # GetIt registrations
│   ├── router/app_router.dart
│   ├── theme/
│   │   ├── app_colors.dart   # Design tokens
│   │   └── app_theme.dart    # ThemeData builder
│   ├── responsive/
│   │   ├── breakpoints.dart
│   │   └── responsive_layout.dart
│   └── utils/
│       ├── locale_helper.dart    # Pick AR/EN field by locale
│       └── gender_helper.dart
│
├── features/                 # Feature-first modules
│   ├── auth/                 # Login, signup, complete profile
│   ├── onboarding/           # Mobile intro carousel
│   ├── landing/              # Web marketing landing
│   ├── home/                 # Student home dashboard
│   ├── lessons/              # Lesson list, detail, materials
│   ├── calendar/
│   ├── scores/
│   ├── profile/
│   ├── attendance/           # Student QR display
│   ├── announcements/
│   ├── quizzes/
│   ├── student/              # StudentShell + tab wrappers
│   ├── shell/                # AdminShell (active admin nav)
│   └── admin/
│       ├── dashboard/
│       ├── waves/
│       ├── levels/
│       ├── lessons/
│       ├── users/
│       ├── invitations/
│       ├── attendance/
│       ├── grades/
│       ├── reports/
│       └── announcements/
│
├── shared/
│   ├── models/               # Equatable data classes
│   ├── repositories/         # Supabase data access
│   ├── widgets/              # Reusable UI (AsyncStateView, …)
│   └── extensions/
│
└── l10n/
    ├── app_ar.arb
    ├── app_en.arb
    └── app_localizations*.dart  # Generated — do not edit by hand
```

### Feature module convention

Each feature typically contains:

```
features/foo/
├── cubit/
│   ├── foo_cubit.dart
│   └── foo_state.dart      # part of cubit file
└── view/
    └── foo_screen.dart
```

Admin CRUD screens often use a `*Route` wrapper widget that provides `BlocProvider` for forms opened via `go_router` push routes.

---

## State management

- **Global auth:** `AuthCubit` provided at app root in `app.dart`
- **Feature state:** `BlocProvider` at screen or route level
- **Pattern:** Cubit (not full Bloc — no events enum)
- **States:** `Equatable` sealed/final classes with `copyWith`
- **Async UI:** `AsyncStateView` for loading / error / empty / content

### Registered cubits (GetIt factories)

| Cubit | Scope |
|-------|-------|
| `AuthCubit` | App-wide |
| `WaveCubit` | Wave detail |
| `LevelCubit` | Level form |
| `LessonEditorCubit` | Lesson form |
| `ScoreCategoryCubit` | Grades → categories tab |
| `LessonGradingCubit` | Grades → entry tab |

Other cubits are created inline in `BlocProvider.create`.

---

## Dependency injection

`lib/core/di/injection.dart` registers:

**Singletons:** All `*Repository` classes + `SupabaseClient`

**Factories:** Cubits that need DI

Call `configureDependencies()` once in `main()` before `runApp`.

Access via `getIt<T>()` — never construct repositories in widgets directly (except legacy spots).

---

## Navigation

- **go_router** with `StatefulShellRoute.indexedStack` for tab shells
- **Student shell:** 5 branches (home, lessons, calendar, scores, profile)
- **Admin shell:** 11 branches (dashboard → announcements)
- **Full-screen routes** outside shell: forms, detail pages, complete-profile
- **Auth redirects** in `AppRouter._redirect` — role-based, profile-completion gate

### Important: indexedStack + FAB

All admin tab scaffolds stay mounted simultaneously. Every `FloatingActionButton` **must** have a unique `heroTag` (e.g. `fab-admin-users`) to avoid Hero collisions.

---

## Data access pattern

Repositories talk directly to `SupabaseClient`:

```dart
final data = await _client.from('profiles').select().eq('id', userId).maybeSingle();
return Profile.fromJson(data);
```

- No separate DTO layer — models parse JSON in `fromJson`
- RLS enforces security server-side
- Admin writes use `is_admin()` JWT check in Postgres
- Edge function `admin-create-user` for privileged auth operations

### Repository list

| Repository | Responsibility |
|------------|----------------|
| `AuthRepository` | signIn, signUp, signOut, role from JWT |
| `ProfileRepository` | profiles CRUD, admin create user |
| `InvitationRepository` | validate/use invitation codes |
| `WaveRepository` | waves, enrollments, wave lessons, daily tasks |
| `LevelRepository` | level templates |
| `LessonRepository` | lesson templates, materials, wave lessons |
| `AttendanceRepository` | scan QR, record attendance |
| `ScoreRepository` | categories, user scores, breakdowns |
| `AnnouncementRepository` | announcements |
| `QuizRepository` | quizzes, attempts |
| `ReportRepository` | stats, charts data |
| `StorageRepository` | avatars, lesson media, PDFs |

---

## Localization

- Source: `lib/l10n/app_ar.arb`, `app_en.arb`
- Generate: `flutter gen-l10n`
- Usage: `AppLocalizations.of(context)` or `context.l10n` extension
- Bilingual fields in DB: `title_ar` / `title_en` — use `LocaleHelper.localizedField(context, ar:, en:)`
- Default locale in app: **Arabic** (`Locale('ar')`)

---

## Responsive design

Breakpoints in `core/responsive/breakpoints.dart`:

| Name | Width |
|------|-------|
| Mobile | < 600px |
| Tablet | 600–1023px |
| Desktop | ≥ 1024px |

- **Student:** bottom `NavigationBar` in rounded pill
- **Admin desktop:** fixed left sidebar (220–260px)
- **Admin mobile:** drawer + AppBar
- **Forms:** `AdminFormLayout` max-width 720px centered

---

## Error handling

- Repository methods throw or return null
- Cubits catch and set `errorMessage` on state
- UI shows `AsyncStateView` error or `SnackBar`
- Auth errors use coded strings (`invalid_credentials`, `invalid_invitation`) mapped in UI

---

## Security model

| Concern | Implementation |
|---------|----------------|
| Roles | JWT `app_metadata.role` → `admin` or `student` (default) |
| Profile role | `profiles.role` column mirrors for admin UI queries |
| RLS | All tables; students see own data, admins see all |
| Service role | Only in edge functions — never in Flutter client |
| Anon key | In `env.dart` — safe for client (RLS protects data) |

---

## Legacy / unused code

- `lib/features/admin/view/admin_shell.dart` — **old placeholder shell**; router uses `lib/features/shell/admin_shell.dart` instead. Do not wire the old file back without removing duplicates.
