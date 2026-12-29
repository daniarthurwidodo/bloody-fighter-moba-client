#!/usr/bin/env bash
# Export a debug APK, install it on the connected emulator or device, launch it, and check the log.
# Start the emulator first:  $ANDROID_HOME/emulator/emulator -avd bfm-pixel
# Env: GODOT, ANDROID_HOME, JAVA_HOME, WAIT_SECONDS (default 20), SCREENSHOT (png path, optional).
set -euo pipefail

GODOT="${GODOT:-$HOME/Desktop/godot-4.8/Godot.app/Contents/MacOS/Godot}"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
export JAVA_HOME="${JAVA_HOME:-$(/usr/libexec/java_home -v 17)}"
PROJECT="$(cd "$(dirname "$0")/.." && pwd)"
ADB="$ANDROID_HOME/platform-tools/adb"
APK="$PROJECT/build/bloody-fighter-moba.apk"
PACKAGE="com.bloodyfighter.moba"
ACTIVITY="com.godot.game.GodotAppLauncher"
PRESET="Android"
WAIT_SECONDS="${WAIT_SECONDS:-20}"
CRASH_PATTERN="FATAL EXCEPTION|SCRIPT ERROR|Parse Error|ANR in"

if [ ! -x "$GODOT" ]; then echo "Godot not found at $GODOT. Set GODOT." >&2; exit 1; fi
if ! "$ADB" get-state >/dev/null 2>&1; then
  echo "No device. Start the emulator: $ANDROID_HOME/emulator/emulator -avd bfm-pixel" >&2
  exit 1
fi

mkdir -p "$PROJECT/build"
"$GODOT" --headless --path "$PROJECT" --export-debug "$PRESET" "$APK"
# The Godot export stops the adb server when it exits, sometimes after this script has
# restarted it. Start it again and retry the install.
INSTALL_ATTEMPTS=3
RETRY_PAUSE_SECONDS=3
for attempt in $(seq 1 "$INSTALL_ATTEMPTS"); do
  if "$ADB" start-server && "$ADB" wait-for-device && "$ADB" logcat -c && "$ADB" install -r "$APK"; then
    break
  fi
  if [ "$attempt" -eq "$INSTALL_ATTEMPTS" ]; then
    echo "run-android.sh: install failed after $INSTALL_ATTEMPTS attempts." >&2
    exit 1
  fi
  sleep "$RETRY_PAUSE_SECONDS"
done
"$ADB" shell am start -n "$PACKAGE/$ACTIVITY"
sleep "$WAIT_SECONDS"

"$ADB" logcat -d -s godot:V
if [ -n "${SCREENSHOT:-}" ]; then "$ADB" exec-out screencap -p > "$SCREENSHOT"; fi

if "$ADB" logcat -d | grep -E "$CRASH_PATTERN"; then
  echo "run-android.sh: crash or script error in the log." >&2
  exit 1
fi
if [ -z "$("$ADB" shell pidof "$PACKAGE" | tr -d '\r')" ]; then
  echo "run-android.sh: app is not running." >&2
  exit 1
fi
echo "run-android.sh: app is running, no errors in the log."
