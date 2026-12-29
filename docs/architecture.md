# Architecture

## Goal
Split game logic (core) from drawing and input (scenes). Core runs headless and can move to a server later.

## Layers
```
Input (touch) ──> Command ──> Sim (core) ──> State ──> Scene views (draw)
                                ^
                          Bot AI (core)
```
- **Core** (`src/core/`): `RefCounted` classes only. Fixed-step `Sim.tick()`. Seeded random.
- **Scenes** (`src/scenes/`): read `Sim` state each frame and update nodes. Send `Command` objects. Never change state directly.

## Core folders
| Folder | Content |
|---|---|
| `src/core/sim/` | `Sim`, tick order, match state, commands |
| `src/core/entities/` | `Unit`, `Minion`, `Tower`, `Base`, `Team` |
| `src/core/systems/` | spawn, move, combat, cleanup, win check |
| `src/core/ai/` | minion lane AI, hero bot FSM (M2) |
| `src/core/data/` | stat resources and constants (no magic numbers) |
| `src/core/log/` | `Log`: levels, tags, injectable sink |

## Scene folders
| Folder | Content |
|---|---|
| `src/scenes/match/` | `Match.tscn`: owns the `Sim`, runs the tick from `_physics_process` |
| `src/scenes/units/` | views for minion, tower, base (bind to a core entity) |
| `src/scenes/ui/` | HUD, joystick, buttons |
| `src/scenes/camera/` | fixed top-down rig |

## Rules
- Entity views hold a reference to one core entity. They do not own game state.
- Interpolate view position between ticks for smooth motion.
- Tick order is fixed: spawn, ai, move, combat, cleanup, win check.
- No `randf()`. Use the sim's seeded generator.
