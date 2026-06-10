# Demas School — Documentation Index

This folder contains full project documentation for human developers and AI agents.

## Read in this order

1. **[01_PROJECT_OVERVIEW.md](01_PROJECT_OVERVIEW.md)** — What the app is, who uses it, core features, business rules
2. **[02_ARCHITECTURE.md](02_ARCHITECTURE.md)** — Code organization, state management, dependency injection, data layer
3. **[03_UI_UX_DESIGN_SYSTEM.md](03_UI_UX_DESIGN_SYSTEM.md)** — Visual language, colors, spacing, components, responsive + RTL rules
4. **[04_DATABASE_AND_BACKEND.md](04_DATABASE_AND_BACKEND.md)** — Postgres schema, Supabase RLS, storage, migrations, edge functions
5. **[05_DEVELOPER_GUIDE.md](05_DEVELOPER_GUIDE.md)** — Local setup, build targets, coding conventions, common tasks
6. **[06_ROUTES_AND_USER_FLOWS.md](06_ROUTES_AND_USER_FLOWS.md)** — Every route, redirects, student vs admin journeys

## For AI agents

See **[../AGENTS.md](../AGENTS.md)** at the repo root for a condensed operational guide (what to touch, what not to break, key file paths).

## Keeping docs updated

When you add a feature, update:

- Route table in `06_ROUTES_AND_USER_FLOWS.md` if paths change
- Schema section in `04_DATABASE_AND_BACKEND.md` if migrations are added
- Feature list in `01_PROJECT_OVERVIEW.md` if user-visible behavior changes
- Component list in `03_UI_UX_DESIGN_SYSTEM.md` if new shared widgets are introduced
