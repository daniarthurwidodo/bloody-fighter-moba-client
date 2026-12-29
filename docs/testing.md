# Testing

## Framework
GUT (Godot Unit Test), in `addons/gut/`. Version 9.6.1.

## Run
```
scripts/test.sh                 # all tests, headless
scripts/test.sh -gtest=res://tests/unit/test_combat.gd   # one file
```
`scripts/test.sh` runs Godot with `--headless` and the GUT command line runner. Exit code 0 means pass.

## Layout
- `tests/unit/` — one core class or system per file. No scenes.
- `tests/integration/` — whole sim runs (for example a full match to the end).
- File name: `test_<subject>.gd`. Test name: `test_<behavior>`.

## Conventions
- One acceptance criterion maps to one or more tests. Quote the criterion in a comment above the test only if the name is not enough.
- Tests build the sim with a fixed seed.
- Tests advance time with `sim.tick()`. They never use real time or `await`.
- Tests do not load scenes.

## TDD loop
Red, green, refactor. See `AGENTS.md`.

## Warning check
- `scripts/test.sh` first loads every script in `src/` with `godot --debug` (`tests/tools/load_all_scripts.gd`). Godot prints analyzer warnings only in debug mode.
- The run fails on any `WARNING:`, `SCRIPT ERROR` or `Parse Error`, and on a script that does not load.
- `project.godot` sets `debug/gdscript/warnings/treat_warnings_as_errors=true`, so the editor treats warnings as errors too.
- An intended warning is silenced for the lines that need it: `@warning_ignore_start("name")` and `@warning_ignore_restore("name")`. `@warning_ignore` on a function does not reach the statements inside it.
