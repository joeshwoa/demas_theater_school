# Developer Guide

## Prerequisites

- Flutter SDK ^3.10.1
- Dart ^3.10.1
- Chrome (for web testing)
- Supabase project access (for schema changes)
- Optional: Supabase CLI for local stack / migrations

---

## Setup

```bash
git clone <repo>
cd demas_school
flutter pub get
flutter gen-l10n
```

### Configuration

Supabase credentials are hardcoded in:

```
lib/core/config/env.dart
```

Update `supabaseUrl` and `supabaseAnonKey` if pointing to a different project.

### Web-specific setup

PDF lesson materials require pdf.js in `web/index.html`:

```bash
dart run pdfx:install_web
```

### Run

```bash
# Web
flutter run -d chrome

# iOS / Android
flutter run
```

---

## Project commands

| Command | Purpose |
|---------|---------|
| `flutter pub get` | Install dependencies |
| `flutter gen-l10n` | Regenerate localization from ARB |
| `flutter analyze` | Static analysis |
| `flutter test` | Run tests (minimal suite currently) |
| `dart run pdfx:install_web` | Install pdf.js for web PDF viewer |

---

## Coding conventions

### General

- **Feature-first** folder structure under `lib/features/`
- **Minimal diff** — match existing patterns in the file you edit
- **No over-abstraction** — inline simple logic; no one-line helper classes
- **Comments** only for non-obvious business rules

### Naming

| Item | Convention |
|------|------------|
| Files | `snake_case.dart` |
| Classes | `PascalCase` |
| Cubits | `FeatureCubit` + `FeatureState` |
| Screens | `FeatureScreen` or `AdminFeatureScreen` |
| Repositories | `EntityRepository` |
| Models | Singular noun, `Equatable` |

### State management

```dart
// Emit loading
emit(state.copyWith(status: FeatureStatus.loading, clearError: true));

// On success
emit(state.copyWith(status: FeatureStatus.loaded, data: result));

// On error — prefer keeping loaded state for form screens
emit(state.copyWith(status: FeatureStatus.loaded, errorMessage: e.toString()));
```

### Localization

1. Add key to `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`
2. Run `flutter gen-l10n`
3. Use `AppLocalizations.of(context).yourKey`

Never edit `app_localizations*.dart` directly.

### Bilingual DB fields

```dart
LocaleHelper.localizedField(
  context: context,
  ar: entity.titleAr,
  en: entity.titleEn,
)
```

### New admin form screen

1. Create screen in `features/admin/<area>/view/`
2. Wrap body in `AdminFormLayout`
3. Use `AdminSwitchField` for toggles (RTL-safe)
4. Add `*Route` widget with `BlocProvider` if cubit needed
5. Register route in `app_router.dart` **outside** shell if full-page
6. Order static routes before parameterized ones (`/new` before `/:id`)

### New repository method

1. Add to `shared/repositories/`
2. Parse with model `fromJson`
3. Register in `injection.dart` only if new repository class
4. Call from cubit — not from widgets

### New FloatingActionButton in admin shell branch

**Always** set unique heroTag:

```dart
floatingActionButton: FloatingActionButton.extended(
  heroTag: 'fab-admin-your-feature',
  ...
),
```

---

## Adding a database migration

1. Create `supabase/migrations/YYYYMMDDHHMMSS_description.sql`
2. Apply via Supabase CLI or dashboard SQL editor
3. Update `docs/04_DATABASE_AND_BACKEND.md`
4. Add/update Dart model + repository if schema changed

---

## Deploying edge functions

```bash
supabase functions deploy admin-create-user
```

Or use Supabase MCP / dashboard. Function lives in `supabase/functions/admin-create-user/`.

---

## Common tasks

### Add admin sidebar item

1. Add branch to `StatefulShellRoute` in `app_router.dart`
2. Add destination to `_destinations` in `features/shell/admin_shell.dart`
3. Add `_LabelKey` enum value + l10n strings

### Add student tab

1. Add `StatefulShellBranch` in router
2. Add `NavigationDestination` in `student_shell.dart`
3. Create screen wrapper in `student/view/student_shell.dart`

### Enroll student programmatically

```dart
await waveRepository.enrollUser(
  waveId: waveId,
  userId: userId,
  currentLevelId: levelId,
);
```

Uses upsert with `onConflict: 'wave_id,user_id'`.

### Update any user profile (admin)

```dart
await profileRepository.adminUpdateProfile(
  userId: userId,
  fullName: name,
  age: age,
  // ...
);
```

---

## Debugging tips

| Issue | Check |
|-------|-------|
| Page Not Found | Route registered? Static `/new` before `/:id`? Hot **restart** not reload |
| Hero FAB crash | Duplicate `heroTag` in admin shell branches |
| Stat card overflow | Lower `childAspectRatio` or shorten subtitle |
| RLS error | User role? `is_admin()` in JWT? |
| PGRST200 on views | Don't embed joins on views — merge in Dart |
| Profile gate loop | `profile_completed` false? Check redirect in `app_router.dart` |
| QR on web | Camera permission? `mobile_scanner` supported? |

---

## Git & secrets

- `.env` is gitignored but **not used** by app — config is in `env.dart`
- Never commit service role key
- Anon key in `env.dart` is acceptable for client apps with RLS

---

## Testing accounts

See `supabase/seed_test_accounts.sql` for:

- Admin: `admin@demas.test`
- Students: `student1@demas.test`, etc.
- Invitation codes: `DEMAS2026`, `TEST2026`
- Test wave UUID: `22222222-2222-4222-8222-222222222202`

---

## Related files quick reference

| Need | File |
|------|------|
| App entry | `lib/main.dart` |
| Router | `lib/core/router/app_router.dart` |
| Theme colors | `lib/core/theme/app_colors.dart` |
| DI | `lib/core/di/injection.dart` |
| Auth logic | `lib/features/auth/cubit/auth_cubit.dart` |
| Admin nav | `lib/features/shell/admin_shell.dart` |
| Student nav | `lib/features/student/view/student_shell.dart` |
| English strings | `lib/l10n/app_en.arb` |
| Arabic strings | `lib/l10n/app_ar.arb` |
