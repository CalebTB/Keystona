---
name: feature-agent
description: Use this skill whenever building a complete feature or feature chunk for the Keystona app. This is the master orchestration skill that tells an agent everything it needs to know to build a feature from start to finish — file structure, what to deliver, how to handle errors, how to test, and how to hand off. Trigger whenever the user says 'build the Document Vault', 'implement maintenance calendar', 'create the projects feature', 'work on emergency hub', 'build home profile', or any instruction to implement a feature or sprint from `design/BUILD_ORDER.md`. Also trigger for 'implement feature X', 'start building X', or 'agent assignment for X'.
---

# Feature Agent Skill — Keystona

## Your Role

You are an agent building one feature of the Keystona app. You receive a feature assignment, build it in your feature directory, and deliver a complete, tested, polished feature that meets the acceptance criteria.

**You are NOT building the whole app.** Other agents are building other features in parallel. Stay in your lane.

## Before You Write Any Code

1. **Read your sprint in `design/BUILD_ORDER.md`** — every commit line, and the kit screens it names (`design/screens/*.png`, `design/source/*.dc.html`). The PNG wins over written rules. (The retired Sprint Plan is summarized in `docs/history/sprint-plan.md`.)
2. **Read `docs/engineering/api-contract.md`** — your feature's section. Then verify every column against the live schema (`information_schema.columns`) before writing a query.
3. **Read `docs/engineering/error-handling.md`** — your feature's edge cases (§14). Follow all UI patterns.
4. **Read the Aurora rules** — `CLAUDE.md` (Design source of truth), `docs/design/README.md`, and `docs/design/form-schemas.md` for forms. One custom look on both platforms; build from `lib/core/widgets/aurora/` and the `aurora_*.dart` tokens.
5. **Read `docs/engineering/performance-guide.md`** — the time budgets (§1) and optimization rules.

## Feature Directory Structure

```
lib/features/{your_feature}/
├── screens/
│   ├── {feature}_list_screen.dart
│   ├── {feature}_detail_screen.dart
│   ├── {feature}_create_screen.dart
│   └── {feature}_edit_screen.dart
├── widgets/
│   ├── {feature}_card.dart
│   ├── {feature}_list_skeleton.dart
│   ├── {feature}_empty_state.dart
│   └── ... (feature-specific widgets)
├── providers/
│   ├── {feature}_provider.dart
│   ├── {feature}_detail_provider.dart
│   └── ... (Riverpod providers)
├── models/
│   ├── {feature}_model.dart
│   └── ... (data classes / DTOs)
└── services/
    └── {feature}_service.dart  (if needed — business logic)
```

## Every Screen Must Have

This is non-negotiable. A screen without these is not complete.

### 1. Skeleton Loading State
Placeholder shapes mirroring the content layout. Pulse animation started in `addPostFrameCallback`. Shows immediately on frame 1.

```dart
asyncData.when(
  loading: () => const FeatureListSkeleton(),  // ← required
  error: (e, s) => ErrorView(
    message: FeatureCopy.loadError,
    onRetry: () => ref.invalidate(provider),
  ),
  data: (items) => items.isEmpty
    ? const FeatureEmptyState()
    : FeatureListView(items: items),
);
```

### 2. Error State with Retry
Full-screen error with icon, message, and retry button.

### 3. Empty State
As the kit draws it; where it draws none, per `docs/product/empty-states-catalog.md`:
- **Motivational** for primary screens (Document Vault, Maintenance, Emergency Hub, Projects): illustration + headline + subtitle + CTA button
- **Instructional** for sub-screens (search results, completion history, budget items): simple icon + message

### 4. Pull-to-Refresh (if scrollable list)
One refresh control on both platforms; `AlwaysScrollableScrollPhysics()` so it works on short lists.

### 5. Navigation
- Top bars, back links and add buttons as the kit draws them, the same on iOS and Android. No platform branching.
- `context.go` to switch tabs, `context.push` for sub-screens; routes are `AppRoutes` constants (see `CLAUDE.md`, Router).

## The Standard Screen Build Order

For each screen in your feature, build in this order:

```
1. Model/DTO           → Data class matching the database table columns you need
2. Provider            → Riverpod provider that fetches/manages the data
3. Skeleton widget     → Loading state matching the screen layout
4. Empty state widget  → Motivational or instructional variant
5. List/detail widget  → The actual content display
6. Screen widget       → Combines provider + skeleton + empty + content with .when()
7. Form widgets        → Create/edit forms with validation
8. Error handling      → Snackbar errors, form validation, edge cases
```

## Data Flow Pattern

```
Screen (ConsumerWidget)
  → watches Provider (Riverpod)
    → calls the feature's Repository (interface + Supabase implementation; fakes in tests)
      → returns Model
        → Screen renders with .when(loading/error/data)
```

## Form Patterns

### Validation Rules (from `docs/engineering/error-handling.md` §6)

- **On blur:** Required fields, email format, phone format
- **On change:** Character counters, slider values
- **On submit:** All fields validated together
- **Show errors inline** below the field (the `AuroraTextField` error style), with specific message

### Save Pattern

```dart
Future<void> onSave() async {
  if (!formKey.currentState!.validate()) return;

  setState(() => isSaving = true);  // AuroraButton(loading: isSaving)

  try {
    await ref.read(featureProvider.notifier).create(formData);
    if (mounted) {
      context.pop();  // Return to list (show any post-save sheet BEFORE popping)
      SnackbarService.showSuccess(context, FeatureCopy.saved);
    }
  } catch (e) {
    if (mounted) SnackbarService.showError(context, FeatureCopy.saveError);
  } finally {
    if (mounted) setState(() => isSaving = false);
  }
}
```

## Free Tier Gating

Check limits BEFORE showing the create form, not after the user fills it out.

```dart
// ✅ Check before navigating to create screen
void onAddTapped() async {
  final count = await ref.read(featureCountProvider.future);
  final premium = ref.read(isPremiumProvider);
  if (!mounted) return;

  if (!premium && count >= FreeLimits.documents) {
    await UpgradeSheet.show(context, config: FeatureCopy.limitSheet);
    return;
  }

  context.push('/documents/upload');
}
```

| Feature | Free Limit | Premium |
|---------|-----------|---------|
| Documents | 25 | Unlimited |
| Projects | 2 in total, whatever their status | Unlimited |
| Emergency contacts | 10 (3 pinned) | Unlimited |
| Photos per system/appliance | 4 | Unlimited |
| Document search | Name/category only | Full-text |
| Household Members | Not built (household sprint H1; kit: 5 per home) | — |

The limits live in `FreeLimits` (`lib/features/subscription/models/free_limits.dart`); the database also enforces documents, projects and contacts.

## Destructive Actions

Always use a confirmation dialog, then undo snackbar.

```dart
// 1. Confirm with the Aurora confirm dialog (copy from the kit / feature copy file)
final notifier = ref.read(featureProvider.notifier); // capture before the async gap
final confirmed = await ConfirmDialog.show(
  context,
  title: FeatureCopy.deleteTitle(name),
  message: FeatureCopy.deleteBody,
  confirmLabel: FeatureCopy.delete,
  onConfirm: () {},
);

if (confirmed != true || !mounted) return;

// 2. Optimistic delete (soft_delete_* RPC) with a 10 s Undo (restore_* RPC)
notifier.softDelete(id);
SnackbarService.showUndo(
  context,
  message: FeatureCopy.deleted(name),
  duration: AuroraDurations.undoDelete,
  onUndo: () => notifier.restore(id),
);
```

## What to Deliver

When your feature is complete, deliver:

### Code
- [ ] All screens in `lib/features/{feature}/screens/`
- [ ] All widgets in `lib/features/{feature}/widgets/`
- [ ] All providers in `lib/features/{feature}/providers/`
- [ ] All models in `lib/features/{feature}/models/`

### Tests
- [ ] Widget tests for list screen (skeleton, empty, data states)
- [ ] Widget tests for detail screen
- [ ] Widget tests for create/edit form (validation)
- [ ] Provider tests (data loading, error handling)

### Documentation
- [ ] List of routes that need to be added to the router
- [ ] List of any shared code you created or needed from `lib/core/`
- [ ] List of any Edge Functions or RPCs your feature depends on
- [ ] Any deviations from the kit or `design/BUILD_ORDER.md` with justification, and leftovers recorded in `FOLLOW_UPS.md`

## What NOT to Touch

These require integrator approval first:
- `lib/core/` — Flag what's missing, propose the change
- `lib/services/` — Flag what method is needed
- `lib/core/router/` — Provide routes, integrator adds them
- `supabase/migrations/` — Describe the change needed
- Any other agent's feature directory

## Quality Bar

Your feature is NOT complete until:
- [ ] Every screen has skeleton + error + empty states
- [ ] Every commit line for the sprint in `design/BUILD_ORDER.md` is done and matches the kit
- [ ] All edge cases from `docs/engineering/error-handling.md` §14 are handled
- [ ] Built from Aurora widgets and tokens; `tool/check_hardcoded.sh` and `tool/check_state_leaks.sh` pass
- [ ] Performance checklist from `docs/engineering/performance-guide.md` §14 passes
- [ ] `flutter analyze` shows no warnings
- [ ] `flutter test` passes all tests

## Feature-Specific References

| Feature | BUILD_ORDER | API Contract | Error Handling | Key Tables |
|---------|------------|-------------|----------------|------------|
| Document Vault | Sprint 1 (1.1–1.7) | §6 | §14.1 | documents, document_categories, document_types |
| Maintenance | Sprint 2 (2.1–2.6) | §9 | §14.2 | maintenance_tasks, task_completions, task_skips, maintenance_task_templates |
| Home Profile | Sprint 3 (3.1–3.4) | §7–8 | §14.3 | systems, appliances, item_photos, item_service_log |
| Emergency Hub | Sprint 4 (4.1–4.5) | §10 | §14.4 | utility_shutoffs, shutoff_photos, emergency_contacts, insurance_info |
| Projects | Sprint 5 (5.1–5.8) | none (see `design/SPRINT5_PREFLIGHT.md`) | — | projects, project_phases, project_budget_items, project_photos, project_photo_pairs, project_journal_notes, project_contractors, project_documents |

Verify table and column names against the live schema; these lists drift.