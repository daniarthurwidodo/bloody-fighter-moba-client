# 09 Hero research, balance and spec algorithms (T24)

Design only. No game code changes. Numbers marked **[unverified]** came from search snippets of community wikis. Check them in the game client before you use them in `game_data.gd`.

## 1. What the research could and could not reach
| Source | Result |
|---|---|
| mobilelegends.com `/hero` | Works in a browser. Lists ~130 heroes, filter by 6 roles. |
| mobilelegends.com `/hero/detail?heroid=N` | Per hero: role (1 or 2), **win rate, pick rate, ban rate**, skill text, counters, guides. **No numeric base stats. No item shop.** |
| Site list API (the request you pasted, run from the shell; the browser pane blocked it) | **All 134 heroes**: id, name, role(s), recommended lane(s). Fields asked: id, name, role, lane, icon only. Saved with the scraped rates in [docs/data/mlbb-heroes.csv](../data/mlbb-heroes.csv). |
| Hero pages, scraped one by one | Win, pick and ban rate for all 134 heroes (merged into the same CSV). |
| mobile-legends.fandom.com (Module:Hero/data, item pages) | **HTTP 402 on every fetch.** Not used. No workaround tried. |
| Web search snippets | Gave a few base stats, item prices and the role/lane conventions below. |

So the full hero stat table and full item table are **not** in this doc. Section 3 holds what was found. To fill the gap: read the in-game hero and shop screens, or paste the wiki tables.

## 2. Roles and lanes
Six roles on the official site: Tank, Fighter, Assassin, Mage, Marksman, Support. A hero has one or two roles (primary first, for example Yi Sun-shin: Assassin/Marksman; Lolita: Support/Tank).

Lane conventions (guides, not rules; the meta moves them):
| Lane / slot | Usual roles | Why the role fits | Stat that matters most |
|---|---|---|---|
| EXP lane (top or bottom, solo) | Fighter, Tank | Wins 1v1, takes XP, survives pressure | HP, defense, sustain |
| Gold lane (duo, with roamer) | Marksman | Needs gold for sustained physical damage | Attack damage, attack speed, range |
| Mid lane | Mage | Wave clear, rotates fast to help lanes | Magic power, range, cooldown |
| Jungle | Assassin, Fighter | Kills camps, ganks all three lanes | Burst, move speed |
| Roam | Tank, Support | Moves between lanes, starts fights, protects carry | CC, HP, utility |

A balanced draft: one front line (Tank or Fighter), one magic source (Mage), one sustained physical carry (Marksman), one jungler, one roamer.

### 2b. Measured on all 134 heroes (official list, primary role vs recommended lane)
| Primary role | Heroes | Exp | Gold | Mid | Jungle | Roam | Mean win % | Mean ban % |
|---|---|---|---|---|---|---|---|---|
| Fighter | 36 | 33 | 0 | 0 | 15 | 5 | 50.22 | 3.82 |
| Mage | 26 | 0 | 1 | 25 | 0 | 0 | 49.76 | 2.98 |
| Assassin | 20 | 2 | 0 | 3 | 18 | 3 | 49.28 | 8.27 |
| Marksman | 20 | 0 | 20 | 1 | 1 | 0 | 50.46 | 3.32 |
| Tank | 19 | 7 | 0 | 0 | 3 | 13 | 49.87 | 6.33 |
| Support | 13 | 0 | 0 | 1 | 0 | 13 | 52.28 | 13.75 |

(A hero with two lanes counts once in each lane column, so rows can sum above the hero count.)

What the data says, and it changes the design:
- **The role-to-lane convention holds, but it is not strict.** Mage is mid (25 of 26). Marksman is gold (20 of 20). Support is roam (13 of 13). Fighter is exp or jungle. Assassin is jungle (18 of 20). Tank is roam (13) or exp (7). Lane fit should be a **soft score**, not a hard rule.
- 104 heroes have one recommended lane, 30 have two. 35 heroes have two roles.
- Win rate over all heroes: mean 50.18%, standard deviation 2.78 points. So a 3-point band is about 1 sigma, and the paper's rule (mean ± 0.3 sigma) is about ±0.8 points. Use the measured sigma as the target for our balance loop, not a number I picked.
- Support wins most (52.3%) and is banned most (13.8%). Assassins have the lowest win rate (49.3%) and the second highest ban rate (8.3%): feared, not strong.
- Most banned: Hirara 63.5%, Belerick 50.1%, Estes 46.2%, Sun 44.7%, Marcel 40.9%. Highest win rate: Argus 58.3%, Khufra 56.3%, Bruno 56.0%. Lowest: Granger 43.2%, Fanny 43.2%, Franco 43.8%.
- Caveat: one snapshot (taken on the date of this session), unknown rank filter, and no sample size per hero.

**What this means for our game:** role is a set of stat *shapes* plus a lane *fit score*. See section 5 (role templates) and section 6 (lane fit).

Sources: [Hero roles (wiki)](https://mobile-legends.fandom.com/wiki/Hero_roles), [All roles explained](https://gamersdecide.com/articles/mobile-legends-all-roles-explained-and-how-to-play-each-role), [Hero roles in 2025](https://bo3.gg/mlbb/articles/hero-roles-in-mlbb-impact-on-gameplay-in-2025), [IDN Times (id)](https://www.idntimes.com/tech/games/penjelasan-5-role-di-mobile-legends-untuk-pemula-pahami-yuk-01-w8826-61q7wt).

## 3. Attributes, heroes, items found
### Attributes (names used by the game)
HP, mana/energy, physical attack, magic power, physical defense, magic defense, attack speed, movement speed, HP regen, mana regen, crit chance, lifesteal, cooldown reduction. Skill text scales with *hero level* and *total magic power* (example from the official Dori page: `215 (+15*Hero Level) (+1.1 Total Magic Power)`).

### Hero base stats **[unverified]**
| Hero | Role | HP L1 → L15 | Phys. attack L1 → L15 | Move speed | HP per level | Atk per level |
|---|---|---|---|---|---|---|
| Hanabi | Marksman | 2260 → 4052 | 111 → 251 | 245 | 128 | 10.0 |
| Minsitthar | Fighter | 2698 → 5470 | 121 → 250 | 260 | 198 | 9.2 |

Move speed range over all heroes: 240 to 270. Most assassins and roamers: 260. Most marksmen: 240 to 250.

### Items **[unverified]**
| Item | Stats | Gold | Gold per stat point |
|---|---|---|---|
| Dagger | +15 physical attack | 250 | 16.67 |
| Magic Wand | +45 magic power | 820 | 18.22 |
| Blade of Despair | +160 physical attack, +5% move speed, passive | 3010 | 18.81 (stats only) |
| Golden Staff | +55 physical attack, +15% attack speed | n/a | n/a |
| War Axe | +35 attack, +400 HP, +10% CDR, +8% lifesteal | n/a | n/a |
| Winter Truncheon | +60 magic power, +45 armor, freeze passive | n/a | n/a |

Rule from the wiki: the basic item sets the price of a stat (1 physical attack = 16.67 gold). Upgraded items cost about 10% more per stat point and pay for it with a passive.

### Live rates from mobilelegends.com (9 heroes sampled, ids 1, 5, 10, 15, 20, 30, 40, 50, 134)
| Hero | Role | Win % | Pick % | Ban % |
|---|---|---|---|---|
| Lolita | Support/Tank | 55.86 | 0.07 | 0.18 |
| Zhask | Mage | 52.36 | 0.32 | 0.32 |
| Karrie | Marksman | 50.65 | 0.81 | 1.32 |
| Yi Sun-shin | Assassin/Marksman | 50.61 | 1.12 | 2.10 |
| Eudora | Mage | 49.96 | 1.66 | 25.10 |
| Miya | Marksman | 48.96 | 2.10 | 2.40 |
| Dori | Mage | 48.67 | 0.65 | 26.93 |
| Nana | Mage | 46.81 | 1.42 | 2.27 |
| Franco | Tank | 43.84 | 1.17 | 3.45 |

Three lessons from these nine rows, all used in section 4:
1. Win rate alone lies. Lolita: 55.9% on a 0.07% pick rate is a small, self-selected sample.
2. Ban rate is a power signal that win rate hides. Dori and Eudora win about 49 to 50% but get banned in 1 of 4 games. Players fear them.
3. A low win rate with a normal pick rate (Franco 43.8%) is a clear buff candidate.

The charts for these numbers were drawn in the session (win rate bars, ban rate bars, gold per stat bars).

## 4. Algorithm A: hero balancing
**Built (T26).** The build spec is `11-hero-balancing.md`. It differs from the steps below: win rate is centred on 50% (not the role mean), the stat step scales back only when power leaves the ±5% band, and the loop takes match results from an injected evaluator.

Goal: one loop that finds heroes that are too strong or too weak, and moves their stats a small, safe step. Runs on our deterministic sim (same seed, same result).

### Step 1. Power score (static, cheap)
Each stat has a gold value `w_s` (from the basic items: 1 attack = 16.67 gold, and so on for our items).
```
power(hero, level) = sum over stats s of ( stat_s(level) * w_s )
```
Rule: `power` must be within ±5% of `budget(role, level)`. This catches a broken spec before any match runs.

### Step 2. Measured strength (dynamic)
Run N seeded bot matches with random drafts. For each hero h record games `n`, wins, picks, bans.

Shrink the win rate so a tiny sample cannot move it (Bayesian shrinkage, prior = 50%):
```
wr_shrunk = (wins + 0.5 * K) / (n + K)          K = 400  (Counterwatch value; tune for our sim)
```
Example: 60% over 20 games (12 wins) becomes 212 / 420, about 50.5%. (An earlier draft said 50.9%, which needs K = 200.)

### Step 3. Classify with three signals
Use control limits, not fixed numbers: `mean ± 0.3 * sigma` over all heroes of the same role (from the academic scheme).

| Win rate | Pick/ban | Verdict |
|---|---|---|
| High | High pick | **Nerf** |
| High | Low pick | Watch only (Riot rule: low pick rate softens the response) |
| Mid | High ban | **Nerf lightly** or rework the feel (Dori, Eudora case) |
| Low | Normal pick | **Buff** (Franco case) |
| Low | Low pick | Buff only if the power score is below budget |
| Any | Win rate above 56% for all skill levels | Emergency fix (Riot hotfix line) |

### Step 4. Move the stats (small, bounded)
```
error   = wr_shrunk - 0.5
step    = clamp(-ETA * error, -MAX_STEP, +MAX_STEP)       ETA about 0.5, MAX_STEP = 0.05
for each stat s in hero.role_profile:
    stat_s *= 1 + step * share_s          # share_s from the role template, sum = 1
re-check power(hero) within ±5% of budget; if not, scale all stats back to budget
```
Why scale back: it keeps the budget rule true, so buffs cannot drift upward forever (no power creep).

### Step 5. Stop rule
Repeat steps 2 to 4 until every hero has `|wr_shrunk - 0.5| < 0.03` and no role has mean win rate outside ±1%, or after 20 rounds. Log each round with `Log.info("balance", ...)`.

### Step 6. Team damage mix (draft check)
Damage type is a team-level balance lever, because one enemy defense stack counters a one-type team. For every bot draft, compute `physical_share = physical_damage / total_damage`. If a team is above 80% of one type, flag it, and count the match in a separate bucket so it does not distort the hero win rates.

### Our sim limits (be honest about them)
Bots play poorly; their win rates measure *bot* strength. Treat the loop as a smoke test for broken heroes. Real balance needs human match data (backend, later).

## 5. Algorithm B: build our own hero spec
**Built (T25).** The build spec is `10-hero-generator.md`. See "As built" below for the differences.

Goal: make a new hero from a role, a lane and a seed, and get a valid spec every time. Pure function, no `randf()` without the sim seed.

### Inputs
`role` (one of 6), `lane` (one of 5 slots), `specialties` (0 to 2), `damage_type`, `seed`, `level` range.

### Role templates (stat shape, shares sum to 1)
Design inference from the role descriptions in section 2, not measured data. Tune with the first matches.
| Role | HP | Defense | Attack | Attack speed | Range | Move speed | Utility |
|---|---|---|---|---|---|---|---|
| Tank | 0.30 | 0.25 | 0.05 | 0.05 | 0.05 | 0.10 | 0.20 |
| Fighter | 0.22 | 0.15 | 0.25 | 0.10 | 0.05 | 0.13 | 0.10 |
| Assassin | 0.12 | 0.05 | 0.33 | 0.10 | 0.05 | 0.25 | 0.10 |
| Mage | 0.10 | 0.05 | 0.35 (magic) | 0.05 | 0.20 | 0.10 | 0.15 |
| Marksman | 0.10 | 0.05 | 0.30 | 0.30 | 0.15 | 0.05 | 0.05 |
| Support | 0.20 | 0.15 | 0.05 | 0.05 | 0.10 | 0.15 | 0.30 |

### Specialties
A specialty is a short tag for what a hero is good at. A hero has up to 2. The role sets the base shape, the specialty **tilts** it: add the delta to the role share, clamp each share at 0, then renormalise to sum 1. Cap each delta sum at ±0.15 per stat.

Ten specialties appear on heroes in tier-list sources (for example Estes: Regen and Guard; Selena: Initiator and Reap; Hanzo: Poke and Burst; Masha: Push and Damage). Only Regen has a source definition ("restores health of allies, or the hero itself"). The meanings and every delta below are **our design**, not MLBB data. **[unverified]** Charge, Finisher, Magic Damage and Support also appear in some lists; I did not confirm them, so they are left out. Support is a role, and "magic damage" is a damage type (next section).

| Specialty | Meaning (our design) | HP | Def | Atk | Atk speed | Range | Move speed | Utility |
|---|---|---|---|---|---|---|---|---|
| Burst | Big damage in a short time | -0.05 | -0.05 | +0.10 | 0 | 0 | 0 | 0 |
| Damage | Steady damage over a long fight | 0 | -0.05 | +0.05 | +0.05 | 0 | 0 | -0.05 |
| Poke | Hits from far away before the fight | -0.05 | 0 | 0 | 0 | +0.10 | -0.05 | 0 |
| Chase | Closes the gap, finishes runners | 0 | -0.05 | 0 | 0 | 0 | +0.10 | -0.05 |
| Crowd Control | Stuns, slows, roots | 0 | 0 | -0.05 | -0.05 | 0 | 0 | +0.10 |
| Initiator | Starts the fight and takes the first hits | +0.05 | +0.05 | -0.10 | -0.05 | 0 | 0 | +0.05 |
| Guard | Protects allies, soaks damage | +0.05 | +0.10 | -0.10 | -0.05 | 0 | 0 | 0 |
| Regen | Heals allies or self | +0.05 | 0 | -0.10 | 0 | -0.05 | 0 | +0.10 |
| Push | Clears waves, takes towers | -0.05 | 0 | 0 | +0.05 | +0.05 | 0 | -0.05 |
| Reap | Kills weak targets, resets on kills | -0.05 | -0.05 | +0.05 | 0 | 0 | +0.05 | 0 |

Rules:
- Each row sums to 0, so a specialty moves power between stats and never adds it.
- Roles accept only fitting specialties (a table, for example Tank: Guard, Initiator, Crowd Control, Regen; Marksman: Damage, Push, Poke). A mismatch is rejected.
- Skills carry the real behaviour of a specialty (T17). Until skills exist, the tilt is only a stat shape.

### Damage type
MLBB has three damage types (wiki and guides):
| Type | Reduced by | Notes |
|---|---|---|
| Physical | Physical defense | Scales with physical attack |
| Magic | Magic defense | Scales with magic power |
| True | Nothing | Rare, on a few skills (Karrie, X.Borg, Gord, Alpha) |

Defense math from a damage calculator guide **[unverified]**: `damage_taken = damage * 120 / (120 + defense)`, after penetration lowers the defense (percentage first, then flat). One source also names an *adaptive* type that turns physical or magic by which attack stat is higher; not confirmed, so we call it **mixed** and define it ourselves.

For the generator, damage type decides **which attack stat gets the Atk share** and which defense the enemy uses:
| Damage type | Atk share goes to | Allowed roles (default) | Rule |
|---|---|---|---|
| Physical | physical attack | Fighter, Assassin, Marksman, Tank | Default for 4 of 6 roles |
| Magic | magic power | Mage, Support, some Assassin and Fighter | Default for Mage |
| Mixed | 60% physical, 40% magic (proposal) | Fighter, Assassin | Pays a 10% power penalty, because enemies cannot counter it with one defense type |
| True | max 20% of total damage (proposal) | Any, as a skill share only | Never the whole kit |

Defense is one share in the role template. Split it into physical and magic defense 50/50 by default; a Guard or Initiator hero may tilt 60/40 toward the type the enemy deals most.

### Steps
1. **Budget.** `B = BASE_BUDGET(level) * ROLE_MOD[role]`. `ROLE_MOD` is 1.0 for all roles; skills and lane position carry the rest of the strength gap (marksmen are weak early, strong late: handle with a *growth curve*, below).
2. **Split.** Take the role template, add the specialty tilts, clamp at 0 and renormalise. Sample shares from a Dirichlet distribution centred on that result (concentration about 30, so heroes differ but stay in role). Seeded.
3. **Convert** shares to stats: `stat_s = share_s * B / w_s` (gold value `w_s` from section 3). The Atk share goes to the stat of the chosen damage type (mixed: 60/40; true: at most 20% of the damage budget). Defense splits into physical and magic defense.
4. **Clamp** each stat to `[MIN_s, MAX_s]` (for example move speed 240 to 270 in MLBB units). Move the clipped excess to the other stats by share.
5. **Growth curve.** Choose per role: early-heavy (assassin), flat (fighter), late-heavy (marksman, mage). `stat(level) = stat_1 + growth_s * (level - 1) * curve(level)`, curve average 1.0 over the level range.
6. **Validate.**
   - `power` within ±5% of budget.
   - `EHP * DPS` inside the role band (tank low DPS and high EHP; assassin the reverse). Take `EHP_type = HP * (120 + defense_type) / 120`, and check both types (physical and magic).
   - Specialty check: a Burst hero must have a higher burst-to-sustain ratio than the role mean; a Guard hero must have higher defense than the role mean. Reject if not.
   - Range and HP trade: a hero with range above the role mean loses HP in proportion.
7. **Lane fit.** `fit(hero, lane) = sum_s lane_weight[lane][s] * share_s`. Reject if fit is below 0.5 for the requested lane.
8. **Retry** with `seed + 1` up to 10 times; fail loudly after that (`Log.error`).

### Lane weights (same stat columns as the table above)
| Lane | HP | Defense | Attack | Attack speed | Range | Move speed | Utility |
|---|---|---|---|---|---|---|---|
| EXP | 0.25 | 0.20 | 0.20 | 0.05 | 0.00 | 0.10 | 0.20 |
| Gold | 0.05 | 0.05 | 0.30 | 0.30 | 0.20 | 0.05 | 0.05 |
| Mid | 0.10 | 0.05 | 0.30 | 0.05 | 0.25 | 0.10 | 0.15 |
| Jungle | 0.15 | 0.05 | 0.30 | 0.10 | 0.00 | 0.30 | 0.10 |
| Roam | 0.25 | 0.20 | 0.05 | 0.00 | 0.05 | 0.15 | 0.30 |

### As built (T25)
Code: `src/core/entities/hero_spec.gd`, `hero_spec_request.gd`, `src/core/data/hero_spec_data.gd`, `src/core/systems/hero_spec_generator.gd`. Tests: `tests/unit/test_hero_spec*.gd`. Differences from the steps above:
- **Free baseline.** Each stat has a free base and a price per point above it: `stat = base + share * B / price`, and `power = sum(price * (stat - base))`. Without a base, move speed (share 0.25 gives 17) left the allowed range. Prices are tuned so a fighter lands near the draft fighter (HP 782, attack 62 at seed 1).
- **Lane fit is a cosine**, not a plain dot product. The dot of two share rows can never reach 0.5. Cosine of Marksman to Gold is 0.99, Tank to Gold 0.38. The 0.5 limit stays.
- **Jitter, not Dirichlet.** Each share moves by up to 25% of itself, then renormalises. Seeded.
- **Mixed hero** gets 90% of the budget, so its stats are 10% lower than a single-type hero of the same seed. This follows the reason in the damage type table (it is hard to counter), and replaces the wording of the old criterion.
- **Left out:** growth curve and level (stats are level 1), the EHP × DPS role band, the specialty checks of step 6, the "range loses HP" rule, true damage, and a 60/40 defense tilt. Add them when matches need them.
- **Utility** is a unitless score until skills exist (T17).

### Scale to our game
Our fighter today: HP 800, damage 60, move speed 9.0 (`game_data.gd`). Use ratios, not MLBB numbers:
`our_stat = our_fighter_stat * (role_stat / fighter_stat)`.
Example from the two heroes in section 3 **[unverified]**: marksman HP index 2260/2698 = 0.84, attack 111/121 = 0.92, move speed 245/260 = 0.94 (this uses one hero per role; use role means once we have the full table).

## 6. Open points for you
1. **Lanes in our map.** Our map has 3 lanes. MLBB has EXP, gold, mid plus jungle and roam. Do we keep jungle and roam, or only 3 lanes with role-based picks? This changes the lane weights table.
2. **Skills (T17)** are not specified. Skills carry much of a hero's power, so section 5 step 1 needs a skill budget.
3. **Missing data.** Roles, lanes and rates are done (134 heroes). Still missing: base stats (HP, attack, defense, speed) and the item table. The list request only asked for six fields. The hero detail page loads more (skills, counters, maybe specialties and base stats), from a request I did not have. Copy that one from the browser Network tab (click a hero, find the request with a `hero_id` filter) and paste it as before, and I will run it for all 134. Or paste the wiki tables.
4. **Implementation.** Algorithms are design only. If approved: TDD tasks for `HeroSpecGenerator` and `BalanceAnalyzer` in `src/core/` (pure `RefCounted`, seeded).

## 7. Gold mechanism
Gold was out of scope in `05-heroes.md`. It is now requested. This section holds the research and a design for our game.

### 7a. What was found for MLBB
The numeric sources were thin. The wiki Gold page returned 402 (not used). Two guide pages failed to load (TLS error, HTTP 403). One guide loaded and had no numbers. All values below come from search snippets and conflict in places. **[unverified]**

| Topic | Finding | Confidence |
|---|---|---|
| Sources of gold | Three on the map: minions, jungle creeps, enemy tower plating. Enemy heroes are called the best single source. | Several guides agree |
| Minions | Last hit gives the full amount. Otherwise you get a smaller passive share. | One guide |
| Turret | Whole team gets gold when a turret falls. Extra gold if one hero destroys it alone. Plating (the shield on the outer turret) pays bonus gold. Gold depends on vision and nearby allies, not on last hit. | Two guides, no numbers |
| Lord | About 300 gold to each player. First spawn 8 to 10 min depending on patch, then about every 9 min. | Sources agree on 300 |
| Turtle | 60, 70, 80 gold per hero for the 1st, 2nd, 3rd kill. One patch article says about 200 gold. | Conflict. Use 60/70/80 as the base |
| Roamer | A rework gives roamers gold and XP: one guide says 9 gold and 18 XP every 5 s (about 1.8 gold/s) for the roam item. | One third-party article, patch specific |
| Kill, assist, passive rate, start gold | **Not found for MLBB.** Results were League of Legends or Dota numbers. Not used. | None |
| Jungle items | Some items give extra gold per monster; assassin emblem talent gives extra gold per hero kill. | One guide |

Take-away for design: MLBB gold has four jobs. It pays for **last hits** (skill reward), **objectives** (team reward), **kills** (risk reward) and **roam help** (keeps support roles alive without farm).

### 7b. Gold design for our game (proposal, our own numbers)
Our sim is deterministic and has minions, towers, bases and heroes. No jungle, no Lord, no Turtle yet. Start with the sources we have.

| Source | Rule | Starter value (proposal) |
|---|---|---|
| Start gold | Fixed per hero | `START_GOLD` |
| Passive | Flat gold per second, same for all | `PASSIVE_GOLD_PER_SECOND` |
| Minion last hit | Full gold to the killer | `MINION_GOLD[kind]` (melee < ranged by HP ratio) |
| Minion nearby | Smaller share to enemy heroes in range that did not last hit | 30% of full (proposal) |
| Tower | Split to the team; bonus to a lone destroyer | `TOWER_TEAM_GOLD`, `TOWER_SOLO_BONUS` |
| Hero kill | Base bounty to killer; assist share to helpers | `KILL_BOUNTY_BASE`, `ASSIST_SHARE` |
| Streak (comeback) | Bounty grows with the victim's kill streak, shrinks with its death streak, capped | `STREAK_STEP`, `STREAK_CAP` |

All of these are named constants in `src/core/data/` (no magic numbers).

#### Tuning the numbers (formula, not guesses)
1. **Anchor the price.** Pick the price of one stat point from a basic item. MLBB anchor: 1 physical attack = 16.67 gold (Dagger). Our hero has 60 damage against MLBB's 121 at level 1, so scale: `gold per our damage point ≈ 16.67 * (121 / 60) ≈ 33.6` **[unverified inputs]**.
2. **Choose the build time.** Decide how long a full build should take: `T_build` (for example 12 min of a 20 min match).
3. **Derive income.** `GPM_target = BUILD_BUDGET / T_build`, where `BUILD_BUDGET = 6 items * average item price`.
4. **Split income across sources** with fixed shares, for example minions 50%, passive 15%, towers 15%, kills 20%. Then set each constant so the shares hold in a bot match: `share_src = gold_from_src / total_gold`. Check the shares with a seeded sim run.
5. **Comeback check.** In the same run, the losing team must still earn at least 70% of the winner's gold per minute (proposal). If not, raise the streak bounty or the nearby-minion share.

#### Link to balance (section 4)
- Gold turns stats into power over time, so `budget(role, level)` becomes `budget(role, level, gold_spent)`. Marksmen and mages scale more with gold than tanks. This is why they are "late" heroes.
- Add `gold_per_minute` and `gold_share` per hero to the balance report. A hero that wins only when it has the most gold is a *scaling* hero, not a broken one. Judge it by its win rate at equal gold.
- Roles and lanes: gold lane marksman gets the full minion gold; roam hero gets passive or support gold only (the MLBB roamer rework exists for this reason).

### 7c. Chart note
Only one number series is reliable enough to chart: Turtle 60, 70, 80 gold. Not charted. Chart the gold-share table after the first seeded run (step 4).

### 7d. Open points
1. Jungle, Lord and Turtle: build them, or leave gold to minions, towers and kills only?
2. Gold or items first? Items need hero stats (missing data, section 6).
3. Gold in the match HUD: shown to the player? (T23 is blocked on HUD choices.)

## 8. Acceptance criteria (for the build tasks, once approved)
- Given a role, lane and seed, When the generator runs twice, Then both specs are identical.
- Given any generated spec, When its power is computed, Then it is within 5% of the budget.
- Given a spec whose lane fit is below 0.5, When it is requested for that lane, Then the generator retries with the next seed, and fails with an error log after 10 tries.
- Given a hero with 60% wins over 20 games, When shrinkage runs with K = 400, Then the win rate is 212 / 420, about 50.5%.
- Given a hero above the nerf limit, When one balance round runs, Then its stats drop by at most 5% and its power stays within budget.
- Given an enemy minion and a hero that lands the last hit, When the minion dies, Then the killer gains the full minion gold and nearby enemy heroes gain the share.
- Given the same seed, When two matches run, Then every hero has the same gold at every tick.
- Given a hero kill streak above the cap, When the hero is killed, Then the bounty equals the capped value.
- Given a seeded bot match, When it ends, Then each gold source share is within 5 points of its target share.
- Given a role template and a specialty, When the tilt is applied, Then the shares still sum to 1 and none is below 0.
- Given a specialty that the role does not accept, When the generator runs, Then it fails with an error log and returns no spec.
- Given a magic hero and a physical hero with equal budget, When specs are built, Then the magic hero has magic power and no physical attack, and the physical hero the reverse.
- Given a mixed hero and a single-type hero with the same role and seed, When specs are built, Then the mixed budget is 90% of the single-type budget.
- Given a spec, When EHP is computed, Then it is `HP * (120 + defense) / 120` for each damage type.

## Sources
- [Moonton hero list](https://www.mobilelegends.com/hero) and hero detail pages (rates, roles).
- [Wild Rift balance framework](https://wildrift.leagueoflegends.com/en-us/news/dev/dev-balance-framework-update/) (56% hotfix line, pick rate softens response).
- [Bayesian shrinkage for win rates](https://www.counterwatch.gg/blog/why-we-use-bayesian-shrinkage-and-blizzard-s-rates-page-does-15e2fb82) (K = 400).
- [Pick, win and ban rate measure three things](https://marvelrivals.gg/pick-rate-win-rate-and-ban-rate-are-measuring-three-different-things/).
- [Academic hero labels, mean ± 0.3 sigma](https://mcauleylab.ucsd.edu/public_datasets/cse158/projects/sp15/017.pdf).
- Gold: [G2A gold guide](https://www.g2a.com/news/features/top-10-ways-to-earn-gold-fast-in-mobile-legends-a-guide/), [One Esports farming guide](https://www.oneesports.gg/mobile-legends/how-to-farm-gold-mobile-legends/), [MLBBDex map](https://mlbbdex.com/en/map), [BitTopup roaming gold rework](https://news.bittopup.com/news/mlbb-patch-2.1.18-roaming-gold-rework-unlock-200g-turtle-blessings) (snippets; third party, patch specific).
- Specialties and damage types: [Hero specialties (wiki, snippet only)](https://mobile-legends.fandom.com/wiki/Hero_specialties), [damage types (One Esports)](https://www.oneesports.gg/mobile-legends/mobile-legends-damage-types/), [damage calculator (mlbbhub)](https://mlbbhub.com/id/damage-calculator), [physical penetration (wiki, snippet)](https://mobile-legends.fandom.com/wiki/Physical_penetration).
- [Hanabi](https://mobile-legends.fandom.com/wiki/Hanabi), [Minsitthar](https://mobile-legends.fandom.com/wiki/Minsitthar), [Dagger](https://mobile-legends.fandom.com/wiki/Dagger), [Magic Wand](https://mobile-legends.fandom.com/wiki/Magic_Wand), [Blade of Despair](https://mobile-legends.fandom.com/wiki/Blade_of_Despair) (search snippets only; the pages themselves returned 402).
