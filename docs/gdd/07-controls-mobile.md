# 07 Controls and Camera (Mobile)

## Camera
- Fixed top-down angle, like Wild Rift. Follows the player hero (no drag pan from M2).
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
