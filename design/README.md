# Design tokens

`tokens.json` is the single source of truth for colour, spacing, radius, type scale, sizes, breakpoints, elevation and motion (plan 7.1). Do not edit the generated files by hand.

## Regenerate and check

```bash
python design/generate_tokens.py          # write the generated files
python design/generate_tokens.py --check  # CI: fail if the generated files are out of date
```

Outputs:
- `web/src/styles/generated/tokens.css` — CSS custom properties for the web console (imported by `web/src/styles/global.css`).
- `mobile/lib/core/theme/tokens.dart` — Dart constants for the Flutter app, mapped to the Material theme in `mobile/lib/core/theme/app_theme.dart`.

The generator has no third-party dependencies (Python 3.10+). CI runs `--check` and fails if the generated files are out of date.

## Rules (from plan 7.1 and 8.3)

- Neutral greys, one primary colour (`primary.500` #1F5FCB), one accent (`accent.500` #0F7E78), semantic colours only for status.
- Brand colour and logo are configurable per organisation in Phase 9; defaults come from these tokens.
- 4/8 px spacing scale. Type sizes 12, 14, 16, 20, 24. Tabular numbers for counts, money and dates.
- One radius family (6 px small, 8 px medium). One icon set: Lucide (ISC licence) for the web console, added with the first real web UI in Phase 2; the Phase 1 web shell uses no icon library and the mobile shell uses the `material_ui` default icons (BSD-3-Clause, listed in `docs/requirements/dependency-register.md`). Record Lucide in the dependency register when it is added. No emoji icons.
- No gradients, glass, glows, decorative shapes or unnecessary animation.
- Light theme only in v1. Dark mode is out of scope (plan 4.9).
- Tap targets at least 48 px (dp) on mobile. Focus ring 2 px outside the control, visible on every interactive element.
- Contrast: WCAG 2.2 AA. Text on `primary.500` is white (check ≥ 4.5:1 in Phase 1 token test); `warningFg`, `dangerFg`, `successFg` colours are chosen on their tinted backgrounds.
- Status is never shown by colour alone: pair with text or icon.

## Currency and date display (assumption A1)

- INR with Indian grouping: `₹12,50,000`, compact `₹12.5 L`, `₹1.25 Cr` where space is small; store numeric(14,2) and ISO currency from the API.
- Dates in organisation timezone, format `22 Dec 2026, 10:00` (24-hour clock). Relative labels ("Today", "Overdue 2 days") always include the absolute date on detail views.
- Phone display in national format with +91 default; stored E.164 from the API.
