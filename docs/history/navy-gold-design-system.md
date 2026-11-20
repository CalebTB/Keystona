# Navy/Gold design system (retired)

Last reviewed: 2026-11-19. A record of the app's first visual system, from the days when the app was called **HomeTrack**. Do not build from it.

## What it was

- **Palette:** Deep Navy `#1B2A4A` primary, Gold `#C9A84C` accent, Warm Off-White `#FAF8F5` background (later `#F3F0EB`), plus per-domain additions (contractor, photo-badge, shadow, nav-bar, trial-banner and paywall-gradient colors).
- **Type:** Outfit (bold) for headlines and Plus Jakarta Sans for body, loaded through `google_fonts`.
- **Code:** `AppColors`, `AppTextStyles` (getters, because GoogleFonts builds styles at runtime), and a 4 px grid in `AppSizes` / `AppRadius` / `AppPadding` under `lib/core/theme/`.
- **Components:** iOS-first adaptive widgets (Cupertino on iOS, Material on Android) per the Platform UI Guide ([summary](platform-ui-guide.md)); gold PRO badges on gated features; a navy budget header and gold progress bars.

## Why it was replaced

The Aurora kit (`design/`) redrew every screen: white paper canvas, ink text, coral for act now, cobalt for actions, lime/olive for wins, amber for soon, no tinted fills, and the platform system font. Every screen was rebuilt to the kit by sprint (see `design/BUILD_ORDER.md`). The interim written specs `Keystona_Aurora_Design_System.md`, `Keystona_Aurora_Component_Library.md`, `Keystona_Screen_Inventory.md` and `AURORA_UI_AUDIT_REPORT.md` were deleted once the kit covered them.

## What was removed from the code

- The `AppColors` / `AppTextStyles` / `AppSizes` files and `google_fonts`.
- The last legacy Aurora aliases kept for unmigrated screens: `butter`, `coralDim`, `cobaltDim`, `limeDim`, `yellowDim` and `inkTertiary` (now `inkPlaceholder`), removed 2026-11-19.

Current system: [docs/design/README.md](../design/README.md). The full history of any of these files is in git (`git log --all -- '<path>'`).
