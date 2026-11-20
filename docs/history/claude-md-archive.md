# CLAUDE.md archive (history note)

Last reviewed: 2026-11-19. This note replaces the old long CLAUDE.md (about 440 lines, trimmed on 2026-10-19). The full text is in git history: `git log --follow -- docs/history/claude-md-archive.md`. Before this move the file was `CLAUDE_ARCHIVE.md` at the repo root.

## What the old file contained

- Project overview, brand, the 5-tab navigation, the agents and skills tables, and CLI examples for invoking them.
- A "Design Source of Truth" section for the Aurora kit. It was added late, on top of older Navy/Gold guidance that it marked SUPERSEDED.
- Architecture: feature folders, Riverpod rules, the four screen states, database query rules, performance and security rules.
- A documentation index for `keystona-project-files/HomeTrack_*.md`. Those files are now under `docs/`.
- About 100 **Patterns**, 50 **Decisions** and 70 **Lessons**, collected with `/compound` after each issue. Most were tied to a file path.
- The philosophy: ship complete, feature-first, document everything, agent-native.

## What was retired

- **The Navy/Gold design system**: `AppColors` (and its domain tokens for contractors, photo badges, shadows, the nav bar and the paywall gradient), `AppTextStyles` as getters because of `GoogleFonts` and the Outfit font, and the `AppSizes` / `AppRadius` / `AppPadding` 4 px grid. Aurora tokens (`lib/core/theme/aurora_*.dart`) and the platform system font replace them.
- **iOS-first adaptive widgets**: Cupertino on iOS and Material on Android, `_IOSFoo` / `_AndroidFoo` widget pairs, `Theme.of(context).platform` checks, `CupertinoPageScaffold` workarounds (nav bar overlap, `SliverPersistentHeader` crash), `CupertinoSliverRefreshControl` vs `RefreshIndicator`, generic `CupertinoActionSheet` enum pickers, `BottomNavigationBar`, and the iOS FAB built from `Stack` + `Positioned`. See `docs/history/platform-ui-guide.md`.
- **`PlaceholderScreen` as the pattern for every unbuilt route.** Routes now point at real screens. Only two placeholders remain: saved homes (Sprint 10) and the notifications inbox (Sprint 8).
- **The `isPremiumProvider` stub** (`Provider((ref) => false)`). The provider is real now: it resolves through `PremiumAccess.resolve`.
- **"All service providers co-located in `lib/services/providers/service_providers.dart`".** The file still holds the core service providers (auth, storage, connectivity, `isPremiumProvider`), but feature data access sits behind repository interfaces, with each feature exposing its own providers.
- **"Development Commands: code will be in a separate repo".** The app lives in `apps/keystona/` in this repo.
- **Advice that was wrong or that the code has outgrown**:
  - "Dismiss `showCupertinoModalPopup` with `rootNavigator: true`." The current rule is to dismiss with the sheet's own context.
  - `AsyncValue.guard` after a write. Mutations are now optimistic.
  - A shared `pairId` column for before/after photos. There is now a `project_photo_pairs` table.
  - The `appliancesProvider` / by-system tab notes and the nearing-end-of-life threshold of 0.75. Sprint 3 replaced both with lifespan bands.
  - Color-audit exemptions and `sed` sweeps for `AppColors`.
  - Gold PRO badges.
- Per-file pointers (`→ lib/features/...`). Many of those files were deleted or rewritten when screens were rebuilt to the kit.

## Where the still-true entries live

- **`CLAUDE.md`** (loaded every session): Riverpod rules, optimistic mutations, screen-scoped state, repositories, Freezed and JSON, services and stubs, the router, sheets and layout pitfalls, Supabase rules (column checks, soft-delete RPCs, `anon` grants, migrations), Edge Function basics, security and testing.
- **`docs/engineering/flutter-patterns.md`** (read on demand): the rest of the still-useful patterns, decisions and lessons, grouped by topic, one line each.
- Product rules that came out of these entries (free limits, Undo durations, offline scope) are in `FOLLOW_UPS.md` and the `design/SPRINT*_PREFLIGHT.md` files.
