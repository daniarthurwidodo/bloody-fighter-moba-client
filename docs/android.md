# Android (emulator first)

## Tools (already on this machine)
- Android SDK: `~/Library/Android/sdk` (`adb`, `emulator`, `cmdline-tools`)
- JDK 17
- Godot 4.8 and Android export templates (install template in step 2)

## Setup (step 2 and 6)
1. Install Godot 4.8 export templates (Godot editor: Editor > Manage Export Templates).
2. In Godot Editor Settings, set the Android SDK path and JDK path.
3. AVD `bfm-pixel` exists (Pixel 6, Android 35, arm64). Start it: `$ANDROID_HOME/emulator/emulator -avd bfm-pixel`.
4. Make a debug keystore with `keytool`. Do not commit it.
5. Add an Android export preset in `export_presets.cfg`. Renderer: Compatibility. Orientation: landscape.

## Run
```
scripts/run-android.sh    # export debug APK, adb install, launch, tail logcat
```
(created in step 6)

## Checks
- `adb devices` lists the emulator.
- `adb logcat -s godot` shows no errors after launch.
- Match scene runs at 30 FPS or more.

## Notes
- Compatibility renderer first. Try the Mobile renderer on a real device later.
- Never commit keystores or passwords.
