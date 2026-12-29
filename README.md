# Bloody Fighter MOBA

5v5 3D MOBA with bots. Godot 4.8, GDScript. Android first.

## Status
Early build. See `tasks.md`.

## Requirements
- Godot 4.8 at `~/Desktop/godot-4.8/Godot.app` (or set the `GODOT` env var to your binary)
- JDK 17
- Android SDK with an arm64 emulator image (for Android runs)

## Quick start
```
scripts/test.sh          # run all tests, headless
scripts/run-android.sh   # export, install and launch on the emulator (start it first, see docs/android.md)
"${GODOT:-$HOME/Desktop/godot-4.8/Godot.app/Contents/MacOS/Godot}" --path .   # open the game
```
GUT 9.6.1 is in `addons/gut/`.

## Docs
- `AGENTS.md` — rules for agents and contributors (TDD, acceptance criteria, layers)
- `MEMORY.md` — decisions and facts
- `docs/gdd/` — game design, one file per topic
- `docs/architecture.md` — core vs scenes
- `docs/testing.md` — test setup and conventions
- `docs/android.md` — emulator and device runs
- `tasks.md` — task tracker (status, criteria, evidence)
