# Sprint Plan (retired)

Last reviewed: 2026-11-19. Summary of the HomeTrack Sprint Plan & Backlog (v1.1, February 2026: 10 phases, 51 chunks). The full text, with every chunk's deliverables, branches and agent assignments, is in git history: `git log --follow -- docs/history/sprint-plan.md`.

**Status: retired.** `design/BUILD_ORDER.md` replaced it: one sprint per kit canvas page, one line per commit. Where BUILD_ORDER cites "Sprint Plan x.y" (for example "Sprint Plan 5.1-5.8"), it means the chunk numbers of this retired plan. It is a pointer to history, not a live document.

## Phases

| Phase | Scope | Kit sprint in `design/BUILD_ORDER.md` |
|---|---|---|
| 0 Foundation | Repo and environment, local Supabase (migrations 001-011, buckets, seed), Flutter scaffold, theme, core widgets, router with 5-tab shell and auth guard, auth, onboarding | Sprint 0 (chunks 0.1-0.8) |
| 1 Document Vault | List, upload, detail and preview, search, expiring dashboard, custom categories, OCR Edge Function | Sprint 1 (1.1-1.7) |
| 2 Maintenance Calendar | Task list, detail, completion, custom task, template-generated tasks, Home Health score RPC | Sprint 2 (2.1-2.6) |
| 3 Home Profile | Property overview, systems CRUD, appliances CRUD, lifespan tracking | Sprint 3 (3.1-3.4) |
| 4 Emergency Hub | Hub screen, utility shutoffs, emergency contacts, insurance, offline sync | Sprint 4 (4.1-4.5) |
| 5 Projects | List, create and edit, phases, budget, contractors, before/after photos, journal, document linking | Sprint 5 (5.1-5.8) |
| 6 Subscription & Payments | RevenueCat, paywall, trial, webhook, feature gating | Sprint 7 (Settings & Premium) |
| 7 Notifications | FCM and push tokens, preferences, expiry and overdue crons, inbox | Sprint 8 (Notifications) |
| 8 Polish & Integration | Cross-feature links, UI polish, performance, accessibility | No kit sprint ("Not in the storyboard") |
| 9 Launch Prep | Analytics, error tracking, production environment, store submission, final QA | No kit sprint ("Not in the storyboard") |

BUILD_ORDER sprints with no phase here: Sprint 6 Home tab (from `docs/product/dashboard-spec.md` and `dashboard-states.md`), Sprint 9 Home History Report, and Sprint 10 Shopping path (buyer branch, migration 011).

What changed between the two plans:

- The plan ordered work by feature phase for five parallel agents (A-E) on long-lived feature branches. BUILD_ORDER orders it by kit screen, one commit at a time. The sprint workflow in `CLAUDE.md` replaces the old agent assignment guide.
- Product decisions since February override the plan's criteria in several places (free limits, trial, offline). They are recorded in `FOLLOW_UPS.md` and the `design/SPRINT*_PREFLIGHT.md` files and noted below.

Status on 2026-11-19: Sprints 0-7 and 9 are built. Sprint 8 and Sprint 10 are parked by Caleb. Phases 8 and 9 have not started.

## Acceptance criteria that still matter

The criteria below come from the retired plan for work that is parked or not built yet. Where a later decision changed one, the current rule is given.

### Phase 6: Subscription (built in Sprint 7; store setup deferred)

- [ ] A purchase completes in sandbox on both stores; restore purchases works.
- [ ] The `revenuecat-webhook` Edge Function updates the tier in the database. Clients cannot write `subscription_tier` or trial columns (service role only).
- [ ] Settings shows the right subscription status.
- [ ] Free users are blocked from adding a 26th document or a 3rd project and see the upgrade sheet. Current limits are in `FreeLimits`: 25 documents, 2 projects in total, 10 contacts, 3 pins, 4 photos per item.
- [ ] Premium-only search shows its gate to free users.
- Changed: the kit replaces the plan's trial rules (banner on day 25, pushes on days 28 and 30, then a 14-day grace period that archived documents on day 44). The trial still lasts 30 days, a reminder goes out on day 27, and nothing is archived: over the limit, existing items stay but nothing new can be added. There is no Family tier at launch. Household limits wait for the household sprint (H1).
- Blocked on the external setup Caleb deferred: App Store Connect, Play Console, RevenueCat production keys and the Supabase secrets (`FOLLOW_UPS.md`, Sprint 7).

### Phase 7: Notifications (Sprint 8, parked)

- [ ] The app asks for notification permission at a moment with context (decision D9 in `design/SPRINT8_PREFLIGHT.md`; the plan said first launch), and never asks twice.
- [ ] The push token is saved (now `user_devices`), and a test push arrives on a real device.
- [ ] The preferences screen saves every setting.
- [ ] Expiry reminders fire before a document expires. The plan said 90/30/7 days; the kit uses one lead time per type plus a 7-day final reminder.
- [ ] Overdue-task reminders fire, and the overdue status gets written.
- [ ] Trial reminders fire on the right days.
- [ ] Every notification is logged (now the `notifications` table), and the in-app inbox shows read and unread.
- [ ] Quiet hours are respected. Only a `critical` kind gets through, as the kit allows.

### Phase 8: Polish & Integration

- [ ] Linked records open in both directions: a document from a system, a system from a task, contacts shared between Emergency and Projects. No orphaned data and no broken links.
- [ ] Every screen uses Aurora tokens (the plan said `AppColors` / `AppTextStyles` / `AppSizes`) and passes `tool/check_hardcoded.sh`. No unthemed default Flutter widgets are visible.
- [ ] Scrolling runs at 60 fps on every list.
- [ ] Cold start takes under 3 s. A document list with 100+ items scrolls smoothly. Image loading never blocks the UI. There are no unnecessary Supabase calls.
- [ ] VoiceOver and TalkBack can complete every key flow. Touch targets are at least 44 pt (the plan said 48 dp). Text stays readable at 200% system size, and contrast passes WCAG AA.

### Phase 9: Launch Prep

- [ ] PostHog events fire (sign_up, sign_in, document_uploaded, task_completed, project_created, emergency_hub_setup_complete, subscription_started, subscription_cancelled), user properties are set when the user is identified, and events carry no PII. `posthog_flutter` is a dependency, but nothing calls it yet.
- [ ] A test crash reaches Sentry with feature tags and context, and no PII (`lib/core/observability/sentry_init.dart` exists).
- [ ] Production: every migration, bucket and policy, Edge Function, cron job and secret is in place, and the app runs on production config. There is one remote project today (`hmvsiiicjwygayekwaor`), so decide whether to add a separate production project.
- [ ] Store submission: icons, screenshots, listing text, privacy policy URL, review notes with a test account, Play content rating, signed iOS build and AAB uploaded.
- [ ] Final QA on real iOS and Android devices, including a phone that is 3+ years old: all five pillars work, nothing crashes in an hour of use, the Emergency Hub works offline, free limits hold, and the trial works end to end.

### Sprint 10: Shopping path

The plan has no criteria for it. Scope is in `design/BUILD_ORDER.md` (10.1-10.2) and the kit screens `Shop*`.

### Superseded elsewhere

- 4.5 Offline sync: the plan wanted offline edits queued and synced. Sprint 4 chose a read-only offline cache (drift) instead.
- 8.2 "Animations feel native to platform": Aurora is one look on both platforms (see `docs/history/platform-ui-guide.md`).
