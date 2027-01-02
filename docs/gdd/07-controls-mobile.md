# 07 Controls and Camera (Mobile)

## Camera
- Fixed isometric view, like Mobile Legends: orthographic, turned 45 degrees (the lane runs diagonally), tilted down 50 degrees. Follows the player hero (no drag pan from M2).
- Because the view is turned, stick and key directions are rotated by the camera yaw (screen up = away from the camera).
- No player rotation of the camera.
- Follow is smooth and does not depend on frame rate. Sensitivity (how fast it catches up) goes from 0.25 to 2.0, default 1.0.

## Touch controls
| Input | Action |
|---|---|
| Left thumb, virtual joystick | Move hero |
| (none) | Basic attack is automatic (heroes auto-attack in range) |
| Right thumb, 3 skill buttons | Skills (M2) |
| (none) | Camera follows the hero |

## Rules
- UI sits in safe areas. Buttons are at least 48 dp.
- Landscape only.
- Input produces commands. Input never changes sim state.

## Acceptance criteria
- Given a touch on the joystick, When the finger moves, Then the move command direction matches the drag direction.
- Given the joystick is released, When the sim ticks, Then the hero stops.
- Given a phone in landscape, When the match scene loads, Then all buttons are inside the safe area.

## PC controls (T21, done)
- `W A S D` or arrows move. Screen up is away from the camera.
- Left click on an enemy gives an attack order. The hero walks into range and hits only that target. Moving cancels it. A click on empty ground does nothing.
- Hold `Space` to show a ring on the ground around the hero. The ring hides when the key is released. The ring radius is the hero's attack range, so a long-range hero gets a bigger ring than a melee hero.
- `1 2 3` are skill keys. They only log a message until skills exist (T17).

## Reference review: `docs/assets/image.png` (Mobile Legends screenshot)

### Camera
| Item | Reference | Now | Gap |
|---|---|---|---|
| Projection | Perspective, small field of view (far things are a little smaller) | Orthographic | Change to perspective |
| Pitch | About 55 to 60 degrees down | 50 degrees | Small change |
| Yaw | Map is built on the diagonal (bases bottom-left and top-right on the minimap) | 45 degrees, lane on the diagonal | Same look. Keep. |
| Zoom | Hero is about 15% of screen height | Hero is about 5% (view height 32 units) | Zoom in about 3 times (view height about 11 units) |
| Follow | Hero near the center, slightly low | Same | OK |

### HUD
| Item | Reference | Now | Gap |
|---|---|---|---|
| Minimap | Top-left, about 21% of width | none | Build |
| Score and timer | Top-center: blue kills, time, red kills | Time at top-left | Move, add kills |
| KDA, gold | Top-right | none | Build (needs kill and gold data in core) |
| FPS, ping | Next to minimap | FPS only | Move |
| Move stick | Bottom-left, about 32% of screen height | 25% | Enlarge a little |
| Attack button | Big button bottom-right | none: hero auto-attacks | Decision needed |
| Skill buttons | 3 skills in an arc around the attack button, plus 2 spells | none | Wait for T17 |
| Hero frame | Level badge, name, HP bar (green ally, red enemy), mana bar | Plain HP bar, color by team | Level and mana are not in core |

### Decisions needed before T22 and T23
1. Camera: switch to perspective (yaw 45 kept) and zoom in? Default: yes.
2. Attack button: add one, as in the reference, or keep auto-attack? Default: add it, with tap-to-target.
3. HUD scope: layout only (score, timer, minimap, buttons) first, and add level, mana, KDA, gold later with their core data? Default: yes.

### Acceptance criteria: attack range ring (T29)
- Given the match, When the player holds Space, Then a ring with the radius of the hero's attack range shows around the hero.
- Given the ring is shown, When the player releases Space, Then it hides. Without the key the ring is never shown. Key repeat does not flicker it.
- Given two heroes with different attack ranges, When both show the ring, Then the longer range gives the bigger ring.
- Given the hero moves, When the ring is shown, Then it follows the hero.

### Acceptance criteria: respawn timer (T30)
- Given the human hero is alive, When the HUD updates, Then no respawn text shows.
- Given the human hero dies, When the HUD updates, Then "RESPAWN IN n" shows, where n is the seconds left, rounded up.
- Given the hero is dead, When the sim ticks, Then n counts down once per second.
- Given the hero respawns, When the HUD updates, Then the text is gone.
