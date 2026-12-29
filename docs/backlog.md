# Backlog

Status: `[ ]` open, `[x]` done. Each task needs acceptance criteria from `docs/gdd/` before work starts.

## M0 Setup
- [x] 1. Docs, `AGENTS.md`, `MEMORY.md`, `README.md`, git init
- [ ] 2. Toolchain: Godot 4.8 (at `~/Desktop/godot-4.8`), export templates, AVD
- [x] 3. Scaffold Godot project, GUT, `scripts/test.sh`, smoke test

## M1 Lane, towers, minions, base
- [x] 4a. Sim tick and match state (`01-core-loop`)
- [ ] 4b. Unit, health, combat (`03-units-minions`)
- [ ] 4c. Towers and base rules (`04-towers-base`)
- [ ] 4d. Lane data and minion waves (`02-map-lane`, `03-units-minions`)
- [ ] 4e. Win check
- [ ] 5. Match scene: 3D lane, views, health bars, fixed camera (`08-art-audio`)
- [ ] 6. Android export and emulator run (`android.md`)

## M2 Heroes and bots
- [ ] 7a. Hero entity, respawn (`05-heroes`)
- [ ] 7b. Touch controls (`07-controls-mobile`)
- [ ] 7c. Bot FSM (`06-bots-ai`)
- [ ] 7d. Full 5v5 bot match test

## M3 Polish
- [ ] 8. Balance data, performance pass

## Later
- Backend (separate folder `../bloody-fighter-backend/`): run core on a server.
