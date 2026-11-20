---
name: auto-compound
description: Wrapper for compound-engineering:workflows:compound that automatically updates CLAUDE.md. Use this to get the best of both worlds - the comprehensive compound-engineering workflow plus automatic CLAUDE.md updates. Triggers on 'auto compound', 'workflows compound with updates', or when you want compound learning extraction that automatically documents to CLAUDE.md.
---

# Auto-Compound Wrapper

Runs the compound-engineering:workflows:compound skill and automatically updates CLAUDE.md with the results.

## Instructions

Follow these steps in order:

### Step 1: Run Compound Engineering Workflow

Invoke the compound-engineering workflow using the Skill tool:

```
Skill tool with:
- skill: "compound-engineering:workflows:compound"
```

Wait for the workflow to complete and capture its output.

### Step 2: Parse the Output

The compound-engineering:workflows:compound skill outputs learnings in a structured format. Extract:

1. **Patterns** - Look for sections labeled "Pattern:", "Code pattern:", "Architecture pattern:", etc.
2. **Decisions** - Look for sections labeled "Decision:", "Choice:", "Selected:", etc.
3. **Lessons** - Look for sections labeled "Lesson:", "Bug:", "Issue:", "Problem:", etc.

### Step 3: Update CLAUDE.md

Learnings go in two places. Keep `CLAUDE.md` short; it is loaded every session.

- **Short rules** (one line that every session must follow): append to the matching `CLAUDE.md` section (`Architecture`, `Router`, `Navigation, sheets and layout pitfalls`, `Supabase`, `Security`, `Testing`). Merge with an existing line instead of adding a near-duplicate.
- **Longer patterns, decisions and lessons**: append one line each to the matching group in `docs/engineering/flutter-patterns.md` (Riverpod; Freezed, JSON and models; Supabase; Edge Functions; Navigation and sheets; Layout and widgets; Dart, lints and tooling). Cite a file path only if it exists in `apps/keystona/lib`.
- **Open items** (unbuilt work, unanswered decisions): `FOLLOW_UPS.md`, not either file.
- Never add Navy/Gold, `AppColors` or Cupertino-vs-Material guidance; Aurora (`design/`) is the source of truth.

Read the current `CLAUDE.md` and `docs/engineering/flutter-patterns.md`, then add the extracted learnings:

**For Patterns:**
```markdown
- **[Pattern Name]**: [Brief description] → See `[file path]`
```

**For Decisions:**
```markdown
- **[Decision]**: Chose [X] over [Y] because [reason]
```

**For Lessons:**
```markdown
- **[Issue]**: [What happened] → [How to prevent]
```

Where they go:
- Short rules go in the matching `CLAUDE.md` section
- Longer patterns, decisions and lessons go in the matching group of `docs/engineering/flutter-patterns.md`

### Step 4: Confirm Updates

Show the user what was added:

```markdown
✅ Ran compound-engineering:workflows:compound
✅ Updated CLAUDE.md / docs/engineering/flutter-patterns.md with:
- [X] patterns
- [Y] decisions
- [Z] lessons

## Summary of Updates

### Patterns Added:
- [Pattern 1]
- [Pattern 2]

### Decisions Added:
- [Decision 1]

### Lessons Added:
- [Lesson 1]
```

---

## Usage

Simply invoke:
```bash
/auto-compound
```

This runs the full compound-engineering workflow and automatically updates CLAUDE.md.

## When to Use

- After completing major features
- After fixing complex bugs
- End of sprint/week reviews
- When you want comprehensive analysis + automatic documentation

## Difference from /compound

- `/compound` - Your local skill, fast, Keystona-specific
- `/auto-compound` - Wraps compound-engineering plugin, more comprehensive, auto-updates CLAUDE.md
- `/workflows:compound` - Plugin only, no auto-update
