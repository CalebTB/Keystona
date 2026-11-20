# Keystona docs

Last reviewed: 2026-11-19

Specs and reference material for Keystona (formerly HomeTrack). Rules for working in the repo are in `/CLAUDE.md`; open items are in `/FOLLOW_UPS.md`.

**Precedence:** the Aurora kit in `design/` (screens, then `.dc.html` source) wins over every doc here, and the code and `supabase/migrations/` win over any doc that describes them. When a doc is wrong, fix the doc.

## Product (`product/`)

| Doc | Covers |
|---|---|
| [requirements.md](product/requirements.md) | Software requirements: features, non-functional requirements, plans and pricing |
| [dashboard-spec.md](product/dashboard-spec.md) | Home tab layout, hero, banners, quick actions, insights |
| [dashboard-states.md](product/dashboard-states.md) | The 8 Home tab states, visibility matrix, transitions |
| [health-score-algorithm.md](product/health-score-algorithm.md) | The three-pillar Home Health score |
| [notification-priority.md](product/notification-priority.md) | Notification tiers, roundup, quiet hours (Sprint 8, parked) |
| [empty-states-catalog.md](product/empty-states-catalog.md) | Empty-state copy; the kit wins where it draws one |
| [homeowner-guide.md](product/homeowner-guide.md) | End-user guide: documents and maintenance from closing to selling |

## Engineering (`engineering/`)

| Doc | Covers |
|---|---|
| [database-schema.md](engineering/database-schema.md) | Core tables, RLS, storage buckets (migrations are authoritative) |
| [api-contract.md](engineering/api-contract.md) | PostgREST access, RPCs, Edge Functions, rate limits |
| [error-handling.md](engineering/error-handling.md) | Loading, errors, offline, forms, empty states |
| [performance-guide.md](engineering/performance-guide.md) | Time budgets, caching, list and image rules |
| [security-guide.md](engineering/security-guide.md) | Auth, validation, PII, Sentry, the pre-PR checklist (§8) |
| [environment-setup.md](engineering/environment-setup.md) | Toolchain, Make targets, dart-defines, running the app |
| [flutter-patterns.md](engineering/flutter-patterns.md) | Patterns and pitfalls learned in this codebase (beyond CLAUDE.md) |

## Design (`design/`)

| Doc | Covers |
|---|---|
| [README.md](design/README.md) | Where Aurora lives: kit, tokens, shared widgets, rules |
| [form-schemas.md](design/form-schemas.md) | Field rules for every Create and Edit form |

## History (`history/`)

Short summaries of retired material. Full texts are in git history.

| Doc | Covers |
|---|---|
| [navy-gold-design-system.md](history/navy-gold-design-system.md) | The first visual system and the deleted interim Aurora specs |
| [platform-ui-guide.md](history/platform-ui-guide.md) | The iOS-first adaptive component guide, and what still holds |
| [sprint-plan.md](history/sprint-plan.md) | The original Phases 0-9 and how they map to `design/BUILD_ORDER.md` |
| [claude-md-archive.md](history/claude-md-archive.md) | The old long CLAUDE.md and where its live entries went |

## Moved paths

The specs used to live in `keystona-project-files/HomeTrack_<Name>.md` (and `Keystona_Aurora_Form_Schemas.md` / `CLAUDE_ARCHIVE.md` at the root). They moved here on 2026-11-19 with `git mv`, so `git log --follow` shows their full history.
