# 08 Art and Audio

## M1 (placeholder)
- Primitive meshes: capsule minion, box tower, large box base.
- Team colors: BLUE and RED materials. Colors must differ for color-blind players (also use a shape or marker).
- Health bars above units.
- No audio.

## Budget (starting values, tunable)
- Target 30 FPS minimum on the emulator, 60 FPS on a mid phone.
- Keep draw calls low. Use `MultiMesh` for minions if needed.

## Acceptance criteria
- Given a match, When it renders, Then BLUE and RED units are told apart without color alone.
- Given a unit, When its HP changes, Then its health bar shows the new ratio.
- Given the match scene on the emulator, When it runs 60 seconds, Then average FPS is 30 or more.
