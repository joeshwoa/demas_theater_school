# AGENTS.md — Guide for AI Coding Agents

This file helps AI agents work effectively in the **Demas Theater School** Flutter codebase.

## Project summary

Bilingual (AR/EN) RTL theater-school app. **Students** learn via waves/levels/lessons with QR attendance and dynamic scores. **Admins** manage everything via a sidebar app. Backend is **Supabase** (Postgres + Auth + Storage + Edge Functions).

## Before you code

1. Read `docs/01_PROJECT_OVERVIEW.md` for domain concepts (wave, level, score category)
2. Read `docs/03_UI_UX_DESIGN_SYSTEM.md` for colors and RTL rules
3. Check `docs/06_ROUTES_AND_USER_FLOWS.md` before adding routes

## Critical rules

| Rule | Why |
|------|-----|
| RTL-first — app uses `Directionality(rtl)` globally | Layout bugs if you assume LTR |
| Use `AppLocalizations` / ARB for UI strings | No hardcoded user-facing text |
| Use `LocaleHelper.localizedField` for `*_ar`/`*_en` DB fields | Bilingual content |
| Unique `heroTag` on every admin `FloatingActionButton` | indexedStack mounts all tabs — Hero crash otherwise |
| Register `/new` routes **before** `/:id` in go_router | Prevents "new" being parsed as UUID |
| Admins do **not** need wave/level enrollment | Show admin badge, hide assign UI |
| Don't join `score_categories(*)` on views in Supabase client | PGRST200 — merge in Dart |
| Config is in `lib/core/config/env.dart` | Not .env |
| Active admin shell: `lib/features/shell/admin_shell.dart` | NOT `features/admin/view/admin_shell.dart` |
| Minimize diff scope | Match existing cubit/repository patterns |

## Key paths

```
lib/core/router/app_router.dart      # All routes + auth redirects
lib/core/theme/app_colors.dart       # Color tokens
lib/core/di/injection.dart           # GetIt
lib/features/auth/cubit/auth_cubit.dart
lib/features/shell/admin_shell.dart
lib/shared/repositories/             # Supabase data layer
lib/shared/widgets/admin_form_layout.dart
lib/l10n/app_ar.arb / app_en.arb
supabase/migrations/
```

## Architecture pattern

```
Screen → BlocProvider(Cubit) → Repository → SupabaseClient
```

- Cubits use `Equatable` states with `copyWith`
- Async lists use `AsyncStateView`
- Admin forms use `AdminFormLayout` (max 720px)

## Common tasks

### Add localized string
Edit `app_en.arb` + `app_ar.arb` → `flutter gen-l10n`

### Add admin page in shell
1. New `StatefulShellBranch` in `app_router.dart`
2. New item in `admin_shell.dart` `_destinations` + `_LabelKey`
3. l10n key for label

### Add full-screen admin route
`GoRoute` sibling to shell (not inside branch) — e.g. `/admin/foo/:id`

### Add DB column
SQL migration → update Model `fromJson` → update Repository → update UI

## Auth & roles

- JWT `app_metadata.role`: `admin` | `student` (controls login redirect + RLS)
- `profiles.role`: used for admin UI display
- Edge function `admin-create-user` for admin-created accounts

## Student gates

1. `needsProfileCompletion` → force `/complete-profile`
2. No enrollment → `HomeStatus.noEnrollment` empty state

## Do not

- Commit service role keys
- Add global FAB to admin shell (per-page FAB only)
- Force admins through wave assignment
- Use `flutter_dotenv` (removed — constants in env.dart)
- Edit generated `app_localizations*.dart`

## Verify changes

```bash
flutter gen-l10n   # if ARB changed
flutter analyze lib/<your paths>
```

Hot **restart** (not reload) after router/DI changes.

## Full documentation

See `docs/README.md` for complete documentation index.
