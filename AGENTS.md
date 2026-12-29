# AGENTS.md

Rules for every agent and human on this repo. Read this file first. Then read `MEMORY.md`.

## Project
Bloody Fighter MOBA. A 5v5 3D MOBA, camera like Wild Rift. Godot 4.8, GDScript only.
Android first (emulator, then device). Local play with bots. Backend comes later.

## Repo map
| Path | Content |
|---|---|
| `./` | Godot project root (this folder) |
| `src/core/` | Game logic. Pure GDScript. No `Node`. |
| `src/scenes/` | Views and input. Thin. |
| `tests/` | GUT tests (`unit/`, `integration/`) |
| `docs/gdd/` | Game design, one file per topic |
| `docs/*.md` | Architecture, testing, Android, backlog |
| `scripts/` | `test.sh`, later `run-android.sh` |

The backend lives in a separate folder (`../bloody-fighter-backend/`). It is empty. Do not use it yet.

## Layers (hard rule)
1. **Core** (`src/core/`): state, rules, bots. Extends `RefCounted`. Never uses `Node`, `SceneTree` or `src/scenes/`.
2. **Scenes** (`src/scenes/`): draw core state. Read input. Send commands to core.
3. Core does not know scenes exist. Scenes call core. Never the reverse.

Core uses a fixed step: `Sim.tick()`. Same input gives same output. No `randf()` without the sim seed.
This keeps core ready to run on a server later.

## TDD (mandatory)
1. **Red.** Write one failing GUT test from one acceptance criterion. Run it. See it fail for the right reason.
2. **Green.** Write the smallest code that passes.
3. **Refactor.** Clean up. Run all tests.
4. Bug fix: write a test that reproduces the bug first. Then fix.
5. Do not write core code without a failing test first.
6. Scenes are not unit-tested. Check them with the acceptance criteria and the emulator run.

Run tests: `scripts/test.sh` (headless). It must exit 0 before any task is done.

## Acceptance criteria (mandatory)
- Each task states criteria as `Given / When / Then` lines before work starts. Put them in the task and in the matching `docs/gdd/*.md`.
- Each criterion maps to at least one test (core) or one manual check (scene).
- A task is done only when: every criterion passes, `scripts/test.sh` exits 0, and the output is quoted in the report.
- Scene tasks also need: the match scene starts with no errors, and a screenshot or `adb logcat` excerpt.

Example:
```
Given a tower with range 8 and an enemy minion at distance 5
When the sim ticks until the tower attack cooldown ends
Then the minion health is lower by the tower damage
```

## Code rules
- No magic numbers or strings. Use named constants or data resources in `src/core/data/`.
- One function does one thing. Maximum 40 lines. Maximum 3 parameters (else use a dictionary or a class).
- Nesting depth 2 at most. Use guard clauses.
- Type every variable and function (`var hp: int`, `-> void`).
- Names: functions are verbs. Booleans start with `is_`, `has_`, `can_`, `should_`.
- No commented-out code. No raw `print()`, `push_warning()` or `push_error()` in game code. Log with `Log` (see Logging).
- Handle every failure path. Check input at the boundary. Fail early.
- Write a comment only for a non-obvious WHY.
- Search for existing code before you write new code.
- Smallest change that works. Do not refactor unrelated code.

## Logging
Use `Log` (`src/core/log/log.gd`). It is static, so core and scenes can both call it.
- Call `Log.debug|info|warn|error(tag, message)`. The tag names the system, for example `"sim"` or `"combat"`.
- `DEBUG` = per-tick detail (off by default). `INFO` = match events. `WARN` = a bad state that the code recovers from. `ERROR` = a failure path.
- Log every failure path with context (ids, values). Do not log in a hot loop at `INFO` or above.
- Only `Log.write_console` calls `print` and `push_*`. Do not add other console output.
- To test a log, set `Log.sink` to a lambda that collects entries. Call `Log.reset()` in `before_each` and `after_each`.
- Never log secrets.

## Orchestration
The main thread is the orchestrator. It plans, passes one task to one agent, and checks the result. It does not code large tasks itself.

| Role | Agent | Task type | Gate |
|---|---|---|---|
| Spec | `product-manager` | GDD, acceptance criteria | `reviewer` |
| Test | `sdet` | Failing tests from criteria | tests fail for the right reason |
| Build | `senior-engineer` | Core and scenes (GDScript) | `scripts/test.sh` exits 0 |
| Review | `reviewer` | Diff against this file | APPROVE |
| Verify | `qa-engineer` | Emulator run against criteria | PASS |

Flow per task: Spec → Test (red) → Build (green) → Review → Verify.
- Run tasks in parallel only if they touch different files.
- No Godot-specific agent exists. Put this file and the task criteria in every prompt.
- Stop and ask the user when: a criterion is unclear, a task needs more than 6 files, or an install or system change is needed.

## Git
- Agents stage files only. Agents never write commit messages.
- Stop and ask: "Ready to commit — what's your commit message?" Use the user's exact text.
- Add no `Co-Authored-By` line unless the user asks.

## Memory
`MEMORY.md` holds decisions and facts that code does not show. Read it at start. Add one line after a lasting decision.
