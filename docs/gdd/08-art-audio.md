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
- Given the human hero, When it renders, Then it shows the `Male_Anim.glb` model and not the placeholder body. Other units keep placeholders.
- Given the human hero is moving, When the view updates, Then the `Jog_Fwd` clip plays and the model faces the move direction.
- Given the human hero stops, When the view updates, Then the `Idle` clip plays.
- Given the human hero attacks while standing, When the attack lands, Then the `Punch_Cross` clip plays once, the model faces the target, and the clip is sped up to fit the attack cooldown.
- Given the human hero is jogging, When an attack lands, Then it keeps jogging (no punch).
- Given the human hero stops, When the current jog step ends, Then it blends to `Idle`. The step finishes at twice the jog speed.
- Given the human hero dies, When the view updates, Then the `Death01` clip plays once and holds its last pose. Moving and attacking do not change it.
- Given the death clip ended, When the linger time (1 s) passes, Then the corpse hides.
- Given the hero respawns, When the view updates, Then it shows at the spawn point with no slide, and plays `Idle`.
- Given a unit, When its HP changes, Then its health bar shows the new ratio.
- Given the match scene on a mid phone, When it runs 60 seconds, Then the on-screen FPS stays at 60 or more.
- Given a full match sim, When it ticks, Then the average tick cost fits the 60 FPS frame budget (test).
