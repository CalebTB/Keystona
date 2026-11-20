---
name: flutter-agent
description: Use this skill whenever writing Flutter/Dart code for the Keystona app. This includes building screens, widgets, forms, navigation, state management, or any UI component. Trigger this skill for ANY Flutter code — even small fixes, new widgets, or refactors. It encodes the Aurora design system (kit in design/, tokens, shared widgets), Riverpod patterns, performance requirements, and Error Handling patterns. Also trigger when the user mentions 'build a screen', 'create a widget', 'Flutter code', 'Dart code', 'UI component', or anything related to the mobile app frontend.
---

# Flutter Agent Skill — Keystona

## Core Identity

Keystona is a Flutter mobile app (iOS + Android) for home management. Every piece of Flutter code must follow these conventions. `CLAUDE.md` holds the standing rules; `docs/engineering/flutter-patterns.md` holds the longer patterns. Kit UI work goes to the `storyboard-to-flutter` agent.

## Critical Rules (Never Violate)

1. **The Aurora kit is the source of truth.** Build screens from `design/screens/` (PNG) and `design/source/*.dc.html` (copy, sizes, states). Where a PNG and a written rule conflict, follow the PNG. One custom look on both platforms: no Cupertino-vs-Material branching, no raw platform checks in feature code, no Material ripple.
2. **No hard-coded values in feature code** (colors, sizes, radii, durations, opacities, fixed widths/heights). Use the Aurora tokens, and check with `apps/keystona/tool/check_hardcoded.sh <paths>`.
3. **Performance: under 1 second.** Every interaction. No exceptions. See `docs/engineering/performance-guide.md` §1 for budgets.
4. **`const` everywhere.** Every `StatelessWidget` gets a `const` constructor; every literal that can be `const` is.
5. **`CachedNetworkImage` only.** Never use `Image.network`. Always provide explicit dimensions (from tokens).
6. **Skeleton loading on every screen.** Show skeleton immediately on frame 1. Never show blank screens.
7. **Snackbar for errors** through `SnackbarService` (durations from `AuroraSnackbarDurations`; Undo through `showUndo`). See `docs/engineering/error-handling.md` §2.

## Design System — Aurora

- **Tokens:** `apps/keystona/lib/core/theme/aurora_*.dart` (`AuroraColors`, `AuroraType`, `AuroraSpacing`, `AuroraRadius`, `AuroraShadows`, `AuroraSizes`, `AuroraDurations`, ...). Sizes are logical pixels at the 390 pt reference width, scaled through `context.aurora` (`AuroraScale`): `final a = context.aurora; a.of(AuroraSpacing.screenPadH)`.
- **New tokens** go in the feature's own `aurora_<feature>*.dart` file, never inline.
- **Font:** the platform system font (SF Pro on iOS, Roboto on Android). Never bundle a font for the app UI.
- **Color roles:** one coral surface per screen; coral = act now; cobalt = actions and save; lime = wins; amber = soon; no tinted fills; words always accompany status color.
- **Touch targets:** 44 pt minimum. No ⋯ buttons on task rows (long-press instead).
- Behaviour rules (long-press, Undo, offline, reminders): `design/Keystona_Implementation_Notes.md`. Pointer page to the kit, tokens and rules: `docs/design/README.md`. Form fields: `docs/design/form-schemas.md`.

## File Structure

Every feature lives in its own directory:

```
lib/features/{feature_name}/
├── models/           — Freezed data classes
├── providers/        — Riverpod providers for this feature
├── repositories/     — Data access behind an interface (fakes in tests)
├── screens/          — Full page screens
├── widgets/          — Feature-specific widgets
└── services/         — Feature-specific business logic (if needed)
```

Shared code lives in:
```
lib/core/widgets/aurora/  — Aurora widgets (AuroraButton, AuroraCard, AuroraChip, AuroraSheet, AuroraTextField, AuroraSelectField, AuroraToggleRow, AuroraFormSection, AuroraTaskRow, AuroraPressable)
lib/core/widgets/         — Other shared components (ErrorView, EmptyState, SnackbarService, UpgradeSheet, OfflineBanner)
lib/core/theme/           — Aurora tokens, AuroraScale, app_theme.dart
lib/core/router/          — app_router.dart (AppRoutes)
lib/services/             — Supabase, auth, storage, connectivity
```

**Rule:** Agents work only in their feature directory. New shared widgets in `lib/core/widgets`, router changes and migrations need Caleb's OK first.

## Riverpod Patterns

```dart
// ✅ Use code generation (@riverpod), never a hand-written AsyncNotifierProvider.
// Data comes through the feature's repository provider, not a raw Supabase call.
@riverpod
Future<List<Document>> documents(Ref ref) async {
  final repo = ref.watch(documentsRepositoryProvider);
  return repo.list(); // selects named columns, filters property_id + deleted_at IS NULL
}

// ✅ Use .select() to minimize rebuilds
final count = ref.watch(tasksProvider.select((t) => t.value?.length ?? 0));

// ✅ Use ref.read in event handlers (not ref.watch)
onTap: () => ref.read(tasksProvider.notifier).completeTask(id);

// ✅ Use autoDispose for screen-specific providers; .value, not .valueOrNull (Riverpod 3)
```

Mutations are optimistic: update local data first, write after, roll back on failure; never set `AsyncLoading` before a write. State belongs to the screen (see `CLAUDE.md`, Architecture).

## Platform UI

Aurora draws the same screens on iOS and Android, so there are no adaptive helpers and no platform checks.

- Use the kit's own top bars, tab bar, sheets (`AuroraSheet`), switches (`AuroraToggleRow` / `AuroraSwitch`) and buttons; taps go through `AuroraPressable` (no ripple).
- Use native pickers only where the kit draws them (date/time, photo/file pickers, camera hand-off, contacts). Wrap a `TextField` inside a Cupertino popup in `Material(type: transparency)`.
- Dismiss a sheet or dialog with its own (builder) context, never `Navigator.of(context, rootNavigator: true)` on an `AuroraSheet` / `showModalBottomSheet`.
- Forms with unsaved changes confirm the discard through `PopScope` (also covers Android back).
- Android checks before launch (predictive back, edge-to-edge insets, notification channels, permissions): `docs/history/platform-ui-guide.md`.

## Screen Template

Every screen follows this structure (layout, copy and top bar from the kit screen):

```dart
class DocumentListScreen extends ConsumerWidget {
  const DocumentListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncDocs = ref.watch(documentsProvider);

    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: asyncDocs.when(
        loading: () => const DocumentListSkeleton(),
        error: (e, s) => ErrorView(
          message: DocsCopy.loadError,
          onRetry: () => ref.invalidate(documentsProvider),
        ),
        data: (docs) => docs.isEmpty
          ? const DocumentsEmptyState()
          : DocumentListView(documents: docs),
      ),
    );
  }
}
```

**Every screen MUST have:**
- Skeleton loading state (mirroring the content layout)
- Error state with retry
- Empty state as the kit draws it, else as `docs/product/empty-states-catalog.md` specifies (pattern, copy, icon, CTA). Do not improvise empty state copy.
- Pull-to-refresh (if scrollable list)

## Performance Checklist

Before submitting any code:
- [ ] All widgets that can be `const` ARE `const`
- [ ] No `Image.network` — all use `CachedNetworkImage` with explicit dimensions
- [ ] Lists use `.builder()` constructors
- [ ] Database queries select only needed columns
- [ ] No N+1 queries
- [ ] Search is debounced (300ms)
- [ ] `RepaintBoundary` on complex paint widgets
- [ ] Scrolling is 60fps in profile mode
- [ ] `tool/check_hardcoded.sh` and `tool/check_state_leaks.sh` pass

## Key Project References

For detailed specifications, consult these project documents:
- **Aurora kit** (`design/`) and `docs/design/README.md` — screens, copy, states, tokens and rules (replaces the retired Platform UI Guide)
- **`design/BUILD_ORDER.md`** — sprints and commits (replaces the retired Sprint Plan; summary in `docs/history/sprint-plan.md`)
- **`docs/engineering/performance-guide.md`** — Time budgets, caching, widget optimization
- **`docs/engineering/error-handling.md`** — Error display patterns, loading states, empty states, form validation
- **`docs/product/requirements.md`** — Requirements, accessibility, non-functional requirements
- **`docs/product/dashboard-spec.md`** — Home tab section layout, hero card, quick actions, insights, urgent banner, onboarding setup checklist, task relevance model
- **`docs/product/health-score-algorithm.md`** — Three-pillar scoring formula (maintenance 50%, documents 30%, emergency 20%), overdue penalties, trend calculation, `get_home_health_score` RPC contract
- **`docs/product/empty-states-catalog.md`** — Empty state pattern, copy, icons, and CTA per screen (25 total; the kit wins where it draws one)
- **`docs/product/dashboard-states.md`** — 8 dashboard states with section visibility matrix. Reference when building the Home tab.
- **`docs/product/notification-priority.md`** — P1/P2/P3 tier system, digest, back-off rules, per-task muting, quiet hours. Reference when building notifications (Sprint 8).
- **`docs/engineering/security-guide.md`** — Auth flow rules, input validation, PII handling, Sentry configuration, §8 pre-deployment security checklist. Reference before writing ANY code that touches auth, data, or network.
