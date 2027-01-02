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
**Next task: T15** (Full 5v5 bot match test). Reference review (`docs/assets/image.png`) gave camera task T22 and HUD task T23, both wait for the user's choices. Auto-run approved for T06 to T16 (see `MEMORY.md`).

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
| T20 | Isometric camera like Mobile Legends (orthographic, yaw 45, pitch -50), stick direction rotated by camera yaw | DONE | `gdd/07-controls-mobile.md` | 150 of 150 tests pass. Render check: diagonal lane, no skew (shot `shots-iso/f00000599.png`) |
| T21 | PC controls: WASD/arrows move, left click enemy = attack order, 1 2 3 skill keys (log only until T17) | DONE | `gdd/07-controls-mobile.md` | 184 of 184 tests pass, test.sh exit 0. E2E scratch run with a real input event: W moves hero away from camera (-2.30, -2.30); click on enemy gives focus order, hero walks into range and kills it |
| T22 | Camera tune to reference: perspective camera, pitch about 55, hero about 15% of screen height | BLOCKED | `gdd/07-controls-mobile.md` | Needs user choice (see GDD 07, Reference review) |
| T23 | HUD layout to reference: minimap, score and timer top-center, KDA, attack and skill buttons, hero frames | BLOCKED | `gdd/07-controls-mobile.md` | Needs user choice (see GDD 07, Reference review) |

## M2 Heroes and bots
| ID | Task | Status | Criteria | Evidence |
|---|---|---|---|---|
| T12 | Hero entity and respawn | DONE | `gdd/05-heroes.md` (draft defaults, user approved) | 80 of 80 tests pass, test.sh exit 0 |
| T13 | Touch controls: joystick, move command, camera follow | DONE | `gdd/07-controls-mobile.md` | Core and math tests pass (see T19 count). Emulator: stick drag moved the hero, camera followed, no crash, stick inside the safe area (shots in session scratch) |
| T14 | Bot state machine | DONE | `gdd/06-bots-ai.md` (defaults approved) | Brain, 4 states, `BotSystem`, `HealSystem` at base. 150 of 150 tests pass, test.sh exit 0 |
| T15 | Full 5v5 bot match test | TODO | `gdd/06-bots-ai.md` | — |
| T17 | Hero skills (3 per hero, cooldowns) | BLOCKED | `gdd/05-heroes.md` | Blocked: skill list not specified |
| T24 | Research: MLBB heroes, roles, lanes, items, gold. Design balance, gold and hero-spec algorithms (doc only) | DONE | `gdd/09-hero-research.md` | Doc written. No code changed. Data: 134 heroes (role, lane, win/pick/ban) in `docs/data/mlbb-heroes.csv`. Base stat and item tables not reached (wiki 402, list API has no stat fields). Build tasks wait for user choices (doc section 6) |
| T25 | Hero spec generator: role, lane, specialties, damage type, seed gives a hero spec (core only, not yet in matches) | DONE | `gdd/10-hero-generator.md` | `scripts/test.sh` exit 0, 214 of 214 tests pass (25 new). Sample at seed 1: fighter HP 782, attack 62. Data is design estimate, not MLBB stats. Not wired to `GameData.hero_stats()` yet |
| T26 | Hero balancer: win, pick and ban rates give a bounded stat step per hero (core only, evaluator injected) | DONE | `gdd/11-hero-balancing.md` | `scripts/test.sh` exit 0, 243 of 243 tests pass (29 new). Sim check with a fake evaluator: strong hero 1019 HP goes to 958 in 3 rounds, then power sits at the -5% edge. No real evaluator yet (generated heroes are not in the sim). Doc fix: shrinkage example is 50.5%, not 50.9% |
| T27 | Attack type (melee/ranged) and damage type (physical/magic/mixed) with defense in combat | DONE | `gdd/05-heroes.md` | `scripts/test.sh` exit 0, 263 of 263 tests pass (20 new). Old fights unchanged (defense 0). Attack type is a label only, no combat rule reads it. Spec to unit stats: `GameData.hero_stats_from_spec`, not used in matches yet |
| T28 | Human hero uses `Male_Anim.glb` (in-place clips, blended, speed matched to move speed, 0.25 s stop delay against flicker on direction change, a stop finishes the current step) (UAL clips merged by `scripts/merge_glb_anims.py`): jog while moving, idle when still, faces move direction | DONE | `gdd/08-art-audio.md` | `scripts/test.sh` exit 0, 289 of 289 tests pass (26 new). `Punch_Cross` plays on each hero attack (core `Unit.last_target` added so the view can face the target). Render run: idle at start, `Jog_Fwd` after a D key press, model faces screen right. Headless run with D, reverse to A, release: stays on `Jog_Fwd` through the reversal, `Idle` only after release. A stop finishes the current step (half loop, at 2x speed) before it blends to idle: release to `Idle` clip 0.56 s before, 0.39 s after (headless). Not measured on a phone (14 MB skinned model, Galaxy A13 is the risk) |
| T29 | Hold Space to show an attack range ring around the hero (radius = `attack_range`, so ranged heroes get a bigger ring) | DONE | `gdd/07-controls-mobile.md` | `scripts/test.sh` exit 0, 295 of 295 tests pass (6 new). Render run: Space shows a white ring around the hero that follows it. Only one hero type exists (range 2.5), so the melee vs ranged size is proven by a test, not on screen |
| T30 | Respawn countdown on screen while the human hero is dead ("RESPAWN IN n", seconds rounded up) | DONE | `gdd/07-controls-mobile.md` | `scripts/test.sh` exit 0, 303 of 303 tests pass (5 new). Match run: hero killed, text went 10, 9 ... 1 once per second, gone at 10.0 s with the hero visible again. Screenshot checked. HUD only, core unchanged |
| T31 | `Death01` plays when the human hero dies, holds the last pose, corpse hides 1 s after the clip, respawn snaps the view to the spawn point | DONE | `gdd/08-art-audio.md` | `scripts/test.sh` exit 0, 312 of 312 tests pass (9 new). Match run: killed hero gives `Death01` at +0.01 s, hidden at +3.41 s, `Idle` and visible at +10.00 s. Bug found by test: the view slid from the death spot to the base on respawn, now fixed. The fall itself was not seen on screen (hero died behind the base block) |
| T32 | Enemy tower range ring near the hero (yellow, red while the tower targets the hero) and a bullet for each tower shot | DONE | `gdd/04-towers-base.md` | `scripts/test.sh` exit 0, 331 of 331 tests pass (19 new). Match run with the hero at 25 / 14 / 7 units from an enemy tower (range 10): ring hidden / yellow / red, one bullet in flight. Screenshot shows the red ring. The bullet itself was not in the screenshot (0.2 s flight). Also: `Unit.last_target` made read-only outside (AGENTS.md encapsulation) |
| T33 | Web build: `Web` export preset, local test in a browser | DONE | user request | `scripts/test.sh` exit 0, 331 of 331. Export: pck 12.5 MB, wasm 32 MB (unzipped). Browser run (Chromium, WebGL 2, single-thread): match starts, 120 FPS, no console errors. Key events: D held moves the hero (direction 1,0) and jogs, release gives direction 0,0 and idle, Space shows the ring. Tower ring and bullet seen in the browser. Touch stick not tested |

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

## Current task detail: T21
Scope (my reading of the request, tell me if wrong):
- `W A S D` (and arrow keys) move the hero. Screen up is away from the camera.
- `1 2 3` are skill keys. Skills are not specified (T17), so the keys are wired and only log a message for now.
- Left click on an enemy attacks it: the hero walks into range, then hits it. Moving with the keys or the stick cancels it. Left click on empty ground does nothing.
- Commands become a small class family (`Command` base, `MoveCommand`, `AttackCommand`).

Criteria:
- Given a key press, When it is W/A/S/D, Then the move direction matches the camera view (W = away from the camera).
- Given an enemy under the mouse, When the player clicks, Then the hero gets an attack order for it.
- Given an attack order on a target out of range, When the sim ticks, Then the hero walks toward it, and attacks when in range.
- Given an attack order, When the target dies, Then the order ends and the hero auto-attacks again.
- Given an attack order, When the player moves with a key or the stick, Then the order is cancelled.
- Given a click, When the ground point is found, Then it matches the point under the cursor in the isometric view.
