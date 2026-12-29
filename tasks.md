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
**Next task: T14** (Bot state machine). Auto-run approved for T06 to T16 (see `MEMORY.md`).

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
| T19 | Camera sensitivity, frame-rate independent smoothing, FPS counter, sim tick budget guard | DONE | user request | 117 of 117 tests pass, test.sh exit 0. Sim tick avg 278 us, worst 713 us (allowed 2000 us). Emulator shows 18 to 26 FPS on a software GPU: the 60 FPS minimum is NOT verified, needs a real phone |

## M2 Heroes and bots
| ID | Task | Status | Criteria | Evidence |
|---|---|---|---|---|
| T12 | Hero entity and respawn | DONE | `gdd/05-heroes.md` (draft defaults, user approved) | 80 of 80 tests pass, test.sh exit 0 |
| T13 | Touch controls: joystick, move command, camera follow | DONE | `gdd/07-controls-mobile.md` | Core and math tests pass (see T19 count). Emulator: stick drag moved the hero, camera followed, no crash, stick inside the safe area (shots in session scratch) |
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
- **60 FPS minimum is not verified.** The emulator GPU is software only (18 to 26 FPS). Measure on a real phone with the on-screen FPS label. `tests/unit/test_sim_performance.gd` only proves the sim leaves room in the frame.
- Camera sensitivity is a property of `CameraRig` (0.25 to 2.0, default 1.0). No settings screen yet.
- Minions of one wave spawn at the same point and walk the same line, so they draw on top of each other. Polish task (T16): spread the spawn.
- Equal waves nearly cancel each other. A match takes a very long time to end. Balance task (T16).
- Victory/Defeat text is checked by `tests/unit/test_match_hud.gd`, not by a full match run.
- The human hero is on the map but cannot attack on command. It auto-attacks. Skills are T17 (blocked on spec).
- Godot 4.8 has a built-in `VirtualJoystick` class. Our stick is `MoveStick` to avoid the clash.
- `run-android.sh` retries the install, because Godot's export can stop the adb server late.

## Current task detail: T14
Not started. Needs the bot spec in `gdd/06-bots-ai.md` (state machine: PUSH, FIGHT, RETREAT, RECALL, with the HP retreat threshold). The thresholds are not set. Draft defaults to confirm: retreat below 30% HP, return to PUSH at 70% HP.
