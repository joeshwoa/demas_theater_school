# UI / UX Design System

## Design philosophy

Demas School follows a **clean, calm, education-first** aesthetic:

- Soft **mint green** backgrounds evoke growth and theater arts without visual noise
- **High contrast black CTAs** for primary actions (signup, save, start lesson)
- **Rounded corners** everywhere (12–32px) — friendly, modern, mobile-native feel
- **Flat cards** (elevation 0, subtle borders) — no heavy shadows except floating nav
- **RTL-first** — Arabic is the default; all layouts must work mirrored
- **Bilingual content** — UI chrome localized via ARB; curriculum content stored as `*_ar` / `*_en` fields

### UX principles

1. **Progressive disclosure** — Students see pending states until profile + enrollment are complete
2. **Admin efficiency** — Sidebar for fast switching; FABs for create actions; detail pages for full user data
3. **Forgiving forms** — Centered max-width forms on web; scrollable dialogs; inline errors
4. **Consistent async states** — Always use `AsyncStateView` / `LoadingWidget` / `EmptyWidget`

---

## Color palette

Defined in `lib/core/theme/app_colors.dart`.

### Brand & surfaces

| Token | Hex | Usage |
|-------|-----|-------|
| `mint` / `mintGreen` | `#E8F8F0` | Accent backgrounds, icon containers, onboarding |
| `mintDark` | `#B8E6D0` | Primary colorScheme, indicators, icons |
| `mintLight` / `mintGreenLight` | `#F4FBF7` | AppBar tint (admin), selected nav tile |
| `background` | `#F8FAF9` | Scaffold background (all screens) |
| `surface` / `surfaceWhite` | `#FFFFFF` | Cards, inputs, nav bar |
| `chipBg` | `#F3F4F6` | Chips, secondary surfaces |
| `taskActionBg` | `#E8F8F0` | Task tile action area |

### Text

| Token | Hex | Usage |
|-------|-----|-------|
| `textPrimary` | `#1A1A1A` | Headings, body, titles |
| `textSecondary` | `#6B7280` | Subtitles, hints, metadata |
| `textOnDark` | `#FFFFFF` | Text on black buttons / dark indicators |

### Actions & semantics

| Token | Hex | Usage |
|-------|-----|-------|
| `ctaBlack` | `#000000` | Primary buttons (FilledButton), nav indicator |
| `accentGreen` | `#22C55E` | Success, enrollment status, active labels |
| `error` | `#DC2626` | Errors, logout, destructive |
| `warning` | `#F59E0B` | Incomplete profile, pending states |
| `info` | `#3B82F6` | Admin badge, informational |
| `star` | `#FFB800` | Ratings |
| `notificationBadge` | `#EF4444` | Notification dots |
| `border` / `divider` | `#E5E7EB` | Card borders, dividers |

### Color usage rules

- **Never** use raw `Colors.green` — use `accentGreen` or mint family
- Primary app actions: `FilledButton` with `backgroundColor: ctaBlack`, `foregroundColor: textOnDark`
- Secondary actions: `TextButton` or `OutlinedButton`
- Status text: `accentGreen` (assigned), `warning` (pending), `info` (admin), `textSecondary` (neutral)

---

## Spacing scale

| Token | Value | Typical use |
|-------|-------|-------------|
| `spacingXs` | 4px | Tight gaps |
| `spacingSm` | 8px | List item internal gaps |
| `spacingMd` | 16px | Standard padding, form field gaps |
| `spacingLg` | 24px | Section spacing, screen padding |
| `spacingXl` | 32px | Large section breaks |

### Border radius

| Token | Value | Usage |
|-------|-------|-------|
| `radiusSm` | 12px | Nav tiles, small chips |
| `radiusMd` | 16px | Cards, inputs, list tiles |
| `radiusLg` | 24px | Large cards |
| `radiusXl` | 32px | Student bottom nav pill, auth cards |

---

## Typography

Configured in `lib/core/theme/app_theme.dart`.

| Locale | Font family |
|--------|-------------|
| Arabic (`ar`) | **Cairo** (Google Fonts) |
| English (`en`) | **Inter** (Google Fonts) |

### Text styles (Material 3 mapping)

| Style | Weight | Color |
|-------|--------|-------|
| `headlineLarge/Medium` | 700 | textPrimary |
| `titleLarge` | 700 | textPrimary |
| `titleMedium` | 600 | textPrimary |
| `bodyLarge` | 400 | textPrimary |
| `bodyMedium` | 400 | textSecondary |
| `labelLarge` | 600 | context-dependent |

### Rules

- Screen titles: `AppBar` or `headlineSmall` bold
- Form labels: `InputDecoration.labelText` (theme handles fill)
- Do not hardcode font sizes unless necessary — prefer `Theme.of(context).textTheme`

---

## Components catalog

### Layout

| Widget | Path | Purpose |
|--------|------|---------|
| `AdminFormLayout` | `shared/widgets/admin_form_layout.dart` | Centered 720px form column |
| `AdminSwitchField` | same file | RTL-safe label + switch row |
| `ResponsiveLayout` | `core/responsive/responsive_layout.dart` | Horizontal padding helper |
| `Breakpoints` | `core/responsive/breakpoints.dart` | `isMobileContext`, `value()` |

### Feedback

| Widget | Purpose |
|--------|---------|
| `AsyncStateView` | loading / error / empty / child |
| `LoadingWidget` | Centered spinner |
| `EmptyWidget` | Icon + optional title + message |
| `AppErrorWidget` | Error with retry |
| `AdminStatCard` | Dashboard metric card |

### Student-specific

| Widget | Purpose |
|--------|---------|
| `LessonCard` | Lesson list item |
| `TaskTile` | Daily task row on home |
| `SectionHeader` | Title + "See all" action |

### Admin-specific

| Widget | Purpose |
|--------|---------|
| `AdminDataTable` | Tabular admin data |
| `AdminStatCard` | Dashboard stats grid |

### Buttons

| Widget | Purpose |
|--------|---------|
| `AppButton` | Styled button wrapper (legacy/shared) |

---

## Navigation patterns

### Student (mobile-first)

- **Bottom NavigationBar** inside rounded white pill (`borderRadius: 32`)
- Black indicator (`ctaBlack`), white selected icon
- 5 tabs: Home, Lessons, Calendar, Scores, Profile
- Margin: `20px` horizontal, `20px` bottom

### Admin (desktop-first)

- **Left sidebar** on tablet/desktop (white surface, mint header)
- **Drawer** on mobile with same destinations
- 11 items: Dashboard, Waves, Levels, Lessons, Users, Pending Users, Invitations, Attendance, Grades, Reports, Announcements
- No global FAB on shell — each section has its own FAB with unique `heroTag`

---

## Form & input patterns

- Inputs: filled white, `borderRadius: 16`, no visible border (theme)
- Dropdowns: `DropdownButtonFormField` with localized labels
- Admin edit screens: full-page scrollable form, save in AppBar + bottom button
- Dialogs: `SingleChildScrollView` content, loading spinner on save button
- Image pick: `CircleAvatar` tap → `image_picker` → `StorageRepository.uploadAvatar`

---

## RTL guidelines

- App wraps all routes in `Directionality(textDirection: TextDirection.rtl)` in `app.dart`
- Use `AlignmentDirectional` / `EdgeInsetsDirectional` when alignment matters
- `AdminSwitchField` keeps label and switch in one `Row` — do not split to screen edges
- Chevron on list tiles: `Icons.chevron_left` (points back in RTL)
- Test all new screens in Arabic RTL before shipping

---

## Responsive rules

| Context | Behavior |
|---------|----------|
| Admin forms | `AdminFormLayout` max 720px centered |
| Dashboard grid | 2 cols mobile, 2 tablet, 4 desktop; `childAspectRatio` ~1.05–1.15 |
| Landing page | Marketing sections stack on mobile |
| Attendance scanner | 280px height mobile, 360px desktop |

---

## Screen-specific UX notes

### Web landing (`WebLandingScreen`)

- Hero, feature grid, how-it-works steps, CTA to signup
- Professional marketing tone (AR + EN via l10n)

### Complete profile

- Required before student home access
- Photo optional but encouraged
- Saves → redirects to `/home` (may still show pending assignment)

### Pending assignment (student)

- `EmptyWidget` with title "Waiting for your wave"
- Shown on Home, Lessons, Calendar when no enrollment

### User detail (admin)

- Full profile view + edit all fields
- Wave/level assignment for students only
- Status chips: role, profile complete, enrollment

### Attendance scanner

- Must select wave + lesson first
- Then camera scanner + manual token fallback
- Works on web (camera permission required)

---

## Assets

```
assets/images/
├── onboarding_bg.png
├── lesson_hero.png
└── .gitkeep
```

---

## Anti-patterns (avoid)

- ❌ Multiple FABs without unique `heroTag` in admin shell
- ❌ Hardcoded Arabic/English strings in widgets — use ARB
- ❌ Storing secrets in Flutter beyond anon key
- ❌ `Spacer` + unbounded Column in fixed-height grids (causes overflow)
- ❌ Requiring wave/level for admin users
- ❌ Using deprecated `features/admin/view/admin_shell.dart`
