# tasks.md

Single task tracker for this project. Agents and humans update it in the same change as the work.

## Rules
- Status values: `TODO`, `DOING`, `DONE`, `BLOCKED`.
- Only one task is `DOING` at a time, unless the files do not overlap.
- A task starts only when its acceptance criteria are written (Given / When / Then) in the linked GDD file.
- A task is `DONE` only when every criterion passes and `scripts/test.sh` exits 0. Write the evidence in the Evidence column.
- `BLOCKED` needs a reason in the Notes column.
- Add new tasks at the end of their milestone. Do not renumber old tasks.
- Task flow and agent roles: see `AGENTS.md` (Spec → Test → Build → Review → Verify).

## Current
**Next task: T13** (Touch controls). Auto-run approved for T06 to T16 (see `MEMORY.md`).

## M0 Setup
| ID | Task | Status | Criteria | Evidence |
|---|---|---|---|---|
| T01 | Docs, `AGENTS.md`, `MEMORY.md`, `README.md`, git | DONE | — | files exist, git repo in client folder |
| T02 | Godot 4.8, export templates, AVD `bfm-pixel` | DONE | — | `Godot --version` = 4.8.stable, `emulator -list-avds` = `bfm-pixel` |
| T03 | Godot project scaffold, GUT, `scripts/test.sh` | DONE | — | test.sh exit 0, fails (exit 1) on a failing or broken test |
| T04 | `Log` logger and `src/` layout | DONE | `AGENTS.md` (Logging) | 6 Log tests pass |

## M1 Lane, towers, minions, base
| ID | Task | Status | Criteria | Evidence |
|---|---|---|---|---|
| T05 | Sim tick and match state | DONE | `gdd/01-core-loop.md` | 13 of 13 tests pass, test.sh exit 0 |
| T06 | Unit, health, damage, cleanup | DONE | `gdd/03-units-minions.md` | 20 of 20 tests pass, test.sh exit 0 |
| T07 | Towers and base rules (target, protection) | DONE | `gdd/04-towers-base.md` | 37 of 37 tests pass, test.sh exit 0 |
| T08 | Lane data and minion waves, movement | DONE | `gdd/02-map-lane.md`, `gdd/03-units-minions.md` | 55 of 55 tests pass, test.sh exit 0 |
| T09 | Win check (base at 0 HP ends match) | DONE | `gdd/00-overview.md`, `gdd/04-towers-base.md` | 60 of 60 tests pass, test.sh exit 0 |
| T10 | Match scene: 3D lane, unit views, health bars, fixed camera | DONE | `gdd/08-art-audio.md` | 70 of 70 tests pass. Headless run 120000 frames: no errors. Render check: blue round, red angular, health bars, fixed angle (frame `f00000398.png`). Known gaps: see Notes |
| T11 | Android: fix Godot settings (`java_sdk_path`, debug keystore), export preset, run on `bfm-pixel` | DONE | `docs/android.md` | `scripts/run-android.sh` exit 0: app running, no errors in log. Screenshot at 01:10 shows lane scene. FPS not measured (software GPU) |
| T18 | OOP refactor: system pipeline, `TargetSelector`, protection rules, read-only `hp`, `WorldBuilder` | DONE | `AGENTS.md` (OOP) | 83 of 83 tests pass before and after. Seam tests added first (3). Scene runs headless, no errors |

## M2 Heroes and bots
| ID | Task | Status | Criteria | Evidence |
|---|---|---|---|---|
| T12 | Hero entity and respawn | DONE | `gdd/05-heroes.md` (draft defaults, user approved) | 80 of 80 tests pass, test.sh exit 0 |
| T13 | Touch controls: joystick, move command, camera follow | DOING | `gdd/07-controls-mobile.md` | — |
| T14 | Bot state machine | TODO | `gdd/06-bots-ai.md` | — |
| T15 | Full 5v5 bot match test | TODO | `gdd/06-bots-ai.md` | — |
| T17 | Hero skills (3 per hero, cooldowns) | BLOCKED | `gdd/05-heroes.md` | Blocked: skill list not specified |

## M3 Polish
| ID | Task | Status | Criteria | Evidence |
|---|---|---|---|---|
| T16 | Balance data and performance pass | TODO | `gdd/08-art-audio.md` | — |

## Later
- Backend (separate folder `../bloody-fighter-backend/`): run core on a server.

## Notes
- Minions of one wave spawn at the same point and walk the same line, so they draw on top of each other. Polish task (T16): spread the spawn.
- Equal waves nearly cancel each other. A match takes a very long time to end (probe: outer tower still alive after 24000 ticks). Balance task (T16).
- Victory/Defeat text is checked by `tests/unit/test_match_hud.gd`, not by a full match run.
- Camera pan is drag only (touch). Mouse drag works through touch emulation.

## Current task detail: T13
Agent flow: `sdet` → `senior-engineer` → `reviewer` → `qa-engineer` (emulator).
Files: `src/core/sim/move_command.gd`, `src/core/sim/sim.gd`, `src/core/systems/movement_system.gd`, `src/scenes/ui/joystick_math.gd`, `src/scenes/ui/virtual_joystick.gd`, `src/scenes/camera/camera_rig.gd`, `src/scenes/match/match.gd`.

Scope: move joystick and camera follow. There is no attack button: heroes auto-attack (`gdd/05-heroes.md`). Skill buttons come with T17.

Criteria (from `gdd/07-controls-mobile.md` and `gdd/05-heroes.md`):
- Given a touch on the joystick, When the finger moves, Then the move command direction matches the drag direction.
- Given the joystick is released, When the sim ticks, Then the hero stops.
- Given a move command, When the sim ticks, Then the hero moves by `move_speed` per second in that direction, and never faster for a long drag.
- Given a dead hero, When it gets a move command, Then it does not move.
- Given a command with no unit, When it is submitted, Then it is ignored and an error is logged.
- Given a phone in landscape, When the match scene loads, Then the joystick is inside the safe area.
- Given the match, When the hero moves, Then the camera follows it.
