# Keystona: Home Health Score Algorithm

How the three-pillar Home Health score and its trend are calculated, and how the Home hero shows them.

Last reviewed: 2026-11-19 (moved from keystona-project-files/HomeTrack_Health_Score_Algorithm.md)

**Implementation.** The server computes the score: `public._home_score_pillars(property_id, as_of)` and `public.get_home_score_breakdown(property_id)` in `supabase/migrations/20261029120200_sprint6_home_score_breakdown.sql`. The client only decides what to show: `HomeScoreService` in `apps/keystona/lib/features/home/services/home_score_service.dart`. Where this document and the code differ, the code is current; the differences are noted inline as **Implementation:**.

---

## 1. Overview

The Home Health Score is a composite 0–100 metric displayed with three concentric rings on the coral Home Health hero card. It answers a single question: "How well am I taking care of my home?" The score is designed to motivate action without creating anxiety — it should feel like a fitness tracker for your house, not a credit score.

### 1.1 Design Principles

- **Honest but encouraging:** The score reflects reality but is framed to motivate improvement, not punish.
- **Actionable:** Every point lost can be traced to a specific action the user can take to recover it.
- **Stable:** The score shouldn't swing wildly day-to-day. Changes should be meaningful and tied to real actions.
- **Fair:** Users are only scored on things relevant to their home. Turned-off reminders are excluded entirely.

### 1.2 Score Display

| State | Display |
|-------|---------|
| First 30 days after property creation | Rings fill from the available data; a dash replaces the number, with `FIRST 30 DAYS` (days 1 to 7) or `DAY n OF 30` |
| After 30 days | The composite number, the trend (`↗ +4`) and the pillar line `MAINT 78 · DOCS 91 · EMERG 80` |
| Day one (nothing added) | No coral hero: a dashed empty card, "Add your systems to get your score" |

The score has **no colour treatment**. The hero stays coral and the number stays white at every score (kit `design/screens/s06-home-tab/`; Aurora: status colour always comes with words). The score bands drive the Home state instead: under 40 with overdue work is "At risk", 70 or less with overdue work is "Needs attention" (see [Dashboard States](dashboard-states.md)).

---

## 2. Composite Score

The composite score is a fixed weighted average of three pillar sub-scores:

```
composite_score = (maintenance_score × 0.50) + (documents_score × 0.30) + (emergency_score × 0.20)
```

| Pillar | Weight | Ring Position | Rationale |
|--------|--------|--------------|-----------|
| Maintenance | 50% | Outer ring | Core daily engagement — most tasks, most variability |
| Documents | 30% | Middle ring | Important but less frequently changing |
| Emergency | 20% | Inner ring | Setup-once — high initial impact, then stable |

Ring colours are the kit's (white and translucent tints on the coral hero); the pillar line names each pillar in words.

**Weights are fixed** for all users across all tiers. They are not configurable.

**Rounding:** The composite is computed from unrounded pillars and then rounded to the nearest integer. The RPC also returns each pillar rounded, for the `MAINT · DOCS · EMERG` line.

---

## 3. Maintenance Pillar (50% weight)

### 3.1 Overview

The Maintenance score measures how consistently the user completes relevant maintenance tasks on time. It uses a **rolling 12-month window** — only tasks that were due within the last 365 days are considered.

### 3.2 Task States

Each task within the 12-month window falls into one of four states:

| State | Definition | Score Impact |
|-------|-----------|-------------|
| **Completed on time** | Marked complete on or before the due date | Full credit (+1 to numerator) |
| **Completed late** | Marked complete after the due date | Partial credit (+0.5 to numerator) |
| **Skipped** | User explicitly skipped with a reason | Neutral (excluded from both numerator AND denominator) |
| **Overdue** | Past due date, not yet completed or skipped | Penalty (0 to numerator, +1 to denominator, plus active penalty) |
| **Turned off** | User turned the reminder off — it doesn't apply to their home | Excluded entirely (not counted in any calculation) |

**Implementation:** "dismissed / not applicable" is the turned-off reminder: `maintenance_tasks.notifications_enabled = false` (there is no `dismissed` status; `task_status` is scheduled, due, overdue, completed, skipped). Deleted tasks are excluded too. A task counts as overdue when it was due in the window, before today, is not skipped, and has no completion.

### 3.3 Formula

```
base_ratio = completed_points / total_relevant_tasks

Where:
  completed_points = (tasks_completed_on_time × 1.0) + (tasks_completed_late × 0.5)
  total_relevant_tasks = tasks_completed_on_time + tasks_completed_late + tasks_overdue

  (Skipped tasks and turned-off reminders are excluded from both numerator and denominator)

overdue_penalty = overdue_count × 5  (each overdue task reduces score by 5 points)

maintenance_score = max(0, (base_ratio × 100) - overdue_penalty)
```

### 3.4 Walkthrough Example

A user has had 20 relevant tasks due in the last 12 months:
- 14 completed on time → 14.0 points
- 3 completed late → 1.5 points
- 2 currently overdue → 0 points
- 1 skipped → excluded

Calculation:
```
total_relevant_tasks = 14 + 3 + 2 = 19  (skipped excluded)
completed_points = 14.0 + 1.5 = 15.5
base_ratio = 15.5 / 19 = 0.8158
overdue_penalty = 2 × 5 = 10

maintenance_score = max(0, (0.8158 × 100) - 10) = max(0, 71.58) = 71.58
```

Maintenance ring displays at ~72%.

### 3.5 Key Behaviors

- **Overdue tasks hurt indefinitely.** Each overdue task applies a flat 5-point penalty until resolved. A user with 10 overdue tasks loses 50 points before the ratio even matters. This is intentional — it creates urgency to resolve overdue items.
- **Linear penalty, not accelerating.** A task 1 day overdue has the same 5-point penalty as a task 90 days overdue. The urgency to resolve comes from the cumulative count, not escalating individual penalties.
- **Skipped is neutral.** Skipping a task with a reason is a legitimate action (e.g., "contractor handled this during annual service"). It doesn't help the score but doesn't hurt it either.
- **Late completion gets half credit.** Completing a task late is better than not completing it at all, but worse than on-time. This incentivizes timely action while not making late completers feel the effort was wasted.
- **12-month rolling window prevents permanent damage.** A bad month 11 months ago is about to fall off the window. The score naturally recovers over time as long as the user stays current.
- **Turned-off reminders vanish from the math.** If a user turns off gutter cleaning because they don't have gutters, it's as if the task never existed. This prevents irrelevant tasks from tanking scores.

### 3.6 Edge Cases

| Scenario | Behavior |
|----------|----------|
| New user, 0 tasks due in 12 months | maintenance_score = 100 (no tasks to fail on = perfect by default) |
| User turned off ALL reminders | maintenance_score = 100 (no relevant tasks = perfect) |
| All tasks overdue, none completed | base_ratio = 0, overdue_penalty = count × 5, score = max(0, 0 - penalty) = 0 |
| User completes 1 of 1 task on time | base_ratio = 1.0, no penalty, score = 100 |

---

## 4. Documents Pillar (30% weight)

### 4.1 Overview

The Documents score measures how complete and current the user's document vault is relative to a baseline set of expected categories. Unlike Maintenance (which is ratio-based), Documents is primarily a **completeness checklist** with an expiration modifier.

### 4.2 Baseline Expected Categories

Every property is expected to have these three document categories uploaded:

| Category | Why It's Expected |
|----------|------------------|
| Homeowner's insurance | Required for mortgage, critical for claims |
| Mortgage/deed | Proof of ownership, refinance reference |
| Property tax records | Annual obligation, tax deduction reference |

Each baseline category contributes equally to the documents score.

**Implementation:** categories are matched by the system document type name: insurance = `Homeowners Policy`; mortgage/deed = `Deed` or `Mortgage Statement`; property tax = `Property Tax Assessment` or `Tax Return (Property)`. Insurance expiry is read from the latest `expiration_date` on a `Homeowners Policy` document.

### 4.3 Formula

```
baseline_completion = uploaded_baseline_categories / 3

Where:
  uploaded_baseline_categories = count of baseline categories with at least 1 document uploaded
  (0, 1, 2, or 3)

expiration_penalty = insurance_expired_penalty

Where:
  insurance_expired_penalty:
    - 0 if homeowner's insurance is not expired
    - 0 if homeowner's insurance expired ≤ 30 days ago (grace period)
    - 15 if homeowner's insurance expired > 30 days ago

bonus_points = min(20, additional_document_count × 4)

Where:
  additional_document_count = total documents minus the number of baseline categories covered
  (e.g., appliance warranties, home warranty, inspection reports, manuals; a second
  document in a baseline category also counts)
  Each additional document adds 4 points, capped at 20 bonus points (5 extra docs max impact)

documents_score = max(0, (baseline_completion × 80) + bonus_points - expiration_penalty)
```

### 4.4 Walkthrough Example

A user has uploaded:
- Homeowner's insurance (current, not expired) ✓
- Mortgage documents ✓
- Property tax records ✓
- 3 appliance warranties (bonus)

Calculation:
```
baseline_completion = 3/3 = 1.0
expiration_penalty = 0  (insurance is current)
bonus_points = min(20, 3 × 4) = 12

documents_score = max(0, (1.0 × 80) + 12 - 0) = 92
```

### 4.5 Another Example (Missing docs + expired insurance)

A user has uploaded:
- Homeowner's insurance (expired 45 days ago) ✓ but expired
- No mortgage/deed
- No property tax records
- 1 appliance warranty (bonus)

Calculation:
```
baseline_completion = 1/3 = 0.333
expiration_penalty = 15  (insurance expired > 30 days)
bonus_points = min(20, 1 × 4) = 4

documents_score = max(0, (0.333 × 80) + 4 - 15) = max(0, 26.67 + 4 - 15) = 15.67
```

### 4.6 Key Behaviors

- **Only homeowner's insurance penalizes on expiry.** Other document types (mortgage, tax records, warranties) do not have expiration-based penalties. Their expirations may trigger Insight cards on the dashboard but don't affect the score.
- **30-day grace period.** Insurance expiring doesn't immediately penalize. Users get 30 days to renew and upload the new policy.
- **Bonus points reward over-achievers.** Users who upload beyond the baseline (warranties, manuals, inspection reports) get up to 20 bonus points. This incentivizes deeper engagement with the document vault.
- **80-point ceiling from baseline alone.** A user who uploads all 3 baseline categories but nothing extra scores 80. The bonus system encourages going further to reach 100.
- **15-point penalty is significant but not catastrophic.** Expired insurance drops the score noticeably but doesn't destroy the entire pillar score. (Home also shows an insurance banner from `insurance_info` as the end date nears; the banner does not affect the score.)

### 4.7 Edge Cases

| Scenario | Behavior |
|----------|----------|
| New user, 0 documents | documents_score = 0 |
| All 3 baseline + 5 bonus docs, nothing expired | (1.0 × 80) + 20 - 0 = 100 |
| Only insurance uploaded, not expired | (0.333 × 80) + 0 - 0 = 26.67 |
| All baseline uploaded, insurance expired 60 days | (1.0 × 80) + 0 - 15 = 65 |

---

## 5. Emergency Pillar (20% weight)

### 5.1 Overview

The Emergency score measures how prepared the user is for a home emergency. It's primarily a **setup completeness score** — once configured, it tends to stay stable. The score uses weighted components, with utility shutoffs worth more than contacts or insurance (because shutoff knowledge can prevent catastrophic damage).

### 5.2 Component Weights

| Component | Weight | What It Measures |
|-----------|--------|-----------------|
| Utility Shutoffs | 60% | Are all 3 shutoffs documented? (water, gas, electrical) |
| Emergency Contacts | 25% | Has the user added emergency contacts? |
| Insurance Info | 15% | Has the user entered insurance quick-reference data? |

### 5.3 Formula

```
shutoff_score = (completed_shutoffs / 3) × 100

Where:
  completed_shutoffs = number of shutoff types (water, gas, electrical) fully documented
  Each shutoff (water, gas, electrical) is weighted equally (each worth 1/3)
  A shutoff is "fully documented" when it has: location description AND at least 1 photo

contact_score:
  - 0 contacts added → 0
  - 1 contact added → 50
  - 2 contacts added → 75
  - 3+ contacts added → 100

insurance_score:
  - No insurance info entered → 0
  - At least 1 policy (`insurance_info`, not deleted) with policy number + carrier + claims phone → 100

emergency_score = (shutoff_score × 0.60) + (contact_score × 0.25) + (insurance_score × 0.15)
```

### 5.4 Walkthrough Example

A user has:
- Water shutoff documented with photo ✓
- Gas shutoff documented with photo ✓
- Electrical panel NOT documented ✗
- 2 emergency contacts added
- Insurance info entered with policy number + carrier + claims phone ✓

Calculation:
```
shutoff_score = (2/3) × 100 = 66.67
contact_score = 75  (2 contacts)
insurance_score = 100  (complete)

emergency_score = (66.67 × 0.60) + (75 × 0.25) + (100 × 0.15)
                = 40.0 + 18.75 + 15.0
                = 73.75
```

### 5.5 Key Behaviors

- **Shutoffs are binary per type.** Each shutoff is either fully documented or not — there's no partial credit for "started but didn't add a photo."
- **"Fully documented" requires location + photo.** Just entering a text description isn't enough. The photo is critical because in an emergency, someone unfamiliar with the house needs visual guidance.
- **Contact scoring incentivizes multiple contacts.** One contact gets you halfway. Three gets you full credit. This encourages adding backup contacts (plumber + electrician + HVAC at minimum).
- **Insurance scoring is binary.** Either you have at least one policy with the essential fields or you don't. We don't penalize for not having flood/earthquake insurance (not applicable everywhere).
- **Score is stable once set up.** Unlike Maintenance (which fluctuates monthly), Emergency tends to be "set it and forget it." Users configure it once during onboarding, and the score stays high.

### 5.6 Edge Cases

| Scenario | Behavior |
|----------|----------|
| Nothing set up | emergency_score = 0 |
| All shutoffs + 3 contacts + insurance | (100 × 0.60) + (100 × 0.25) + (100 × 0.15) = 100 |
| Only shutoffs complete, nothing else | (100 × 0.60) + (0 × 0.25) + (0 × 0.15) = 60 |
| Only contacts and insurance, no shutoffs | (0 × 0.60) + (100 × 0.25) + (100 × 0.15) = 40 |

---

## 6. Trend

### 6.1 Calculation

**Implementation:** the trend is the change in the composite over the last 30 days:

```
delta = round(composite as of today) - round(composite as of 30 days ago)
```

The past composite runs the same pillar formulas "as of" that date: rows created after it are ignored. Task status and deletions use their current values (an accepted approximation; there is no history table).

The earlier design compared two 30-day periods (days 1 to 30 against days 31 to 60) with a ±5 dead band. That is not what shipped.

### 6.2 Display

| Delta | Display |
|-------|---------|
| > 0 | `↗ +4` |
| < 0 | `↘ −9` |
| 0 | `→ 0` |

Every non-zero change shows; there is no ±5 threshold and no arrow colour (the arrow and the signed number carry the meaning, white on coral). Screen readers hear "Home health 82, up 4 since last month".

### 6.3 Edge Cases

| Scenario | Behavior |
|----------|----------|
| Score still withheld (first 30 days) | No trend; the RPC returns `trend_delta = null` |
| Little or no data 30 days ago | Computed anyway: an empty maintenance window counts as 100, so early deltas can be large |

### 6.4 Trend and Pillar Interaction

The trend is calculated on the **composite score only**, not per pillar.

---

## 7. Score Threshold (First 30 Days)

### 7.1 Behavior

For the first 30 days after a property is created, the dashboard hero shows:
- **Rings and pillar numbers:** Fill from the available data (even if sparse). If the user uploaded 2 of 3 baseline documents, the Documents ring shows ~53%. If they set up 2 shutoffs, the Emergency ring shows proportionally. Kit check: one baseline document gives `DOCS 27`; one complete shutoff gives `EMERG 20`.
- **Score:** A dash instead of a number, captioned `FIRST 30 DAYS` (days 1 to 7) then `DAY n OF 30`.
- **No trend** during this period.

**Implementation:** day 1 is the property's creation day (UTC). The RPC sets `withheld = true` while the property is under 30 days old (days 1 to 29), so the number first shows on day 30.

### 7.2 Transition

When the withholding ends, the dash is replaced by the composite on the next load. A count-up animation (0 → score over about 1 second, "Here's how your home is doing after your first month") is still product intent but is not built.

### 7.3 Rationale

Showing a numeric score too early creates two problems:
1. **Artificially low scores discourage new users.** A user who uploaded one document and completed zero tasks (because none were due yet) would see a score of 10, which feels like failure.
2. **Scores with tiny denominators are misleading.** 1 completed task out of 1 due = 100, which is technically correct but doesn't mean the user has a healthy home management habit.

The 30-day window gives enough time for tasks to come due, documents to be uploaded, and emergency info to be configured — producing a score that's meaningful.

---

## 8. Composite Score Examples

### 8.1 Healthy Home (Score: 88)

```
Maintenance: 14/16 on time, 1 late, 1 overdue
  base_ratio = (14 + 0.5) / 16 = 0.906
  penalty = 1 × 5 = 5
  maintenance_score = (0.906 × 100) - 5 = 85.6

Documents: All 3 baseline + 2 bonus, nothing expired
  documents_score = (1.0 × 80) + 8 - 0 = 88

Emergency: All shutoffs + 2 contacts + insurance
  emergency_score = (100 × 0.60) + (75 × 0.25) + (100 × 0.15) = 93.75

Composite = (85.6 × 0.50) + (88 × 0.30) + (93.75 × 0.20)
          = 42.8 + 26.4 + 18.75 = 87.95 → displays as 88
```

### 8.2 Needs Work (Score: 51)

```
Maintenance: 8/15 on time, 2 late, 5 overdue
  base_ratio = (8 + 1.0) / 15 = 0.60
  penalty = 5 × 5 = 25
  maintenance_score = max(0, (0.60 × 100) - 25) = 35

Documents: 2/3 baseline, 0 bonus, nothing expired
  documents_score = (0.667 × 80) + 0 - 0 = 53.33

Emergency: All shutoffs + 3 contacts, no insurance
  emergency_score = (100 × 0.60) + (100 × 0.25) + (0 × 0.15) = 85

Composite = (35 × 0.50) + (53.33 × 0.30) + (85 × 0.20)
          = 17.5 + 16.0 + 17.0 = 50.5 → displays as 51
```

### 8.3 At Risk (Score: 8)

```
Maintenance: 2/10 on time, 0 late, 8 overdue
  base_ratio = 2 / 10 = 0.20
  penalty = 8 × 5 = 40
  maintenance_score = max(0, (0.20 × 100) - 40) = max(0, -20) = 0

Documents: 1/3 baseline, insurance expired 60 days
  documents_score = max(0, (0.333 × 80) + 0 - 15) = 11.67

Emergency: 1 shutoff only, no contacts, no insurance
  emergency_score = (33.33 × 0.60) + (0 × 0.25) + (0 × 0.15) = 20

Composite = (0 × 0.50) + (11.67 × 0.30) + (20 × 0.20)
          = 0 + 3.5 + 4.0 = 7.5 → displays as 8
```

### 8.4 Perfect Score (Score: 100)

```
Maintenance: 20/20 on time, 0 late, 0 overdue
  maintenance_score = (1.0 × 100) - 0 = 100

Documents: All 3 baseline + 5 bonus, nothing expired
  documents_score = (1.0 × 80) + 20 - 0 = 100

Emergency: All shutoffs + 3 contacts + insurance
  emergency_score = (100 × 0.60) + (100 × 0.25) + (100 × 0.15) = 100

Composite = (100 × 0.50) + (100 × 0.30) + (100 × 0.20) = 100
```

---

## 9. API

### 9.1 `get_home_score_breakdown`

```typescript
rpc('get_home_score_breakdown', { p_property_id }) → {
  maint: number,              // 0-100, rounded
  docs: number,               // 0-100, rounded
  emerg: number,              // 0-100, rounded
  composite: number,          // 0-100, from unrounded pillars
  trend_delta: number | null, // null while withheld
  property_age_days: number,  // day 1 = creation day
  withheld: boolean           // true under 30 days
}
```

- `SECURITY DEFINER`; checks that the property belongs to `auth.uid()`. `EXECUTE` is revoked from `PUBLIC, anon` and granted to `authenticated`. The pillar helper `_home_score_pillars` is not callable by clients.
- 12-month maintenance window: `due_date >= as_of - 12 months`.
- The client mirrors only the weights (`HomeScoreService.composite`, for tests and previews) and the display rules.

### 9.2 Older RPC

`get_home_health_score(p_property_id)` still exists and returns the maintenance pillar only (`score, trend, total_tasks, completed, overdue, upcoming`), with turned-off reminders excluded. Home does not use it. See [API Contract](../engineering/api-contract.md).

The per-pillar detail fields proposed earlier (`completed_on_time`, `baseline_uploaded`, `shutoffs_complete`, a `momentum` block, a trend label) were not built.

---

## 10. Cross-References

| Topic | Where |
|-------|-------|
| How the hero shows the score | [Dashboard Spec](dashboard-spec.md), section 4.2 |
| Which Home state a score produces | [Dashboard States](dashboard-states.md) |
| Turning reminders off | [Dashboard Spec](dashboard-spec.md), section 8; `design/Keystona_Implementation_Notes.md` |
| Task completion, documents, emergency APIs | [API Contract](../engineering/api-contract.md) |
| Tables and columns | [Database Schema](../engineering/database-schema.md) |
| SQL tests | `supabase/tests/` |
