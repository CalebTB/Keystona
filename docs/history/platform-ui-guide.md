# Platform UI Guide (retired)

Last reviewed: 2026-11-19. Summary of the HomeTrack Platform UI Compliance Guide (v1.1, February 2026). The full text is in git history: `git log --follow -- docs/history/platform-ui-guide.md`.

**Status: retired.** Do not build from it. The Aurora kit in `design/` is the source of truth for every screen, and screens are built from `apps/keystona/lib/core/widgets/aurora/` and the `Aurora*` tokens.

## What it prescribed

- **iOS first.** Build to Apple's Human Interface Guidelines on the theory that App Review enforces them and Android "follows naturally".
- **Cupertino on iOS, Material on Android** for every component Apple ships natively: date and time pickers, alert dialogs, action sheets, context menus, spinners, switches, sliders, search bars, navigation bars, tab bars, pull-to-refresh (`CupertinoSliverRefreshControl` vs `RefreshIndicator`).
- **`.adaptive()` constructors** wherever Flutter has them (`Switch`, `Slider`, `CircularProgressIndicator`, `Checkbox`, `Radio`).
- **A component matrix** in three tiers: must be platform-native, use `.adaptive()`, and custom "brand" components built once (cards, status badges, empty states, skeletons, snackbar, upgrade sheet, offline banner, health gauge, lifespan bar, before/after slider).
- **Adaptive helpers**: a platform service, `showAdaptiveAlert` / `showAdaptiveActionSheet`, `AppTextField` / `AppPicker`, private `_IOSFoo` / `_AndroidFoo` widget pairs.
- **Platform-specific navigation**: `CupertinoPageRoute` and large-title nav bars on iOS; nav-bar "+" on iOS and a `FloatingActionButton` on Android; `GestureDetector` (no ripple) on iOS, `InkWell` on Android.
- **Swipe actions** on list rows (swipe to delete, swipe to complete or skip a task) and a haptics table (medium on task done and upload, light on toggles, heavy on errors).
- **An App Store rejection-risk table** (Material pickers or dialogs on iOS, FAB as the only add button, missing safe areas, permission prompts without an explanation).

## Why it is retired

Aurora is one custom look on both platforms. The kit draws the same screens for iOS and Android: its own top bars, tab bar, sheets (`AuroraSheet`), switches (`AuroraSwitch` / `AuroraToggleRow`), buttons and chips. Feature code never branches on the platform. Long-press menus replace swipe actions and the ⋯ buttons on task rows. The kit, not a platform matrix, decides where a native control appears. The Navy/Gold `AppColors` components this guide referred to are gone.

## Still true

- **44 pt minimum touch targets** (the kit's rule; the old guide and the old sprint plan said 48 dp).
- **Native pickers only where the kit draws them.** Today that means system date and time pickers, the photo and file pickers, the camera hand-off and the contacts picker. Wrap a `TextField` inside a Cupertino popup in `Material(type: transparency)`.
- **Safe areas**: content stays clear of the notch, Dynamic Island, home indicator and Android gesture bar.
- **Explain a permission before the system prompt** (camera, photos, contacts, notifications), and never ask twice once it is denied. Each prompt needs its `Info.plist` usage string (`NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSContactsUsageDescription`, `NSMicrophoneUsageDescription`) and the matching `AndroidManifest.xml` permission (`READ_CONTACTS` is declared; `CAMERA` is still to add, see `FOLLOW_UPS.md`).
- **iOS back swipe must keep working**: do not replace the router's page transitions with ones that block it.
- **Haptics on key moments** (task done, upload done, delete confirmed) remain a good default where the kit and `design/Keystona_Implementation_Notes.md` do not say otherwise.

### Android items to verify before launch

- **System back and predictive back**: back dismisses a sheet or dialog first, then pops the stack; on a tab root it leaves the app. Forms with unsaved changes use `PopScope` to confirm the discard (task form, document upload and the delete-account dialog do this today).
- **Edge-to-edge**: Android 15 enforces edge-to-edge drawing. Check status-bar and navigation-bar insets on every screen, especially bottom sheets, the tab bar and floating add buttons.
- **Notification channels**: Android 8+ needs a channel per notification kind with its own importance, and Android 13+ needs the runtime `POST_NOTIFICATIONS` prompt. None exist yet (Sprint 8 is parked; see `design/SPRINT8_PREFLIGHT.md`).
- **Runtime permissions** are requested at the moment of use, with the same pre-prompt explanation as iOS.
