#!/usr/bin/env bash
# Hard-coded value guard. Usage: tool/check_hardcoded.sh [paths...]
# Defaults to all of lib/. Fails if numeric/color literals appear in widget code.
# Allowed only in lib/core/theme/ (token definitions). Comment lines are skipped.
# Motion: no Duration(, Curves., Cubic(, SpringDescription( or HapticFeedback.
# outside lib/core/theme/; lib/core/motion/haptics.dart is the one place that
# may call HapticFeedback (everything else goes through AuroraHaptics).
# Zero is structural (Positioned.fill-style insets, elevation: 0), so the named
# geometry patterns below flag non-zero values only.
set -u
cd "$(dirname "$0")/.."
paths=("$@"); [ ${#paths[@]} -eq 0 ] && paths=(lib)
nz='-?[0-9.]*[1-9]'   # a non-zero numeric literal
patterns=(
  # Insets, gaps, radii, fonts, icons
  'EdgeInsets(Directional)?\.(all|fromLTRB|fromSTEB)\(\s*[0-9]'
  "\b(top|bottom|left|right|start|end|horizontal|vertical):\s*$nz"
  'SizedBox\((width|height):\s*[0-9]'
  'BorderRadius\.circular\(\s*[0-9]'
  'Radius\.(circular|elliptical)\(\s*[0-9]'
  'fontSize:\s*[0-9]'
  '\bsize:\s*[0-9]'
  '\b(height|width):\s*[0-9]'
  "\b(min|max)(Width|Height):\s*$nz"
  "\b(iconSize|splashRadius|radius|dimension|strokeWidth|thickness|elevation|blurRadius|spreadRadius|indent|endIndent|letterSpacing|spacing|runSpacing|mainAxisSpacing|crossAxisSpacing|mainAxisExtent):\s*$nz"
  'Alignment\(\s*-?[0-9.]+\s*,\s*-?[0-9.]+\s*\)'
  # Colors and opacity
  'Color\(0x'
  'Color\.from(ARGB|RGBO)\('
  '(^|[^A-Za-z])Colors\.[a-z]'
  'withValues\(alpha:\s*[0-9]'
  '\.(withOpacity|withAlpha)\('
  "\bopacity:\s*$nz"
  # Motion: tokens live in lib/core/theme/aurora_motion.dart (AuroraMotion).
  '\bDuration\('
  '\bCurves\.'
  '\bCubic\('
  '\bSpringDescription\('
  '\bHapticFeedback\.'
)
fail=0
for pat in "${patterns[@]}"; do
  out=$(grep -rnE --include='*.dart' "$pat" "${paths[@]}" 2>/dev/null \
    | grep -v '^lib/core/theme/' | grep -v '\.g\.dart' | grep -v '\.freezed\.dart' \
    | { if [ "$pat" = '\bHapticFeedback\.' ]; then grep -v '^lib/core/motion/haptics\.dart:'; else cat; fi; } \
    | grep -vE '^[^:]+:[0-9]+:\s*(//|\*)')
  if [ -n "$out" ]; then
    echo "== $pat"; echo "$out" | head -${MAX_LINES:-20}
    echo "   ($(echo "$out" | wc -l | tr -d ' ') total)"; fail=1
  fi
done
[ $fail -eq 0 ] && echo "No hard-coded values found." || { echo "Hard-coded values found."; exit 1; }
