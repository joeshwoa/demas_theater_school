# Demas Theater School

A bilingual (Arabic / English) Flutter learning platform for **Demas Theater School** — throat acting and theater training. Students follow wave-based cohorts, attend lessons with QR check-in, complete rich lesson materials, and track dynamic skill scores. Admins manage waves, levels, lessons, users, attendance, grading, and reports.

## Quick start

```bash
flutter pub get
flutter gen-l10n
flutter run
```

- **Web:** landing page at `/`, login at `/login`
- **Mobile:** onboarding carousel → login/signup
- **Supabase config:** `lib/core/config/env.dart` (URL + anon key)

## Documentation

| Document | Description |
|----------|-------------|
| [docs/README.md](docs/README.md) | Documentation index |
| [docs/01_PROJECT_OVERVIEW.md](docs/01_PROJECT_OVERVIEW.md) | Vision, personas, features, domain model |
| [docs/02_ARCHITECTURE.md](docs/02_ARCHITECTURE.md) | Tech stack, folder structure, patterns |
| [docs/03_UI_UX_DESIGN_SYSTEM.md](docs/03_UI_UX_DESIGN_SYSTEM.md) | Colors, typography, components, RTL |
| [docs/04_DATABASE_AND_BACKEND.md](docs/04_DATABASE_AND_BACKEND.md) | Schema, RLS, migrations, edge functions |
| [docs/05_DEVELOPER_GUIDE.md](docs/05_DEVELOPER_GUIDE.md) | Setup, conventions, adding features |
| [docs/06_ROUTES_AND_USER_FLOWS.md](docs/06_ROUTES_AND_USER_FLOWS.md) | All routes, auth, student/admin journeys |
| [AGENTS.md](AGENTS.md) | Guide for AI coding agents |

## Tech stack

- **Flutter** 3.10+ / Dart 3.10+
- **Supabase** (Auth, Postgres, Storage, Edge Functions)
- **flutter_bloc** + **go_router** + **get_it**
- **Material 3** with custom mint-green design system

## Project structure (high level)

```
lib/
├── core/           # config, DI, router, theme, responsive, utils
├── features/       # feature modules (auth, admin, student, …)
├── shared/         # models, repositories, widgets
└── l10n/           # ARB localization files
supabase/
├── migrations/     # SQL schema migrations
├── functions/      # Edge functions (e.g. admin-create-user)
└── seed_*.sql      # Test data scripts
```

## License

Private — Demas Theater School.
