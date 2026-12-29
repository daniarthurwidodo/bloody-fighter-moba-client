# 03 Units and Minions

## Unit stats
Every unit has: `team`, `position`, `max_hp`, `hp`, `attack_damage`, `attack_range`, `attack_cooldown_ticks`, `move_speed`.
Stat values live in `src/core/data/`. Starting values are tunable.

## Minion types (M1)
| Type | Role | Notes |
|---|---|---|
| Melee | Front line | Short range, more HP |
| Ranged | Back line | Longer range, less HP |

## Wave
- A wave = 3 melee + 1 ranged (starting value, tunable).
- First wave spawns at a set tick. Next waves spawn at a fixed interval.
- Minion walks along the lane to the next waypoint.
- Target priority: enemy minion in range, then enemy tower in range, then enemy base.
- A minion with an enemy in range stops and attacks.

## Acceptance criteria
- Given a wave spawn tick, When the sim reaches it, Then each team gets a wave at its base.
- Given a minion with no enemy in range, When the sim ticks, Then it moves toward the next waypoint by `move_speed`.
- Given a minion and an enemy minion in range, When the sim ticks, Then the minion does not move and attacks when its cooldown ends.
- Given a unit with `hp` at 0 or less, When cleanup runs, Then the unit is removed from the sim.
- Given an attack, When damage applies, Then `hp` goes down by `attack_damage` and never below 0.

## Speed table
Source: `src/core/data/game_data.gd`. The sim runs 20 ticks per second. The lane is 120 units long.

| Unit | Move speed (units/s) | Move per tick | Time to cross the lane | Attack interval | Damage per second |
|---|---|---|---|---|---|
| Hero | 9.0 | 0.45 | 13.3 s | 0.75 s (15 ticks) | 80 |
| Melee minion | 5.0 | 0.25 | 24.0 s | 1.00 s (20 ticks) | 20 |
| Ranged minion | 5.0 | 0.25 | 24.0 s | 1.25 s (25 ticks) | 20 |
| Tower | 0 | 0 | not applicable | 1.50 s (30 ticks) | 60 |
| Base | 0 | 0 | not applicable | no attack | 0 |

Hero attack range 2.5 units. Melee minion 2.0. Ranged minion 7.0. Tower 10.0.
