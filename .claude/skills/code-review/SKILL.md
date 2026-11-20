---
name: code-review
description: Use this skill whenever reviewing Flutter/Dart code, Supabase queries, Edge Functions, or any code submitted by an agent for the Keystona app. Trigger when the user says 'review this code', 'check this feature', 'is this ready to merge', 'audit this PR', 'review agent output', 'code review', or when evaluating any code against project standards. Also trigger when looking at existing code to assess quality, find bugs, or suggest improvements. This skill provides a comprehensive checklist covering performance, platform compliance, security, error handling, and code conventions.
---

# Code Review Skill — Keystona

## Review Process

When reviewing code, run through these checklists in order. Flag issues as:
- 🔴 **Blocker** — Must fix before merge. App will break, be rejected, or have security issues.
- 🟡 **Warning** — Should fix. Performance impact, UX issue, or convention violation.
- 🟢 **Suggestion** — Nice to have. Cleaner code, better pattern, minor improvement.

## Checklist 1: Aurora & Platform Compliance

Aurora is one custom look on both platforms, built from the kit in `design/` (PNG wins over written rules). See `CLAUDE.md` (Design source of truth) and `docs/design/README.md`.

| Check | What to Look For | Severity |
|-------|-----------------|----------|
| Matches the kit | Layout, copy, states and links match `design/screens/*.png` and `design/source/*.dc.html` | 🔴 Blocker |
| Hard-coded values | Colors, sizes, radii, durations, opacities or fixed widths/heights in feature code instead of `aurora_*.dart` tokens read through `context.aurora`; run `tool/check_hardcoded.sh <paths>` | 🔴 Blocker |
| Platform branching | `Platform.isIOS`, `defaultTargetPlatform` or Cupertino-vs-Material branches in feature code | 🔴 Blocker |
| Shared widgets | Kit components rebuilt locally instead of `lib/core/widgets/aurora/` (new core widgets need Caleb's OK) | 🟡 Warning |
| Touch feedback | Material ripple (`InkWell`) instead of `AuroraPressable` | 🟡 Warning |
| Touch targets | Interactive element under 44 pt | 🔴 Blocker |
| Color roles | More than one coral surface; coral used for save (cobalt); status color without words; tinted fills | 🟡 Warning |
| Task rows | ⋯ buttons on task rows instead of long-press | 🟡 Warning |
| Sheet dismissal | `Navigator.of(context, rootNavigator: true).pop()` on an `AuroraSheet` / `showModalBottomSheet` (pops the router's last page) | 🔴 Blocker |
| Safe area | Content under the notch, home indicator or Android gesture bar | 🔴 Blocker |
| Native pickers | Native pickers only where the kit draws them; `TextField` in a Cupertino popup wrapped in `Material(type: transparency)` | 🟡 Warning |

**Quick test:** run `tool/check_hardcoded.sh` and `tool/check_state_leaks.sh` on the changed paths, and grep for `Platform.isIOS` and `InkWell` in feature code.

## Checklist 2: Performance

| Check | What to Look For | Severity |
|-------|-----------------|----------|
| `Image.network` | Any usage → must be `CachedNetworkImage` | 🔴 Blocker |
| Image dimensions | All images have explicit width/height (no layout shift) | 🔴 Blocker |
| `select('*')` on lists | List queries must specify exact columns | 🟡 Warning |
| N+1 queries | Multiple sequential Supabase calls for related data → use nested select | 🔴 Blocker |
| Missing pagination | List queries without `.range()` or `.limit()` | 🟡 Warning |
| `const` constructors | `StatelessWidget` without `const` constructor | 🟡 Warning |
| `const` literals | `EdgeInsets`, `BorderRadius`, `TextStyle`, `SizedBox` without `const` | 🟡 Warning |
| `.builder()` lists | `ListView` or `GridView` without `.builder()` for dynamic lists | 🔴 Blocker |
| Debounced search | Search text field without debounce (300ms minimum) | 🔴 Blocker |
| `RepaintBoundary` | Complex `CustomPainter` widgets without `RepaintBoundary` | 🟡 Warning |
| `ref.watch` in handlers | `ref.watch` inside `onTap` or `onPressed` (should be `ref.read`) | 🔴 Blocker |
| Provider scope | Watching an entire provider when only one field is needed (use `.select()`) | 🟡 Warning |

## Checklist 3: Error Handling & UX

| Check | What to Look For | Severity |
|-------|-----------------|----------|
| Missing skeleton | Screen has no loading state or uses `CircularProgressIndicator` alone | 🔴 Blocker |
| Missing empty state | List screen with no empty state widget | 🔴 Blocker |
| Missing error state | `asyncValue.when()` without error handler, or error handler that just shows text | 🟡 Warning |
| Snackbar for errors | Errors shown via `AlertDialog` instead of snackbar | 🟡 Warning |
| Undo on delete | Soft delete without undo snackbar | 🟡 Warning |
| Form validation | No `validator` on required `TextFormField` inputs | 🔴 Blocker |
| Validation timing | Validation only on submit (should also be on blur for required fields) | 🟡 Warning |
| Save button spinner | Save button doesn't show loading state while saving | 🟡 Warning |
| Free tier check | Create action without checking tier limits first | 🔴 Blocker |
| Offline handling | No connectivity check before network calls (non-Emergency features) | 🟡 Warning |

## Checklist 4: Security & Data

| Check | What to Look For | Severity |
|-------|-----------------|----------|
| Missing `property_id` filter | Query doesn't filter by `property_id` | 🔴 Blocker |
| Missing `deleted_at` filter | Query on soft-delete table without `.is_('deleted_at', null)` | 🔴 Blocker |
| Hardcoded user ID | User ID hardcoded or passed from client for auth (should use `auth.uid()` in RLS) | 🔴 Blocker |
| Sensitive data in logs | `print()` or `debugPrint()` with user data left in code | 🟡 Warning |
| Missing error catch | Supabase calls without try/catch | 🟡 Warning |
| Storage path structure | File uploads not following `{userId}/{propertyId}/filename` pattern | 🔴 Blocker |
| Signed URL caching | Signed URLs cached beyond 1 hour (they expire) | 🟡 Warning |

## Checklist 5: Code Quality

| Check | What to Look For | Severity |
|-------|-----------------|----------|
| File location | Code in wrong directory (e.g., feature code in `lib/core/`) | 🟡 Warning |
| Widget extraction | Build methods returning widgets instead of extracted widget classes | 🟡 Warning |
| Magic numbers | Hardcoded dimensions, durations, or limits without constants | 🟡 Warning |
| Missing `key` | Widgets in lists without proper `key` parameter | 🟡 Warning |
| Dead code | Commented-out code or unused imports | 🟡 Warning |
| Naming conventions | Files not in `snake_case`, classes not in `PascalCase` | 🟡 Warning |
| `mounted` check | `setState` or `context` usage after async gap without `mounted` check | 🔴 Blocker |
| Disposed controller | `TextEditingController` or `ScrollController` not disposed | 🟡 Warning |

## Checklist 6: Completeness

| Check | What to Look For | Severity |
|-------|-----------------|----------|
| Acceptance criteria | Every commit line for the sprint in `design/BUILD_ORDER.md` done, and the kit screens' states built | 🔴 Blocker |
| Edge cases | All edge cases from `docs/engineering/error-handling.md` §14 for the feature handled | 🟡 Warning |
| Routes provided | Agent delivered list of routes to add to router | 🟡 Warning |
| Shared code flagged | Agent documented any shared code they needed or created | 🟡 Warning |
| Widget tests | At minimum: list screen, detail screen, create form | 🟡 Warning |
| `flutter analyze` | Zero warnings | 🔴 Blocker |
| `flutter test` | All tests pass | 🔴 Blocker |

## Review Output Format

After reviewing, provide a summary:

```
## Code Review: {Feature Name}

### Summary
{1-2 sentence overview}

### 🔴 Blockers ({count})
1. {file}:{line} — {description} — {fix}
2. ...

### 🟡 Warnings ({count})
1. {file}:{line} — {description} — {fix}
2. ...

### 🟢 Suggestions ({count})
1. {file}:{line} — {description}
2. ...

### Verdict
- [ ] ✅ Ready to merge
- [ ] 🔄 Needs fixes (blockers must be resolved)
- [ ] ❌ Needs significant rework
```

## Common Patterns to Watch For

### The "It Works But..." Pattern
Code that functions but violates project conventions. Example: a screen that works but hard-codes a padding, or draws its own button instead of `AuroraButton`.

### The "Forgot the Edge Case" Pattern
Happy path works, but what happens when: the list is empty, the network is down, the user is on free tier, the file is too large, the data was deleted by another device?

### The "Premature Optimization" Pattern
Complex caching or state management when a simple query would be under budget. Don't over-engineer — but don't under-engineer either.

### The "Copy-Paste Drift" Pattern
Code copied from another feature that still references the wrong table, wrong route, or wrong model. Search for the original feature name in the new code.