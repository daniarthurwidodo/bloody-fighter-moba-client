# Android (emulator first)

## Tools (already on this machine)
- Android SDK: `~/Library/Android/sdk` (`adb`, `emulator`, `cmdline-tools`)
- JDK 17
- Godot 4.8 and Android export templates (install template in step 2)

## Setup (done on this machine)
1. Godot 4.8 export templates: installed (`~/Library/Application Support/Godot/export_templates/4.8.stable`).
2. Godot editor settings (`editor_settings-4.8.tres`): `android_sdk_path`, `java_sdk_path` (JDK 17) and `debug_keystore` (`~/.android/debug.keystore`, alias `androiddebugkey`, password `android`) are set.
3. SDK: `build-tools;36.1.0` (Godot 4.8 asks for it), `system-images;android-35;google_apis;arm64-v8a`.
4. AVD `bfm-pixel` (Pixel 6, Android 35, arm64).
5. `export_presets.cfg`: preset `Android`, package `com.bloodyfighter.moba`, arm64-v8a only, no Gradle build, debug signing.
6. `project.godot`: Compatibility renderer, landscape, `import_etc2_astc=true` (Android export needs it).

## Run
```
$ANDROID_HOME/emulator/emulator -avd bfm-pixel -no-window -no-audio -gpu swiftshader_indirect &
scripts/run-android.sh        # export, install, launch, check the log
SCREENSHOT=/tmp/shot.png scripts/run-android.sh   # also save a screenshot
```
Stop the emulator with `adb emu kill`. Drop `-no-window` to see the screen.

## Checks (run 2026-12-29, all pass)
- `adb devices` lists `emulator-5554  device`.
- Debug APK is 27 MB. Install and launch work. The launcher activity is `com.godot.game.GodotAppLauncher`.
- `adb logcat -s godot` shows the engine start, `OpenGL ES 3.1 ... Compatibility`, and `[INFO] [match] started with 6 units`. No crash, no script error.
- Screenshot after 70 s shows the lane scene with match time 01:10.

## Notes
- The first launch shows the Android "Viewing full screen" notice. Tap "Got it".
- Godot stops the adb server when the export ends. The script starts it again.
- With `swiftshader_indirect` the GPU is software only. FPS numbers from it mean little. Measure FPS on a real phone.
- Never commit keystores or passwords. `build/` is ignored by git.

## Real phone (Galaxy A13, `SM-A135F`)
- The phone reports only 32-bit ARM (`armeabi-v7a`). `export_presets.cfg` builds both `armeabi-v7a` and `arm64-v8a`. The APK is about 55 MB.
- With more than one device, set `ANDROID_SERIAL=<serial>` before `scripts/run-android.sh`. Get the serial with `adb devices`.
- Result on 2026-12-29: 59 to 60 FPS on the idle scene (Mali-G52, 60 Hz). Play-time FPS is not checked yet.
- Godot logs `Image format RGBAFloat not supported by hardware, converting to RGBAHalf` 4 times at start. The engine does this. It is harmless.
