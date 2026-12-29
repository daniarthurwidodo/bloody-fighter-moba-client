# 08 Art and Audio

## M1 (placeholder)
- Primitive meshes: capsule minion, box tower, large box base.
- Team colors: BLUE and RED materials. Colors must differ for color-blind players (also use a shape or marker).
- Health bars above units.
- No audio.

## Budget (starting values, tunable)
- Minimum 60 FPS on a mid phone. The emulator has a software GPU and runs slower (18 to 26 FPS measured), so it only checks that nothing crashes.
- The sim gets at most 60% of a 60 FPS frame, spread over up to 5 catch-up ticks. A test guards this.
- Keep draw calls low. Use `MultiMesh` for minions if needed.

## Acceptance criteria
- Given a match, When it renders, Then BLUE and RED units are told apart without color alone.
- Given a unit, When its HP changes, Then its health bar shows the new ratio.
- Given the match scene on a mid phone, When it runs 60 seconds, Then the on-screen FPS stays at 60 or more.
- Given a full match sim, When it ticks, Then the average tick cost fits the 60 FPS frame budget (test).
