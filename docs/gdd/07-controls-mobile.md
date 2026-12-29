# 07 Controls and Camera (Mobile)

## Camera
- Fixed top-down angle, like Wild Rift. Follows the player hero (M2). In M1 it follows a free pan.
- No player rotation of the camera.

## Touch controls
| Input | Action |
|---|---|
| Left thumb, virtual joystick | Move hero |
| Right thumb, attack button | Basic attack |
| Right thumb, 3 skill buttons | Skills (M2) |
| Two-finger or edge drag | Pan camera (M1 only) |

## Rules
- UI sits in safe areas. Buttons are at least 48 dp.
- Landscape only.
- Input produces commands. Input never changes sim state.

## Acceptance criteria
- Given a touch on the joystick, When the finger moves, Then the move command direction matches the drag direction.
- Given the joystick is released, When the sim ticks, Then the hero stops.
- Given a phone in landscape, When the match scene loads, Then all buttons are inside the safe area.
