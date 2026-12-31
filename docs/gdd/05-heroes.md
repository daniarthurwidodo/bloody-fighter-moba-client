# 05 Heroes (M2)

Values are **draft defaults**, chosen to unblock the build. All are tunable in `src/core/data/game_data.gd`.

## Plan
- 5 heroes per team. 1 human on BLUE, 9 bots.
- One hero class to start: melee fighter. Add roles later.
- Heroes attack on their own (auto-attack) when an enemy is in range, like minions. The player moves the hero.
- 3 skills with cooldowns: see task T17 (not specified yet).
- Level and gold: out of scope until asked.
- Generated heroes (role, lane, specialties, damage type): see `10-hero-generator.md`. Balancing by match results: see `11-hero-balancing.md`. Neither is wired into matches yet.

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

## Attack type and damage type (T27)
- **Attack type** is melee or ranged. It follows the attack range: 3.5 or more is ranged (`GameData.RANGED_MIN_RANGE`). Melee minion and the draft hero are melee. Ranged minion and towers are ranged. It is a label for now: no combat rule reads it yet.
- **Damage type** is physical, magic or mixed. Every unit has `damage_type`, `physical_defense` and `magic_defense`. Default is physical damage and 0 defense, so old fights do not change.
- **Hit damage:** a hit splits into a physical part and a magic part (mixed is 60 / 40). Each part is multiplied by `120 / (120 + defense)` of the matching defense, then added and rounded. A hit with damage deals at least 1. The 120 scale is a design number, not MLBB data. Code: `DamageRules`.
- A hero can be built from a generated spec with `GameData.hero_stats_from_spec(spec)`. Matches still use the draft fighter until a roster is chosen.

## Acceptance criteria
- Given a hero that dies, When the sim ticks, Then the hero is still in the sim and its HP is 0.
- Given a dead hero, When enemies are in range, Then the hero does not attack and cannot be attacked.
- Given a hero that died, When its respawn ticks pass, Then it returns at its base position with full HP.
- Given a hero that has not waited the full respawn time, When the sim ticks, Then it is still dead.
- Given a tower and an enemy hero in range and no minion in range, When the tower cooldown ends, Then the hero loses tower damage HP.
- Given a hero, When the unit is checked, Then it is not a structure.
- Given a unit with attack range below 3.5, Then its attack type is melee. At 3.5 or more it is ranged.
- Given a physical hit and a target with physical defense 120, Then the target loses half the damage. Magic defense does not change it.
- Given a magic hit and a target with physical defense, Then the target loses the full damage. Only magic defense cuts it.
- Given a mixed hit of 100 and a target with physical defense 120 and no magic defense, Then the target loses 70.
- Given a hit with damage and a very high defense, Then the target still loses at least 1.
- Given a unit with no defense, Then fights run as before (all earlier tests pass).
- Given a hero spec, When stats are built from it, Then HP, damage (physical plus magic), range, move speed, damage type and defense carry over, and the cooldown is `20 / attack speed` ticks, at least 1.
- Given a spec with no attack speed, When stats are built, Then it returns nothing and logs one error.
- Given any generated marksman or mage, Then it is ranged. Given any generated fighter, tank or assassin (no specialty), Then it is melee.

## Open questions
- Roster and skill list (T17).
- Respawn time formula (fixed for now).
