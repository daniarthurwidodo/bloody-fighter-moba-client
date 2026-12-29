# 05 Heroes (M2)

Not in M1. This file is a stub.

## Plan
- 5 heroes per team. 1 human on BLUE, 9 bots.
- Start with one hero class (melee fighter). Add roles later.
- Stats like units, plus: 1 basic attack, 3 skills (cooldown based), respawn timer.
- Level and gold: out of scope until asked.

## Open questions
- Hero roster and skill list.
- Respawn time formula.

## Acceptance criteria (draft, finalize before M2)
- Given a hero with 0 HP, When respawn ticks pass, Then the hero returns at its base with full HP.
- Given a skill on cooldown, When the player casts it, Then the cast is rejected.
- Given a hero command, When the sim ticks, Then the sim applies it the same way for human and bot.
