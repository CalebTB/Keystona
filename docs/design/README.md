# Design: where the Aurora system lives

Last reviewed: 2026-11-19

Keystona's design system is **Aurora**. It is defined by the kit in `design/` at the repo root, not by a written spec. This page points at the pieces; it does not repeat values.

## Source of truth, in order

1. **Kit screens:** `design/screens/sNN-*/NN-Name.png` (390 pt wide). Where a PNG and a written rule conflict, the PNG wins.
2. **Kit source:** `design/source/Name.dc.html` for exact copy, sizes, states (`renderVals()`) and links (`href` = route). It is a spec; never transpile it. px values are logical pixels at the 390 pt reference width.
3. **Build plan:** `design/BUILD_ORDER.md` (sprints and commits) and the dated `design/SPRINT*_PREFLIGHT.md` research notes.
4. **Behaviour a still screen can't show:** `design/Keystona_Implementation_Notes.md` (long-press menus, Undo, offline, reminders, the report).
5. **How to work from the kit:** `design/README.md`.

## In code

- **Tokens:** `apps/keystona/lib/core/theme/aurora_*.dart`: `AuroraColors`, `AuroraType`, `AuroraSpacing`, `AuroraRadius`, `AuroraShadows`, `AuroraSizes`, `AuroraBorders`, `AuroraDurations`, plus per-feature token files (`aurora_docs_*`, `aurora_home_*`, `aurora_projects_*`, ...). Sizes are read through `context.aurora` (`AuroraScale`) so they scale with the device.
- **Shared widgets:** `apps/keystona/lib/core/widgets/aurora/` (buttons, cards, chips, sheets, task rows, text/select fields, toggle rows, form sections). New shared widgets need Caleb's OK.
- **Guard:** `apps/keystona/tool/check_hardcoded.sh <paths>` fails on colors, sizes, radii, durations, opacities and other literals outside `lib/core/theme/`.

## Rules (from CLAUDE.md, "Design source of truth")

- One coral surface per screen; coral means act now.
- Cobalt for actions and save; lime/olive for wins and done; amber for soon.
- No tinted fills. Words always accompany status color.
- Platform system font (SF Pro on iOS, Roboto on Android); never bundle fonts.
- 44 pt minimum touch targets. One custom look on both platforms; no Material ripple.
- No ⋯ buttons on task rows; long-press instead.

## Other design docs

- [Form schemas](form-schemas.md): field-by-field rules for every Create and Edit form.
- History: the retired Navy/Gold system and the iOS-first adaptive guide are summarized in [../history/platform-ui-guide.md](../history/platform-ui-guide.md) and [../history/claude-md-archive.md](../history/claude-md-archive.md).
