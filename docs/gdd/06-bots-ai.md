# 06 Bots and AI

Values are **draft defaults** (user approved). Tunable in `src/core/data/game_data.gd`.

## Design
- Bots output **commands** (`MoveCommand`). They never change state directly.
- The human player uses the same command type. The sim applies commands.
- Bot logic is pure core code. It reads the unit list and returns a command. Same input, same output.
- Heroes attack on their own when a target is in range (see `05-heroes.md`). So "fight" means "stand still and let the hero attack".
- One state class per state (`src/core/ai/`). The brain holds the current state.

## Minion AI (M1)
Lane AI: pick target by priority (see `03-units-minions.md`), else walk to the next waypoint.

## Hero bot AI: state machine
| State | Enter when | Steering |
|---|---|---|
| PUSH | default | Walk toward the enemy base |
| FIGHT | a target is in range and HP is not below the retreat level | Stand still (hero auto-attacks) |
| RETREAT | HP below 30% | Walk to own base |
| RECALL | in RETREAT and within 3 units of own base | Stand still, heal at base |

- Retreat level: HP ratio below **0.30** (a ratio of exactly 0.30 does not retreat).
- Resume level: HP ratio **0.70** or more. While in RETREAT or RECALL the bot ignores enemies until it reaches this level (hysteresis, so it does not flip every tick).
- A dead bot does nothing. After respawn it starts in PUSH.

## Base healing (new rule, needed so RECALL works)
A living hero within 6 units of its own base heals 4 HP per tick. Minions and structures do not heal.

## Acceptance criteria
- Given a bot with HP above the retreat level and an enemy in range, When the AI runs, Then it returns a stop command (zero direction) and the state is FIGHT.
- Given a bot with no enemy in range, When the AI runs, Then it steers toward the enemy base (BLUE to higher x, RED to lower x).
- Given a bot with HP below the retreat level, When the AI runs, Then it steers toward its own base, even with an enemy in range.
- Given a bot at exactly the retreat level, When the AI runs, Then it does not retreat.
- Given a retreating bot with HP between 30% and 70%, When the AI runs, Then it keeps retreating.
- Given a retreating bot with HP at 70% or more, When the AI runs, Then it goes back to PUSH or FIGHT.
- Given a retreating bot within 3 units of its base, When the AI runs, Then the state is RECALL and it stands still.
- Given the same units, When the AI runs twice, Then it returns the same command.
- Given a hero within 6 units of its own base, When the sim ticks, Then it heals 4 HP, up to max HP.
- Given a damaged bot hero in a running sim, When it retreats, heals, and resumes, Then it comes back to HP 70% and walks toward the enemy again.
- Given a full bot match (10 bots, T15), When it runs, Then it ends with a winner and no errors.
