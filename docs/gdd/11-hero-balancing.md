# 11 Hero balancing (M2)

Finds heroes that win too much or too little and moves their stats a small, bounded step. Core only. It reads match results and does not run matches itself.
Research and reasons: `09-hero-research.md` section 4. Tune the numbers in `src/core/data/balance_data.gd`.

Code: `BalanceRecord` (`src/core/entities/`), `BalanceData` (`src/core/data/`), `BalanceRules` and `HeroBalancer` (`src/core/systems/`).

## Inputs
One `BalanceRecord` per hero for a batch of matches: the spec, games played, wins, bans, and the number of matches in the batch.
`HeroBalancer.balance(specs, evaluate)` takes the specs and a function that plays the batch and returns one record per spec. Tests pass a fake. A real one needs heroes in the sim (not built).

## Algorithm
1. **Shrink the win rate.** `(wins + 0.5 * K) / (games + K)`, K = 400. A small sample stays near 50%.
2. **Classify.** Compare heroes of the same role. A level is high or low when it is more than 0.3 sigma from the centre.
   - Win rate: centre is 50%. Pick rate and ban rate: centre is the role mean.
   - Win rate above 56% is an emergency, whatever the other signals say.
3. **Pick a verdict.**

| Win rate | Pick / ban | Verdict | Step |
|---|---|---|---|
| Above 56% | any | Emergency | -5% |
| High | High pick | Nerf | `-0.5 * error`, at most 5% |
| High | Not high pick | Watch | none |
| Low | Not low pick | Buff | `-0.5 * error`, at most 5% |
| Low | Low pick | Buff if power is under budget, else keep | as Buff |
| Mid | High ban | Light nerf | -2.5% |
| Mid | other | Keep | none |

   `error` is the shrunk win rate minus 50%.
4. **Apply the step.** Each stat above its free base is multiplied by `1 + step * role share`. Then, if power is outside the budget ±5%, all stats scale back to the nearest edge. Buffs therefore cannot raise power more than 5% above the budget, and nerfs cannot lower it more than 5% below.
5. **Stop.** Every hero within 3 points of 50%, and every role mean within 1 point of 50%. Or after 20 rounds (log a warning).
6. **Damage mix.** A team that deals more than 80% of one damage type is flagged. The caller counts such matches apart, so they do not distort hero win rates.

### Limits
- A hero whose strength comes from one stat cannot be fully fixed by this loop: power stays within ±5% of the budget, so the loop shifts the shape of the hero and no more. A bigger gap needs a redesign of the spec or a new seed.
- Bots play poorly, so win rates measure bot strength. Use the loop as a smoke test for broken heroes. Real balance needs human match data (backend, later).
- The step uses the role template shares (with specialty tilt), not the jittered shares of one hero.

## Acceptance criteria
Each line maps to a test in `tests/unit/test_balance_rules.gd` or `test_hero_balancer.gd`.
- Given 12 wins in 20 games, When the win rate is shrunk with K = 400, Then it is 212 / 420 (about 50.5%). With no games it is 50%.
- Given a win-rate error, When the step is computed, Then it is `-0.5 * error`, capped at ±5%.
- Given four neutral heroes of one role, When verdicts run, Then every verdict is Keep.
- Given a hero with a high win rate and a high pick rate, Then the verdict is Nerf.
- Given a hero with a high win rate and a normal pick rate, Then the verdict is Watch.
- Given a hero above 56% shrunk win rate, Then the verdict is Emergency.
- Given a hero with a low win rate and a normal pick rate, Then the verdict is Buff.
- Given a hero with a low win rate and a low pick rate, Then it is Keep at budget power and Buff under budget power.
- Given a hero with a normal win rate and a high ban rate, Then the verdict is Light nerf.
- Given a nerf step of 5%, When it is applied, Then no stat amount drops more than 5%, and power stays at or above 95% of the budget. The input spec is not changed.
- Given 20 buff steps in a row, When they are applied, Then power stays at or below 105% of the budget. 20 nerf steps keep it at or above 95%.
- Given a mixed hero, When a step is applied, Then the attack split stays 60 / 40.
- Given one round with one weak hero, Then only that hero's stats go up. Given an emergency hero, its HP goes down. A Watch hero and neutral heroes do not change.
- Given every hero near 50%, Then the set is balanced. Given one hero 5 points off, or a role mean 2 points off, Then it is not.
- Given a balanced set, When `balance` runs, Then it evaluates once and returns the same specs.
- Given a hero that never improves, When `balance` runs, Then it stops after 20 rounds and logs one warning.
- Given an evaluator that returns the wrong number of records, When `balance` runs, Then it logs one error and returns the specs unchanged.
- Given a team with 81% physical damage, Then it is lopsided. At exactly 80%, or with no damage, it is not.

## Open questions
- Heroes are not in the sim as generated specs yet, so no real evaluator exists. Next task: spawn bot matches from `HeroSpec` and count wins, picks and bans.
- Skill levels: the emergency line needs win rate "at all skill levels". Bots have one level, so we use one line.
