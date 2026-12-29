# MEMORY.md

Short facts and decisions. One line each. Newest at the bottom of each section.

## Decisions
- 2026-12-29: Engine is Godot 4.8. Language is GDScript only.
- 2026-12-29: Game is 5v5 3D MOBA. Camera is fixed top-down, like Wild Rift.
- 2026-12-29: Core logic is pure `RefCounted` with a fixed-step tick. Scenes are thin views.
- 2026-12-29: Test framework is GUT, run headless.
- 2026-12-29: Android emulator first. Renderer is Compatibility (Vulkan is unstable on the emulator).
- 2026-12-29: Backend comes later. Core stays deterministic so it can run on a server.
- 2026-12-29: M1 scope: one lane, two bases, towers, minion waves. No heroes yet.
- 2026-12-29: Game code lives in `src/` (`src/core/`, `src/scenes/`). Tests in `tests/`, GUT in `addons/`. Godot project root is the client folder.
- 2026-12-29: Logging uses static `Log` (`src/core/log/log.gd`) with an injectable sink. No raw `print`/`push_*` elsewhere.
- 2026-12-29: `scripts/test.sh` fails on script load errors (GUT exits 0 on parse errors).

## Environment
- Android SDK: `~/Library/Android/sdk` (`adb`, `emulator` present).
- JDK 17 installed.
- Godot 4.8.stable is at `~/Desktop/godot-4.8/Godot.app` (no admin rights, so no `/Applications`; binary: `Contents/MacOS/Godot`). Not on `PATH`. `brew install --cask godot` into `/Applications` needs `sudo`, so do not use it. Scripts use the `GODOT` env var, with this path as default.
- Apple Silicon: use an arm64 emulator image.
- AVD: `bfm-pixel` created 2026-12-29 (Pixel 6, Android 35 `google_apis` arm64-v8a, in `~/.android/avd/`). Not booted yet. Start: `$ANDROID_HOME/emulator/emulator -avd bfm-pixel`. Image installed with `cmdline-tools/23.0/bin/sdkmanager` (`cmdline-tools/latest` is the older 19.0). Needs `JAVA_HOME` = JDK 17. SDK also has platforms android-33 to 37, build-tools 30.0.3 to 37.0.0, NDK 27.1 and 28.2.
- Godot 4.8 editor settings: `android_sdk_path` is set. `java_sdk_path` is empty and `JAVA_HOME` is unset (`java` on `PATH` is 17). `debug_keystore` points to a missing file under `~/Library/Application Support/Godot/keystores/`. `~/.android/debug.keystore` exists. Fix in step 6.

## Open questions
- Hero roster and abilities (see `docs/gdd/05-heroes.md`).
- Free camera option: not planned.
