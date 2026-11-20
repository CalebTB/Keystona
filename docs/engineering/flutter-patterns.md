# Flutter patterns

Last reviewed: 2026-11-19. Still-true patterns, decisions and lessons carried over from the old CLAUDE.md (`docs/history/claude-md-archive.md`). Read `CLAUDE.md` first: this file holds only what it does not already say. One line each. Add new entries here, and keep `CLAUDE.md` short.

## Riverpod

- **Detail screens use a keyed family notifier.** `build(String id)` generates `fooDetailProvider(id)`, which is auto-disposed when the screen pops.
- **Refreshing after a write.** `ref.invalidateSelf(); await future` waits until the provider has refetched. If the refetch fails, the error comes back as a failed write, so check the read query on its own before debugging the insert.
- **Write methods return the new row's id** (`Future<String>`). The caller can then Undo, or chain a second write (pair a photo, link a record), without holding extra state or running another query.
- **A modal sheet that watches providers must be a `ConsumerStatefulWidget` (or `ConsumerWidget`).** If it borrows the opener's `WidgetRef`, provider changes rebuild the opener, not the sheet, so the spinner never clears.
- **One-off service calls** do not need a notifier: call `ref.read(serviceProvider).method()` from the handler.
- **Run independent reads in parallel with `Future.wait`**, including batches of signed URLs. Total latency is then the slowest call, not the sum.
- **Start slow AI work early.** Kick off task generation when the user confirms a scan, not when they tap Save, so the result is usually ready by then (`task_generation_sheet.dart`).
- **Router and auth stay separate.** `routerProvider` watches the auth providers, and auth logic never lives in the router.

## Freezed, JSON and models

- **`field_rename: snake` leaves names without capitals alone** (`is24x7` stays `is24x7`). Use `@JsonKey(name: 'is_24x7')`, and add `// ignore_for_file: invalid_annotation_target` at the top of the file.
- **Ephemeral state** (wizard steps, form drafts, composite detail models such as a task plus its completions) is `@freezed` without `fromJson`: no `.g.dart` part, only `.freezed.dart`.
- **Keep list models lean.** Assemble a composite detail model only when the detail screen opens.
- **RPC results** use a named `fromRpc(Map)` factory, and an `empty()` factory for when the RPC returns null, so null never reaches the UI.
- **Enums you own** use `@JsonEnum(valueField: 'value')`, with a `final String value` and a `String get label`.
- **Picker options that never leave the form** can be a record typedef, `({String id, String name})`, with no model class.
- **Catalogs** (DB enum values with labels, icon keys) are `abstract final class`es with a `static const all` list and one lookup with a fallback (`labelFor`, `CategoryIcons.forKey`). Duplicated switches drift away from the database values.
- **Store icon and color choices as strings in the database** (an icon key, a hex color) and map them at render time. Never persist a `Color` or an `IconData`.
- **A nested select must include every `required` model field.** A missing one fails in `fromJson` with `TypeError: null is not X`.
- **Flatten nested rows explicitly.** When a nested select does not map onto `fromJson` (a join row plus the contact's name and phone), flatten it in a private `_fromRow()` instead of patching the generated code.
- **`List<String>` fields edited as a textarea**: join with `'\n'` when the form opens; on save, split, trim and drop blank lines.
- **Optional map entries**: `if (cond) ...{'a': x, 'b': y}` adds several keys at once. For a single nullable value, `'key': ?value` is simpler.

## Supabase

- **Hard-delete tables have no `deleted_at`.** Selecting or filtering on it returns a 400 on every fetch, so check `information_schema.columns` before assuming soft delete.
- **After renaming a column, grep all of `lib/`** for the old name. Fixing one repository does not fix the others.
- **A small set of values that may grow** is `TEXT` with a `CHECK`, not a Postgres enum. An enum value can never be removed, and adding one needs `ALTER TYPE`.
- **Uploads that belong to a new row**: insert the row first, upload with its id in the storage path, then update the row with the path.
- **Create buckets with explicit `allowed_mime_types` and `file_size_limit`.**
- **Insert template rows (phases, tasks) in one `insert(rows)` call**, with `project_id` / `user_id` filled in by the client: one round trip for N rows.
- **`FileOptions` needs a direct `import 'package:supabase_flutter/supabase_flutter.dart'`.** It is not picked up through other imports.
- **New Supabase projects ship with email/password sign-in turned off.** Turn it on in Dashboard → Auth → Providers.
- **`String.fromEnvironment` needs a `defaultValue` for dev.** Without one, a run without `--dart-define` gets an empty string (`lib/core/config.dart`).

## Edge Functions

- **Use two clients.** The admin client (service role) does the database work; the caller's identity comes from `auth.getUser(token)`. Never trust a `user_id` from the request body.
- **`verify_jwt: true` is a gateway check.** The function's own `auth.getUser` is defense in depth. Functions called by pg_cron run with `verify_jwt = false` and check the `x-cron-secret` header first (`supabase/functions/_shared/cron_auth.ts`).
- **Give Claude Vision the form context.** `scan-label` takes `formType` (`system` or `appliance`) so the prompt uses the right category list.

## Navigation and sheets

- **Sheets and pickers expose `static Future<T?> show(BuildContext context, ...)`**, or a top-level `show*Picker()` that returns a typed record (`({String id, String name})?`), so callers never build the widget themselves.
- **A sheet's future completes when it pops**, which can happen before async work started inside it finishes (a picker, an upload). If the caller must wait for that work, have `show()` await a `Completer` that the work completes.
- **Cap a sheet with variable content** at a fraction of the screen height and scroll the body. In a sheet's `Column`, a list takes the remaining space as `Flexible(child: ListView(shrinkWrap: true))`.
- **Full-screen media viewers inside a feature** can use `MaterialPageRoute(fullscreenDialog: true)`. They need no named route.
- **Forms with unsaved changes** confirm the discard through `PopScope`, which also covers the Android system back gesture.
- **Create and edit share one screen.** `bool get _isEditing => widget.existing != null` drives the title, the save path and the prefilled controllers.

## Layout and widgets

- **`AnimatedSwitcher` for tab content needs `layoutBuilder` with `Stack(alignment: Alignment.topCenter)`.** The default centers the incoming child inside the outgoing child's taller box.
- **When switching tabs, call `jumpTo(0)` synchronously before `setState`.** In a post-frame callback it lands a frame late, and the content jumps.
- **Pull-to-refresh on short or empty lists needs `AlwaysScrollableScrollPhysics()`.** Without it the gesture never registers.
- **Show local picker photos with `Image.file(File(xFile.path))`.** `CachedNetworkImage` is for network URLs only.
- **Inline editable rows own their `TextEditingController`s** in the row's data class, with a `dispose()` that the parent calls when it removes a row.
- **`.withValues(alpha:)` is a method call**, so a decoration that uses it cannot be `const`. Make the decoration `final` and keep its inner parts `const`.
- **A before/after slider needs no painter.** Use `ClipRect(child: Align(widthFactor: divider, child: before))` over the after photo (`pair_slider.dart`).
- **Disable the primary button while its write is in flight** (`AuroraButton(loading: true)`) so a double tap cannot submit twice.
- **A search field owns its controller and its 300 ms debounce `Timer`**, and gives the parent `onChanged(String?)`.

## Dart, lints and tooling

- **A `State` method without parameters that uses `this.context` after an `await`** (guarded by `mounted`) satisfies `use_build_context_synchronously`.
- **A regex that contains `'` breaks a single-quoted Dart string.** Use a raw double-quoted string (`r"..."`).
- **Permission rules in `.claude/settings.local.json` take exact tool names.** `WebSearch*` is silently skipped, so write `WebSearch`.
