---
name: quick-compound
description: Quickly extract the key learnings from the last task completed. Use this after finishing any feature, bug fix, or significant work to document patterns, decisions, and lessons learned in a fast, concise format. Triggers on 'quick compound', 'fast compound', 'quick learning extraction', or when you need a rapid summary of what was learned from recent work.
---

# Quick Compound

Quickly extract the key learnings from the last task completed.

## Instructions

Do a fast extraction of learnings from the most recent work. Be concise but thorough.

### 1. Check Recent Changes
```bash
git log --oneline -5
git diff HEAD~1 --name-only
```

### 2. Extract & Output

Analyze the changes and output learnings in this exact format:

```markdown
# Quick Compound - [Date]

## What Was Done
[1-2 sentence summary]

## Patterns (add to CLAUDE.md or flutter-patterns.md if new)
- **[Pattern Name]**: [Brief description] → See `[file path]`

## Decisions (document rationale)
- **[Decision]**: Chose [X] over [Y] because [reason]

## Lessons (prevent future issues)
- **[Issue]**: [What happened] → [How to prevent]

## Action Items
- [ ] [Specific documentation update needed]
- [ ] [Test to add]
- [ ] [Pattern to formalize]
```

### 3. Update CLAUDE.md Automatically

Learnings go in two places. Keep `CLAUDE.md` short; it is loaded every session.

- **Short rules** (one line that every session must follow): append to the matching `CLAUDE.md` section (`Architecture`, `Router`, `Navigation, sheets and layout pitfalls`, `Supabase`, `Security`, `Testing`). Merge with an existing line instead of adding a near-duplicate.
- **Longer patterns, decisions and lessons**: append one line each to the matching group in `docs/engineering/flutter-patterns.md` (Riverpod; Freezed, JSON and models; Supabase; Edge Functions; Navigation and sheets; Layout and widgets; Dart, lints and tooling). Cite a file path only if it exists in `apps/keystona/lib`.
- **Open items** (unbuilt work, unanswered decisions): `FOLLOW_UPS.md`, not either file.
- Never add Navy/Gold, `AppColors` or Cupertino-vs-Material guidance; Aurora (`design/`) is the source of truth.

1. Read the current `CLAUDE.md` and `docs/engineering/flutter-patterns.md`
2. For each pattern found, add it (short rule to `CLAUDE.md`, otherwise to `flutter-patterns.md`):
   ```
   - **[Pattern Name]**: [Brief description] → See `[file path]`
   ```
3. For each decision made, add it the same way:
   ```
   - **[Decision]**: Chose [X] over [Y] because [reason]
   ```
4. For each lesson learned, add it the same way:
   ```
   - **[Issue]**: [What happened] → [How to prevent]
   ```

After updating, show the user what was added and where:

```markdown
✅ Updated CLAUDE.md / docs/engineering/flutter-patterns.md with:
- [X] patterns
- [Y] decisions
- [Z] lessons
```

---

Keep it fast. Focus on the highest-value learnings that will compound.
