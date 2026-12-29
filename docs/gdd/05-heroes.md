# 05 Heroes (M2)

Values are **draft defaults**, chosen to unblock the build. All are tunable in `src/core/data/game_data.gd`.

## Plan
- 5 heroes per team. 1 human on BLUE, 9 bots.
- One hero class to start: melee fighter. Add roles later.
- Heroes attack on their own (auto-attack) when an enemy is in range, like minions. The player moves the hero.
- 3 skills with cooldowns: see task T17 (not specified yet).
- Level and gold: out of scope until asked.

## Draft stats (melee fighter)
| Stat | Value |
|---|---|
| HP | 800 |
| Attack damage | 60 |
| Attack range | 2.5 |
| Attack cooldown | 15 ticks |
| Move speed | 9.0 units per second |
| Respawn time | 200 ticks (10 s), fixed |

## Rules
- A hero is not removed from the sim when it dies. It waits, then comes back.
- A dead hero cannot be attacked and does nothing.
- On respawn the hero stands at its team base with full HP and no cooldown.
- Target priority for every attacker: enemy minion, then tower, then base, then hero (draft). Towers can hit heroes, but only when no minion is in range.

## Acceptance criteria
- Given a hero that dies, When the sim ticks, Then the hero is still in the sim and its HP is 0.
- Given a dead hero, When enemies are in range, Then the hero does not attack and cannot be attacked.
- Given a hero that died, When its respawn ticks pass, Then it returns at its base position with full HP.
- Given a hero that has not waited the full respawn time, When the sim ticks, Then it is still dead.
- Given a tower and an enemy hero in range and no minion in range, When the tower cooldown ends, Then the hero loses tower damage HP.
- Given a hero, When the unit is checked, Then it is not a structure.

## Open questions
- Roster and skill list (T17).
- Respawn time formula (fixed for now).
