# 06 Bots and AI

## Design
- Bots output **commands** (move to, attack target, cast). They never change state directly.
- The human player uses the same command type. The sim applies commands.
- Bot logic is pure core code. It reads a sim snapshot and returns commands.

## Minion AI (M1)
Lane AI: pick target by priority (see `03-units-minions.md`), else walk to the next waypoint.

## Hero bot AI (M2): state machine
| State | Enter when | Action |
|---|---|---|
| PUSH | default | Follow lane with allied minions |
| FIGHT | enemy in range and HP above retreat threshold | Attack priority target |
| RETREAT | HP below retreat threshold | Move to base |
| RECALL | at safe spot and HP low | Heal at base |

## Acceptance criteria
- Given a bot with HP above the threshold and an enemy in range, When the AI runs, Then it returns an attack command on the priority target.
- Given a bot with HP below the threshold, When the AI runs, Then it returns a move command toward its base.
- Given the same snapshot, When the AI runs twice, Then it returns the same commands.
- Given a full bot match (10 bots), When it runs, Then it ends with a winner and no errors.
