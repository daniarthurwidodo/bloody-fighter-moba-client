#!/usr/bin/env bash
# Run all GUT tests headless. Exit code 0 = all pass. Extra args go to GUT (e.g. -gtest=res://tests/unit/test_x.gd).
set -euo pipefail

GODOT="${GODOT:-$HOME/Desktop/godot-4.8/Godot.app/Contents/MacOS/Godot}"
PROJECT="$(cd "$(dirname "$0")/.." && pwd)"

if [ ! -x "$GODOT" ]; then
  echo "Godot not found at $GODOT. Set the GODOT env var." >&2
  exit 1
fi

if [ ! -f "$PROJECT/addons/gut/gut_cmdln.gd" ]; then
  echo "GUT not found in $PROJECT/addons/gut." >&2
  exit 1
fi

# Build the class cache so class_name scripts resolve on a fresh checkout.
"$GODOT" --headless --path "$PROJECT" --import >/dev/null 2>&1 || true

# Godot prints analyzer warnings only in debug mode. Load every script once with --debug.
# project.godot turns warnings into errors, so a warning also fails the load.
LOAD_OUTPUT="$("$GODOT" --headless --debug --path "$PROJECT" -s tests/tools/load_all_scripts.gd 2>&1)" && LOAD_STATUS=0 || LOAD_STATUS=$?
printf '%s\n' "$LOAD_OUTPUT"
if [ "$LOAD_STATUS" -ne 0 ] || printf '%s' "$LOAD_OUTPUT" | grep -qE 'WARNING:|SCRIPT ERROR|Parse Error'; then
  echo "test.sh: a script has a warning or does not load (see output above)." >&2
  exit 1
fi

OUTPUT="$("$GODOT" --headless --path "$PROJECT" -s addons/gut/gut_cmdln.gd -gexit "$@" 2>&1)" && STATUS=0 || STATUS=$?
printf '%s\n' "$OUTPUT"

# GUT exits 0 when a test script fails to load. Fail on these markers.
if printf '%s' "$OUTPUT" | grep -qE 'SCRIPT ERROR|Ignoring script'; then
  echo "test.sh: a script failed to load (see output above)." >&2
  exit 1
fi
exit "$STATUS"
