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

- 2026-12-29: User approved auto-run of all tasks (T06 to T16) without a per-task ask. Still stop for: commits (user writes message), ambiguous criteria, `sudo`/destructive commands, installs outside the plan.
- 2026-12-29: Unit position is `Vector2` on the ground plane (x, z). Scenes map it to 3D.

## Environment
- Android SDK: `~/Library/Android/sdk` (`adb`, `emulator` present).
- JDK 17 installed.
- Godot 4.8.stable is at `~/Desktop/godot-4.8/Godot.app` (no admin rights, so no `/Applications`; binary: `Contents/MacOS/Godot`). Not on `PATH`. `brew install --cask godot` into `/Applications` needs `sudo`, so do not use it. Scripts use the `GODOT` env var, with this path as default.
- Apple Silicon: use an arm64 emulator image.
- AVD: `bfm-pixel` created 2026-12-29 (Pixel 6, Android 35 `google_apis` arm64-v8a, in `~/.android/avd/`). Not booted yet. Start: `$ANDROID_HOME/emulator/emulator -avd bfm-pixel`. Image installed with `cmdline-tools/23.0/bin/sdkmanager` (`cmdline-tools/latest` is the older 19.0). Needs `JAVA_HOME` = JDK 17. SDK also has platforms android-33 to 37, build-tools 30.0.3 to 37.0.0, NDK 27.1 and 28.2.
- Godot 4.8 editor settings fixed 2026-12-29 (backup of old file in the session scratch only): `java_sdk_path` = JDK 17, `debug_keystore` = `~/.android/debug.keystore`. Godot 4.8 export needs SDK `build-tools;36.1.0` and project setting `import_etc2_astc=true`.

- 2026-12-29: T01 to T11 done. `scripts/run-android.sh` exports, installs and launches on the emulator. T12 (heroes) is blocked until the hero spec is written.

- 2026-12-29: OOP rules added to `AGENTS.md`. Sim runs an injectable `SimSystem` pipeline (`SimPipeline`). Protection is one `ProtectionRule` class per kind. `Unit.hp` is read-only. New tick steps are new `SimSystem` classes.
- 2026-12-29: Hero defaults approved by user (HP 800, damage 60, range 2.5, cooldown 15, speed 6.5, respawn 200 ticks). Speed changed to 9.0 by user request on 2026-12-29. Heroes auto-attack. Skills are T17 (blocked on spec).

- 2026-12-29: T13 and T19 done (move stick `MoveStick`, `MoveCommand`, camera follow with sensitivity, FPS label). 60 FPS minimum is a target for real phones. The emulator cannot prove it. Godot 4.8 has a built-in `VirtualJoystick`, so do not use that class name.

## Open questions
- Hero roster and abilities (see `docs/gdd/05-heroes.md`).
- Free camera option: not planned.
- PC input (T21): `PcInput` sends signals, `Match` builds commands. `Command` base class with `MoveCommand` and `AttackCommand`. Headless test note: the headless window is 64x64, so mouse positions in `Input.parse_input_event` are scaled by the stretch factor. Compensate in scratch scripts.
- Reference image `docs/assets/image.png` (Mobile Legends): camera is perspective, not orthographic. Review and open decisions are in GDD 07.
- Warning check (2026-12-29): test.sh loads all src scripts with --debug and fails on WARNING. Silence an intended warning with @warning_ignore_start/_restore around the lines, not on the function.
- Phone: Galaxy A13 SM-A135F, serial RR8T606TD7K, Android 14, 32-bit only (armeabi-v7a), Mali-G52, 60 Hz. Export preset builds both ABIs. Idle scene 59-60 FPS (2026-12-29).
- 2026-12-31: Hero spec generator built from design-estimate tables (no MLBB base stats: wiki 402, list API has none). Core only, not wired to matches. See `docs/gdd/09-hero-research.md` section 5 "As built".
- 2026-12-31: Hero balancer built (core, injected evaluator). Specs: `docs/gdd/10-hero-generator.md`, `11-hero-balancing.md`. Win rate is centred on 50%, not the role mean. Power band ±5% caps how far balancing can move a hero. Shrinkage K=400 gives 50.5% for 12 of 20, not 50.9%.
- 2026-12-31: Combat has damage type (physical/magic/mixed) and physical/magic defense (`DamageRules`, factor 120/(120+def), min 1 per hit). Attack type is melee/ranged by range >= 3.5, a label only. Matches still use the draft fighter.
- 2026-01-02: Human hero uses `src/assets/characters/male/Male_Anim.glb` (Male + 43 in-place UAL clips, retargeted by `scripts/merge_glb_anims.py`). Raw sources are in `src/assets/source/` with a `.gdignore`, so Godot does not import or export them. Rebuild: `python3 -I scripts/merge_glb_anims.py src/assets/source/Male.glb src/assets/source/UAL1_Standard.glb src/assets/characters/male/Male_Anim.glb`. Do not merge from the `_RM` file: its jog moves the root and the loop snaps back. Godot strips `_Loop` from clip names on import: use `Idle`, `Jog_Fwd`. Bots and other units keep placeholder bodies. Phone FPS with the model is not measured.
- 2026-01-02: Hero attack anim is `Punch_Cross`, played when `Unit.cooldown_ticks_left` rises (view only). A running hero keeps jogging and does not punch. Stop delay = view lag + 0.1 s hold + rest of the jog step at 2x speed.
- 2026-01-02: Hold Space to show the hero range ring, release to hide (`UnitView.set_range_visible`, radius = `stats.attack_range`). Heroes already auto-attack any enemy in range (`CombatSystem` + `TargetSelector`), moving or not.
- 2026-01-02: Death shows "RESPAWN IN n" (`MatchHud.show_respawn`, reads `respawn_ticks_left`, hero respawn is 200 ticks = 10 s). No death animation yet: the hero view just hides.
- 2026-01-02: Hero death plays `Death01` (2.4 s), corpse shows 1 s more (`UnitView.CORPSE_LINGER_SECONDS`). Views without a model still hide at once. On respawn the view snaps to spawn (core moves the unit instantly).
- 2026-01-02: Tower view: `TowerWarning` (ring near = range + 6, red when `last_target` is the hero) and `Projectile` (picture only, speed 40). `UnitView` sends `attack_fired(target)` on a cooldown rise. `Unit.last_target` is read-only outside.
- 2026-01-02: Web export works (preset `Web` in `export_presets.cfg`, single-thread, Compatibility). Build: `Godot --headless --path . --export-debug Web build/web/index.html`. Serve: `python3 -I -m http.server 8060 --bind 127.0.0.1 --directory build/web`, open `http://127.0.0.1:8060/index.html`. No COOP/COEP headers needed.
