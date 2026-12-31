# 10 Hero generator (M2)

Makes a hero spec from a role, a lane, up to two specialties, a damage type and a seed. Core only. It is not wired to matches yet.
Research and reasons: `09-hero-research.md` sections 2 to 5. Numbers are **design estimates**, not MLBB data. Tune them in `src/core/data/hero_spec_data.gd`.

Code: `HeroSpec`, `HeroSpecRequest` (`src/core/entities/`), `HeroSpecData` (`src/core/data/`), `HeroSpecGenerator` (`src/core/systems/`).

## Inputs
| Input | Values |
|---|---|
| Role | Tank, Fighter, Assassin, Mage, Marksman, Support |
| Lane | EXP, Gold, Mid, Jungle, Roam |
| Specialties | 0 to 2 of: Burst, Damage, Poke, Chase, Crowd Control, Initiator, Guard, Regen, Push, Reap. Each role accepts only some. |
| Damage type | Physical, Magic, Mixed. Each role accepts only some. Default per role. |
| Seed | integer. Same request gives the same spec. |

## Output (`HeroSpec`, level 1)
HP, physical defense, magic defense, physical attack, magic power, attack speed (per second), attack range, move speed, utility. Attack type (melee or ranged) comes from the attack range (a score, real once skills exist, T17). Also the role, lane, specialties, damage type, the seed used and the power budget.

## Algorithm
1. **Check the request.** More than 2 specialties, a repeated specialty, a specialty the role does not accept, or a damage type the role does not accept: log an error and return no spec.
2. **Role shares.** Each role has 7 shares that sum to 1 (HP, defense, attack, attack speed, range, move speed, utility).
3. **Tilt.** Add the specialty rows. Each row sums to 0. Limit the total move per stat to ±0.15. Clamp at 0. Renormalise to 1.
4. **Jitter.** Move each share by up to ±25% of itself, using an RNG from the seed. Renormalise.
5. **Lane fit.** Cosine of the shares and the lane weights. Below 0.5: reject this seed.
6. **Convert.** `stat = base + share * budget / price`, limited to the stat maximum.
   - Budget is 1000. A mixed hero gets 900.
   - Attack goes to the damage type: physical, magic, or 60% / 40% for mixed.
   - Defense splits 50 / 50 between physical and magic.
7. **Check power.** `power = sum(price * (stat - base))`. It must be within ±5% of the budget. Otherwise reject this seed.
8. **Retry.** On a rejected seed try seed + 1, up to 10 tries. After that log an error and return no spec.

Effective HP per damage type: `HP * (120 + defense) / 120`.

### Not built yet
Growth curve and level, the EHP × DPS role band, the specialty checks, true damage, a 60 / 40 defense tilt. The spec can become unit stats (`GameData.hero_stats_from_spec`), but no match uses it yet.

## Acceptance criteria
Each line maps to a test in `tests/unit/test_hero_spec*.gd`.
- Given a role, lane and seed, When the generator runs twice, Then both specs are identical.
- Given two different seeds, When specs are built, Then the specs differ.
- Given any role with its usual lane and any of 20 seeds, When the spec is built, Then its power is within 5% of its budget.
- Given a spec, When the seed is read, Then it is the request seed plus 0 to 9.
- Given a lane that does not fit the role (Tank in Gold), When the generator runs, Then it returns no spec and logs one error.
- Given any role and any specialty, When the tilt is applied, Then the shares sum to 1 and none is below 0.
- Given a Tank with the Guard specialty, When the tilt is applied, Then the defense share is higher than without it.
- Given a specialty the role does not accept, three specialties, or a repeated specialty, When the generator runs, Then it returns no spec and logs one error.
- Given a damage type the role does not accept, When the generator runs, Then it returns no spec and logs one error.
- Given a magic hero, When the spec is built, Then it has magic power and no physical attack. A physical hero is the reverse.
- Given a mixed hero, When the spec is built, Then physical attack is 60% of the total attack.
- Given a mixed hero and a physical hero of the same role and seed, When specs are built, Then the mixed budget is 90% of the other.
- Given a spec, When defense is read, Then physical and magic defense are equal.
- Given a spec, When effective HP is computed, Then it is `HP * (120 + defense) / 120` for each damage type.
- Given the data tables, When they load, Then every role row sums to 1, every specialty row sums to 0, every lane row sums to 1, and every row has one entry per stat.

## Open questions
- Lanes: our map has one lane. Do we keep five lane slots? (`09-hero-research.md` section 6)
- Skill budget (T17). Skills carry much of a hero's power.
- Real base stats and items. They were not reachable. Replace the estimates when we have them.
