---
name: compound
description: Extract and document patterns, decisions, and failures from recently completed work to make future development easier. Use this for comprehensive learning extraction after completing features, fixing complex bugs, or at the end of a sprint. Triggers on 'compound', 'compound learnings', 'extract learnings', 'document patterns', or when you need a thorough analysis of what was learned from recent work. This is the full version - use 'quick-compound' for a faster extraction.
---

# Compound Learnings Extraction

Extract and document patterns, decisions, and failures from recently completed work to make future development easier.

## Instructions

Analyze the recent work done in this codebase and extract learnings that should be documented. Follow this systematic process:

### Step 1: Identify Recent Changes

First, examine what was recently worked on:

```bash
# Check recent commits
git log --oneline -20

# See files changed in last commit
git diff HEAD~1 --name-only

# View the actual changes
git diff HEAD~1
```

### Step 2: Extract Patterns

Look for any NEW patterns that were established or discovered:

- **Code patterns**: New ways of structuring code, components, or modules
- **Architecture patterns**: How systems were connected or organized
- **Testing patterns**: New approaches to testing specific functionality
- **State management patterns**: How data flow was handled
- **API patterns**: New endpoint structures or data formats

For each pattern found, document it in this format:

```markdown
## Pattern: [Descriptive Name]

**When to use:** [Situations where this pattern applies]

**Implementation:**
[Code example or description]

**File reference:** [Path to example implementation]

**Related patterns:** [Any connected patterns]
```

### Step 3: Extract Decisions

Identify any significant DECISIONS that were made:

- **Technology choices**: Libraries, APIs, or tools selected
- **Architecture decisions**: How components were structured
- **Trade-off decisions**: Performance vs. readability, speed vs. completeness
- **Convention decisions**: Naming, file organization, code style

For each decision, document it in this format:

```markdown
## Decision: [What was decided]

**Context:** [The situation that required a decision]

**Options considered:**
1. [Option A] - [Pros/Cons]
2. [Option B] - [Pros/Cons]
3. [Option C] - [Pros/Cons]

**Chosen:** [Which option and why]

**Consequences:** [Trade-offs accepted, future implications]

**Date:** [When this decision was made]
```

### Step 4: Extract Failures & Lessons

Identify any FAILURES, bugs, or problems encountered and what was learned:

- **Bugs fixed**: What went wrong and why
- **Approaches that didn't work**: What was tried and abandoned
- **Performance issues**: Bottlenecks discovered
- **Integration problems**: Issues connecting systems
- **Edge cases discovered**: Unexpected scenarios

For each failure/lesson, document it in this format:

```markdown
## Lesson: [What went wrong or was discovered]

**Symptom:** [What was observed / the error or problem]

**Root cause:** [The actual underlying issue]

**Fix:** [How it was resolved]

**Prevention:** [How to avoid this in future work]

**Detection:** [How to catch this earlier next time]
```

### Step 5: Update CLAUDE.md Automatically

Learnings go in two places. Keep `CLAUDE.md` short; it is loaded every session.

- **Short rules** (one line that every session must follow): append to the matching `CLAUDE.md` section (`Architecture`, `Router`, `Navigation, sheets and layout pitfalls`, `Supabase`, `Security`, `Testing`). Merge with an existing line instead of adding a near-duplicate.
- **Longer patterns, decisions and lessons**: append one line each to the matching group in `docs/engineering/flutter-patterns.md` (Riverpod; Freezed, JSON and models; Supabase; Edge Functions; Navigation and sheets; Layout and widgets; Dart, lints and tooling). Cite a file path only if it exists in `apps/keystona/lib`.
- **Open items** (unbuilt work, unanswered decisions): `FOLLOW_UPS.md`, not either file.
- Never add Navy/Gold, `AppColors` or Cupertino-vs-Material guidance; Aurora (`design/`) is the source of truth.

1. Read the current `CLAUDE.md` and `docs/engineering/flutter-patterns.md`
2. For each pattern found, add it (short rule to `CLAUDE.md`, otherwise to `flutter-patterns.md`):
   ```markdown
   - **[Pattern Name]**: [When to use] → Implementation in `[file path]` → [Related patterns]
   ```
3. For each decision made, add it the same way:
   ```markdown
   - **[Decision]**: Chose [X] over [Y] because [reason]. Context: [context]. Trade-offs: [consequences]
   ```
4. For each lesson learned, add it the same way:
   ```markdown
   - **[Issue]**: [Symptom] → Root cause: [cause] → Prevention: [how to prevent]
   ```

### Step 6: Summary Report

Provide a summary of what was extracted:

```markdown
# Compound Learnings Report - [Date]

## Work Analyzed
[Brief description of the task/feature completed]

## Patterns Extracted: [count]
- [Pattern 1 name]
- [Pattern 2 name]

## Decisions Documented: [count]
- [Decision 1]
- [Decision 2]

## Lessons Learned: [count]
- [Lesson 1]
- [Lesson 2]

## CLAUDE.md / flutter-patterns.md Updated
✅ Added [X] patterns
✅ Added [Y] decisions
✅ Added [Z] lessons

## Additional Documentation Updates Needed
- [ ] Create test case for [lesson]
- [ ] Update feature-specific docs for [pattern]
- [ ] Add code comments for [complex logic]
```

---

## Usage Examples

**After completing a feature:**
```
/compound "Just finished implementing the document upload feature with OCR"
```

**After fixing a bug:**
```
/compound "Fixed the maintenance reminder notification timing bug"
```

**After a refactor:**
```
/compound "Refactored the home value tracking service"
```

**Weekly review:**
```
/compound "Review all work from this week"
```

---

## Keystona-Specific Areas to Watch

When analyzing Keystona work, pay special attention to:

- **Supabase patterns**: RLS policies, Edge Functions, real-time subscriptions
- **Flutter patterns**: Riverpod state management, offline-first data handling
- **Aurora design system**: New components, tokens, color roles, kit-vs-code differences
- **API integrations**: ATTOM, OCR, Weather API patterns
- **Cross-platform considerations**: Differences between mobile and web implementations

Always reference the existing project documentation:
- `CLAUDE.md` and `docs/engineering/flutter-patterns.md`
- Specs in `docs/` (product, engineering, design) and the kit in `design/` (`BUILD_ORDER.md`, `Keystona_Implementation_Notes.md`, sprint pre-flights)
- `FOLLOW_UPS.md`
