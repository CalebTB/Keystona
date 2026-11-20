# Keystona Environment Setup Guide

From a fresh clone to a running app, plus the day-to-day commands, secrets and release pitfalls.

Last reviewed: 2026-11-19 (moved from keystona-project-files/HomeTrack_Environment_Setup.md)

> The `Makefile` at the repo root, `apps/keystona/pubspec.yaml`, `apps/keystona/dart-defines.example.json` and `apps/keystona/lib/core/config.dart` are the source of truth. If this guide disagrees with them, they win.

---

## Table of Contents

1. [Prerequisites](#1-prerequisites)
2. [Repository Layout](#2-repository-layout)
3. [Supabase](#3-supabase)
4. [Flutter App](#4-flutter-app)
5. [Third-Party Accounts](#5-third-party-accounts)
6. [Configuration and Secrets Reference](#6-configuration-and-secrets-reference)
7. [Verify Everything Works](#7-verify-everything-works)
8. [Development Workflow](#8-development-workflow)
9. [Git Conventions](#9-git-conventions)
10. [Parallel Agent Work](#10-parallel-agent-work)
11. [Environments and Release Builds](#11-environments-and-release-builds)
12. [Common Issues and Fixes](#12-common-issues-and-fixes)
13. [Web (Post-MVP)](#13-web-post-mvp)

---

## 1. Prerequisites

### Required Software

| Software | Version | Install | Verify |
|----------|---------|---------|--------|
| **Git** | 2.40+ | [git-scm.com](https://git-scm.com) | `git --version` |
| **Flutter SDK** | A release whose Dart satisfies `sdk: ^3.10.4` (`pubspec.yaml`) | [flutter.dev](https://docs.flutter.dev/get-started/install) | `flutter --version` |
| **Xcode** (macOS) | Current stable | Mac App Store | `xcode-select --version` |
| **CocoaPods** (macOS) | Current | `brew install cocoapods` or `sudo gem install cocoapods` | `pod --version` |
| **Android Studio** | Current stable | [developer.android.com](https://developer.android.com/studio) | Open and verify SDK |
| **Supabase CLI** | Current | `brew install supabase/tap/supabase` | `supabase --version` |
| **Docker Desktop** | Current | [docker.com](https://www.docker.com/products/docker-desktop) | Only needed for `supabase start` / `make functions-serve` |
| **Python 3** | 3.9+ | Preinstalled on macOS | Used by `make check-release-env` |

Node.js is not needed for the mobile app (it was only for the post-MVP web app).

### Editor

VS Code with `Dart-Code.dart-code` and `Dart-Code.flutter`, or Android Studio with the Flutter plugin. A Deno extension helps when editing `supabase/functions/`.

### Flutter Doctor

```bash
flutter doctor -v
```

Resolve everything for the Flutter SDK, Android toolchain and Xcode before continuing.

### Platform-Specific Setup

**macOS (iOS + Android):**
```bash
sudo xcodebuild -license accept
xcodebuild -downloadPlatform iOS
open -a Simulator
```

**Android:**
```bash
flutter doctor --android-licenses
# Android Studio → Device Manager → create an emulator (a recent Pixel image)
```

---

## 2. Repository Layout

```bash
git clone https://github.com/<owner>/Keystona.git
cd Keystona
```

```
Keystona/
├── apps/
│   └── keystona/                 # The Flutter app (package name: keystona)
│       ├── lib/
│       │   ├── core/             # config, router, theme (aurora_*.dart), widgets, observability
│       │   ├── features/<feature>/{models,providers,repositories,screens,widgets,services}/
│       │   ├── services/         # app-wide services (auth, label scanner, ...)
│       │   └── main.dart
│       ├── test/                 # widget + unit tests; test/support/responsive_harness.dart
│       ├── tool/                 # check_hardcoded.sh, check_state_leaks.sh, keepalive_allowlist.txt
│       ├── ios/  android/
│       ├── dart-defines.example.json   # committed template
│       ├── dart-defines.json           # gitignored, your real values
│       └── .env.example                # committed list of the same keys (reference only)
├── supabase/
│   ├── config.toml               # local CLI config (project_id "keystona")
│   ├── migrations/               # timestamped SQL, the schema's source of truth
│   ├── tests/                    # SQL tests (BEGIN ... ROLLBACK)
│   └── functions/                # Edge Functions (Deno), _shared/ helpers
├── design/                       # Aurora kit: screens/, source/*.dc.html, BUILD_ORDER.md
├── docs/                         # product/, engineering/, design/, history/
├── .claude/                      # agents and skills
├── CLAUDE.md                     # working rules
├── FOLLOW_UPS.md                 # open items
└── Makefile
```

There is no shared Dart or TypeScript package; generated Supabase types are not committed.

### Makefile Targets

Run from the repo root.

| Target | What it does |
|---|---|
| `make setup` | `flutter pub get`, `supabase start`, `supabase db reset` (see §3.2 before relying on the last two) |
| `make app-run` | `flutter run` with `dart-defines.json` and `APP_ENV=development` |
| `make app-run-staging` | Same with `APP_ENV=staging` and `SENTRY_RELEASE`, so Sentry is active in a dev build |
| `make app-test` | `flutter test` |
| `make app-analyze` | `flutter analyze` |
| `make app-clean` | `flutter clean && flutter pub get` |
| `make codegen` / `make codegen-watch` | `build_runner build` / `watch` with `--delete-conflicting-outputs` |
| `make app-build-apk` | Release APK with `APP_ENV=production` and `SENTRY_RELEASE`, then `symbols-upload` |
| `make app-build-ios` | Release iOS build, same checks, wipes stale iOS debug artifacts first |
| `make app-build-ipa` | **The iOS shipping path.** Archive + IPA with the defines baked in, symbol upload, then asserts an `.ipa` was produced |
| `make symbols-upload` | `dart run sentry_dart_plugin` (needs `SENTRY_AUTH_TOKEN`) |
| `make check-release-env` | Fails if `dart-defines.json` is missing, lacks `SUPABASE_URL`/`SUPABASE_ANON_KEY`/`SENTRY_DSN`, or has a placeholder DSN |
| `make db-start` / `db-stop` / `db-reset` / `db-push` | Supabase CLI wrappers |
| `make functions-serve` / `functions-deploy` | `supabase functions serve --no-verify-jwt` / `supabase functions deploy` |

---

## 3. Supabase

### 3.1 One Remote Project

There is a single remote Supabase project (ref `hmvsiiicjwygayekwaor`); there is no separate staging project. Link the CLI to it:

```bash
supabase login
supabase link --project-ref hmvsiiicjwygayekwaor
```

### 3.2 Local Supabase Is Not a Full Copy

The first eleven migrations (`20260117*`) and `20260227173223_fix_function_search_paths.sql` are empty files: the core tables (`profiles`, `properties`, `documents`, `document_categories`, `document_types`, ...) were created on the remote project and their SQL was never committed. So `supabase start` + `supabase db reset` (and therefore `make setup`) cannot rebuild a working schema locally; later migrations reference tables that do not exist. Develop against the remote project, and treat [database-schema.md](database-schema.md) plus `information_schema` on the remote as the description of those core tables.

`supabase start` is still useful for serving Edge Functions locally (`make functions-serve`); it needs Docker running.

### 3.3 Migrations

- Write them with the `migration-writer` skill: additive, sequential, timestamped (`YYYYMMDDHHMMSS_description.sql`), with a rollback block and an SQL test in `supabase/tests/`.
- New migrations and router changes need Caleb's OK first (`CLAUDE.md`).
- Apply with `supabase db push` (`make db-push`) or the Supabase MCP `apply_migration`, then run the Supabase advisors.
- New public functions: `REVOKE ... FROM PUBLIC, anon`, then grant to `authenticated` / `service_role`.
- SQL tests are safe to run against the remote database: each wraps its work in `BEGIN ... ROLLBACK`. Through the MCP `execute_sql` only the last statement's result comes back, so end a script with `rollback;` then `select 'PASS'`, or raise an exception to carry a message.
- Destructive SQL (DELETE/DROP) through the MCP may need to run from the terminal CLI, where the confirmation prompt works.

### 3.4 Storage Buckets

Buckets exist on the remote project; see [database-schema.md §12](database-schema.md#12-storage-buckets) for the live list (`documents`, `item-photos`, `emergency-photos`, `project-photos`, `property-photos`, `exports`, `reports`, `system-photos`). Create a bucket (in a migration) before writing upload code for it. Paths start with `{user_id}/`.

### 3.5 Auth Providers

Supabase Dashboard → Authentication → Providers: Email (with confirmation), Apple and Google. The OAuth redirect URL the app uses is `io.supabase.keystona://login-callback/` (`AuthService.oauthRedirectUrl`); it must be in the project's allowed redirect URLs. Sessions are 7 days (see [security-guide.md](security-guide.md) §2.3).

### 3.6 Edge Function Secrets

Set on the remote project with `supabase secrets set NAME=value` (or the dashboard). `SUPABASE_URL`, `SUPABASE_ANON_KEY` and `SUPABASE_SERVICE_ROLE_KEY` are injected automatically.

| Secret | Used by | Notes |
|---|---|---|
| `ANTHROPIC_API_KEY` | `scan-label`, `generate-item-tasks` | Claude API |
| `SCAN_LABEL_MODEL` | `scan-label` | Optional model override (default `claude-haiku-5-5`) |
| `REVENUECAT_WEBHOOK_AUTH` | `revenuecat-webhook` | Shared value RevenueCat sends in `Authorization`; unset = every call rejected |
| `REVENUECAT_SECRET_KEY` | `sync-subscription`, `purge-deleted-accounts` | RevenueCat REST API; unset = sync returns 503 and purge skips RevenueCat |
| `RESEND_API_KEY`, `EXPORT_FROM_EMAIL` | `export-user-data` | Optional; without them exports are marked ready but not emailed |
| `PURGE_CRON_SECRET` | `_shared/cron_auth.ts` | Optional extra value accepted for `x-cron-secret`; the normal secret is the Vault entry `internal_cron_secret` |
| `SENTRY_DSN`, `SENTRY_ENVIRONMENT` | `_shared/sentry.ts` | Server-side error reporting |

Vault (not Edge Function secrets) holds `internal_cron_secret`, read by the `pg_cron` jobs and `internal_cron_secret_ok()`.

---

## 4. Flutter App

### 4.1 Install

```bash
cd apps/keystona
flutter pub get
cp dart-defines.example.json dart-defines.json   # then fill in real values
```

`pubspec.yaml` is the dependency list; do not copy one from a doc. Notable: `supabase_flutter`, `flutter_riverpod` 3 with `riverpod_annotation`/`riverpod_generator` (codegen only), `go_router`, `freezed` 3, `drift` (Emergency offline cache), `cached_network_image`, `shimmer`, `sentry_flutter` + `sentry_dart_plugin`, `purchases_flutter`, `posthog_flutter` (not wired yet). The UI uses the platform system font; the only bundled fonts are the PDF fonts in `assets/fonts/pdf/`.

### 4.2 Code Generation

After touching any `@riverpod` or `@freezed` file, and after merges:

```bash
dart run build_runner build --delete-conflicting-outputs   # or: make codegen
```

### 4.3 Run

```bash
make app-run          # from the repo root
# equivalent:
cd apps/keystona && flutter run --dart-define-from-file=dart-defines.json --dart-define=APP_ENV=development
```

`AppConfig` (`lib/core/config.dart`) reads every value with `String.fromEnvironment`. `SUPABASE_URL` and `SUPABASE_ANON_KEY` default to the remote project, so the app starts even with an incomplete file. RevenueCat is skipped while the platform has no key (the app runs as Free). Seed a property (onboarding) before testing document or task flows.

### 4.4 Checks Before a Commit

```bash
cd apps/keystona
flutter analyze
flutter test                                   # curated responsive matrix (fast)
flutter test --dart-define=FULL_MATRIX=true    # full 5 viewports x 3 text scales; before a release
tool/check_hardcoded.sh lib/features/<feature> # no hard-coded colors, sizes, durations
tool/check_state_leaks.sh                      # state that could outlive a screen
```

---

## 5. Third-Party Accounts

Only Supabase is needed to run the app. Store setup (RevenueCat products, App Store Connect, Play Console, Firebase) is deferred; see `FOLLOW_UPS.md`.

| Service | Needed for | Status |
|---|---|---|
| **Supabase** | Everything | Set up (single project) |
| **Anthropic** | Label scanning, task suggestions (Edge Functions) | Key as Edge Function secret |
| **Sentry** | Crash reporting | Org `caleb-byers`, project `keystona` (`pubspec.yaml`); DSN in `dart-defines.json` |
| **RevenueCat** | Subscriptions | Deferred: products and store setup pending |
| **Firebase / FCM** | Push notifications | Deferred: no `GoogleService-Info.plist` / `google-services.json` in the repo yet |
| **PostHog** | Analytics | Keys read by `AppConfig`, SDK not initialized yet |
| **Resend** | Export emails | Optional |
| **Apple Developer** | iOS distribution, Sign in with Apple | Needed for `make app-build-ipa` (distribution certificate) |
| **Google Play Console** | Android distribution | Deferred |

The bundle id / application id is `com.keystona.keystona` on both platforms (Xcode `PRODUCT_BUNDLE_IDENTIFIER`, Gradle `applicationId`); the `Makefile`'s `BUNDLE_ID` must match it. Use it when registering Firebase apps and store listings.

**Sentry:** create the DSN under Sentry → Settings → Client Keys. For symbol upload create an auth token with `project:releases` scope and export it as `SENTRY_AUTH_TOKEN` (shell or CI secret). It is build-time only and must never be in `dart-defines.json` or the app.

**RevenueCat:** when store setup resumes, point the webhook at `https://<project-ref>.supabase.co/functions/v1/revenuecat-webhook` with an `Authorization` value equal to `REVENUECAT_WEBHOOK_AUTH`, and put the public SDK keys in `REVENUECAT_APPLE_KEY` / `REVENUECAT_GOOGLE_KEY`.

---

## 6. Configuration and Secrets Reference

### 6.1 App Defines (`apps/keystona/dart-defines.json`, gitignored)

Template: `dart-defines.example.json`. Read by `AppConfig` in `lib/core/config.dart`.

| Key | Required | Purpose |
|---|---|---|
| `SUPABASE_URL` | Release builds | Project URL (defaults to the remote project) |
| `SUPABASE_ANON_KEY` | Release builds | Public anon key (has a default) |
| `SENTRY_DSN` | Release builds | Crash reporting; empty = Sentry off |
| `POSTHOG_API_KEY`, `POSTHOG_HOST` | No | Analytics, once wired |
| `REVENUECAT_APPLE_KEY`, `REVENUECAT_GOOGLE_KEY` | No | Public RevenueCat SDK keys; empty = RevenueCat skipped on that platform |
| `REPORT_BASE_URL` | No | Base of public report links; defaults to `<SUPABASE_URL>/functions/v1/r` |

Passed on the command line by the `Makefile`, not stored in the file:

| Define | Values | Purpose |
|---|---|---|
| `APP_ENV` | `development` \| `staging` \| `production` | Defaults to `production` when omitted, so a forgotten define ships with Sentry on |
| `SENTRY_RELEASE` | `com.keystona.keystona@<pubspec version>` | Must match the release `sentry_dart_plugin` uploads symbols against |
| `FULL_MATRIX` | `true` | Tests only: full responsive matrix |

`apps/keystona/.env.example` lists the same keys plus `SENTRY_AUTH_TOKEN` as a reference. The app does not read a `.env` file (no dotenv package); builds read `dart-defines.json`.

### 6.2 Files That Hold Secrets

| File | Committed | Holds |
|---|---|---|
| `apps/keystona/dart-defines.json` | No (gitignored) | App defines above |
| `apps/keystona/.env`, root `.env*` | No (gitignored) | Local copies of values, if you keep them |
| `DEV_CREDENTIALS.txt` | No (gitignored) | Local test accounts. Never print or commit it |
| Edge Function secrets | Supabase project only | §3.6 |
| `SENTRY_AUTH_TOKEN` | Environment / CI only | Symbol upload |

Only public client keys (Supabase anon key, RevenueCat public SDK key) may appear as `AppConfig` defaults.

---

## 7. Verify Everything Works

1. `make app-run` launches on a simulator/emulator and shows the sign-in screen.
2. Sign up with an email, confirm it, sign in. A `profiles` row appears (created by the `handle_new_user()` trigger).
3. Complete onboarding so a property exists; the Home tab loads without staying on its skeleton (a skeleton that never resolves usually means a 400 from a bad column name).
4. `flutter analyze` and `flutter test` pass.
5. Upload a document and confirm the file lands under `{your user id}/` in the `documents` bucket.
6. RLS: `supabase/tests/rls_boundaries_test.sql` passes against the remote database.

---

## 8. Development Workflow

### Daily

```bash
git switch main && git pull
git switch -c feature/<issue>-<short-name>
make app-run                      # hot reload on save
# ... change code ...
make codegen                      # if @riverpod / @freezed files changed
cd apps/keystona && flutter analyze && flutter test
```

UI work follows the Aurora kit (`design/`) and is done by the `storyboard-to-flutter` agent; sprints and commits follow `design/BUILD_ORDER.md`. Record leftovers in `FOLLOW_UPS.md`.

### Database Changes

1. Check the live schema first (`information_schema.columns`, `enum_range`) for every column you will touch.
2. Write the migration (`migration-writer` skill) and its SQL test.
3. Get approval, apply (`make db-push` or MCP `apply_migration`), run the SQL test, run the advisors.
4. Commit the migration and test together.

Do not use `supabase db diff` against a local database; the local schema is incomplete (§3.2).

### Edge Functions

```bash
supabase functions new <name>
make functions-serve                       # local, --no-verify-jwt; needs supabase start
curl -X POST http://127.0.0.1:54321/functions/v1/<name> \
  -H "Authorization: Bearer <user access token>" \
  -H "Content-Type: application/json" -d '{}'
supabase functions deploy <name>           # or: make functions-deploy (all)
```

Verify the token first (`auth.getUser`), take the uid from it, never log PII, and wrap secondary calls in `try/catch`. Functions with no user JWT set `verify_jwt = false` and authenticate another way (shared header or `x-cron-secret`). See [api-contract.md §14](api-contract.md#14-edge-functions).

---

## 9. Git Conventions

- `main` is the integration branch; work happens on short-lived branches cut from it. There is no `develop` branch or git-flow.
- Branch names: `feature/<issue>-<name>` (e.g. `feature/64-ui-polish-pass`), `fix/...`, `chore/...`, `docs/...`.
- Commit messages: conventional commits with an optional scope, e.g. `feat(report): ...`, `fix(db): ...`, `docs: ...`, `chore: ...`. Use `feat(db)` / `fix(db)` for migrations.
- Commit only when asked, in logical commits. Never commit `dart-defines.json`, `.env` files or `DEV_CREDENTIALS.txt`.
- Parallel branches land on `main` one at a time in dependency order (the `merge-train` skill); re-run `build_runner` after merges.

---

## 10. Parallel Agent Work

The sprint workflow in `CLAUDE.md` is the current process. In short:

1. **Pre-flight:** read the sprint in `design/BUILD_ORDER.md`, list the legacy files it replaces, check the live schema for every column the screens need, and ask for decisions that block a screen.
2. **Split by disjoint file sets:** one agent per track, each owning its files exclusively; shared contracts fixed by path and signature in the briefs; each track adds tokens only in its own new `aurora_*.dart` file.
3. **Verify the combined tree:** analyze, full test, hard-coded guard, state-leak guard, duplicate router paths (`grep -o "path: AppRoutes\.[A-Za-z]*" ... | sort | uniq -d`), file sizes.
4. Record leftovers in `FOLLOW_UPS.md`.

Shared code (`lib/core/widgets`, the router, migrations) changes only with Caleb's OK. Agent definitions are in `.claude/agents/`, skills in `.claude/skills/`.

---

## 11. Environments and Release Builds

| Setting | Development (`make app-run`) | Staging (`make app-run-staging`) | Production (`make app-build-*`) |
|---|---|---|---|
| Build mode | Debug | Debug | Release |
| `APP_ENV` | `development` | `staging` | `production` (forced) |
| Supabase | Remote project | Remote project | Remote project |
| Sentry | Off | On (for testing instrumentation) | On, with `SENTRY_RELEASE` and symbol upload |
| RevenueCat | Only if a key is set; debug log level | Same | Error log level |

Release rules (all enforced by the `Makefile`):
- Ship iOS with `make app-build-ipa`, not an Xcode archive: archiving in Xcode passes no `--dart-define`, so `SENTRY_DSN` is empty and the build ships without crash reporting.
- `flutter build ipa` exits 0 even when the export fails (missing distribution certificate, unaccepted Program License Agreement); `check-ipa-produced` asserts the `.ipa` exists.
- Release targets wipe `build/ios/iphoneos` first, because `sentry_dart_plugin` would otherwise upload a stale debug build's symbols.
- Upload symbols from the same build that ships.

---

## 12. Common Issues and Fixes

**`make setup` / `supabase db reset` fails on a missing table.** Expected: the early migrations are empty (§3.2). Work against the remote project.

**Screen stuck on its skeleton.** Usually a PostgREST 400 from a column that does not exist. Check the query's columns against `information_schema.columns`.

**Soft delete fails with 42501.** Use the `soft_delete_*` RPC instead of `UPDATE ... SET deleted_at` (see [database-schema.md](database-schema.md)).

**`check-release-env` fails.** `dart-defines.json` is missing or has a placeholder `SENTRY_DSN`. Copy the example and fill in the real DSN.

**`symbols-upload` fails with a missing token.** Export `SENTRY_AUTH_TOKEN` (project:releases scope).

**Upgrade sheet never appears in development.** It stops showing after repeated dismissals; check the throttle threshold in `features/subscription/services/upgrade_throttle.dart`.

**Supabase CLI: cannot connect to the Docker daemon.** Start Docker Desktop, then `supabase start`. **Port 54321 in use:** `lsof -i :54321`, or change the port in `supabase/config.toml`.

**CocoaPods missing or out of date.** `brew install cocoapods` (or `sudo gem install cocoapods`), then `cd apps/keystona/ios && pod install`.

**Xcode signing errors.** Open `apps/keystona/ios/Runner.xcworkspace` → Runner → Signing & Capabilities → choose your team. Do not commit a changed bundle id.

**iOS 26 simulator crash in `path_provider_foundation`.** `pubspec.yaml` pins `path_provider_foundation: 2.4.3` as a workaround; keep the override until upstream fixes it.

**Android Gradle build fails.**
```bash
cd apps/keystona/android && ./gradlew clean
cd .. && flutter clean && flutter pub get && flutter run
```

**Local Edge Function unreachable from a device.** On a physical device use your machine's LAN IP instead of `127.0.0.1`; on the Android emulator use `10.0.2.2`.

**App slow in debug mode.** Normal. Measure with `flutter run --profile`.

---

## 13. Web (Post-MVP)

Not built and not planned for MVP. If it starts, it would live in `apps/web/` with `@supabase/ssr`, reading the same Supabase project.

---

## Quick Start

```bash
git clone https://github.com/<owner>/Keystona.git && cd Keystona
cd apps/keystona && flutter pub get
cp dart-defines.example.json dart-defines.json     # fill in values
cd ../.. && make codegen && make app-run
```
