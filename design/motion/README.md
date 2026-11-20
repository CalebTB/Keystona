# design/motion: animation reference boards

These are the source files of every motion board from Keystona's two design canvases ("Keystona logo & launch motion" and the Aurora storyboard's "Bring it together" page), exported Nov 19, 2026. They are **references for timing and feel**, not app code.

**The spec is `design/Keystona_Motion_Spec.md`.** Its §2.0 maps every motion ID (A1, B3, C8, …) to a board here. When a board and the spec disagree, the spec wins (see the spec's §6 open decisions).

## What's here

| Path | What it is |
|---|---|
| `<Board>.dc.html` | One board. Most are a 390-wide phone that loops, with a caption strip underneath that says what's happening and when. |
| `frames/<Board>_<ms>ms.png` | Still frames, named by milliseconds into the loop (e.g. `TrValidate_04300ms.png` = the keystone locking in Save). Usually one per caption stage, plus extra frames for the busiest moments. Use them to compare golden-test frames. |
| `support.js` | A tiny local stand-in for the design canvas runtime so the boards open in a browser. Not used by the app. |

Board name prefixes:
- `Mo` / `Ev`: the arch's motion and everyday rules
- `Tr`: screen transitions
- `Mm`: moments
- `Mx`: more moments
- the rest: the Bring it together boards

## How to watch one
Open any `.dc.html` file in Chrome or Safari; it loops on its own. `ArchMaster.dc.html` imports `Arch.dc.html`, which only works on the canvas, so its small arches show blank locally. `Arch.dc.html` itself is the geometry to port.

## How to read the timing
Each board's `<style>` has `@keyframes` plus `animation: <name> <D>s linear infinite`. A keyframe at `p%` happens at `p × D` into the loop. The easing for each segment is the `animation-timing-function` on the keyframe where that segment starts:
- `cubic-bezier(.2,.8,.2,1)` = `AuroraMotion.out`
- `cubic-bezier(.4,0,1,1)` = `AuroraMotion.inn`
- `cubic-bezier(.2,1.25,.35,1)` = `AuroraMotion.overshoot`, the small overshoot used for pops and keystone drops

Fingers (grey circles) show where a tap, drag or long-press happens.

## Rules for building from these
- Rebuild in Flutter with `AuroraMotion` tokens and `AuroraHaptics`. **Do not port the HTML or CSS.**
- Durations and ordering come from the board; colors, type and components come from the Aurora design system.
- Board copy, names and numbers are demo data (the 1428 Elm Hollow demo home), not real user data.
- Reduce Motion, performance and security rules are in the spec (§0, §3, §4), not on the boards.

## Prompt to start a patch in Claude Code
> Build patch P2 from `design/Keystona_Motion_Spec.md`. For A5, use `design/motion/TrValidate.dc.html` as the timing reference: read its keyframes and compare against `design/motion/frames/TrValidate_*.png`. Rebuild it in Flutter with AuroraMotion tokens; don't port the HTML or CSS. Follow the patch's "Done when" and fill in the PR template.
