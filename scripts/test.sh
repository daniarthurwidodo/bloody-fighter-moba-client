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

exec "$GODOT" --headless --path "$PROJECT" -s addons/gut/gut_cmdln.gd -gexit "$@"
