# 00 Overview

## Pitch
5v5 MOBA for phone. One lane first. Fast match (target 10–15 min). Local play: 1 human and 9 bots.

## Pillars
1. Readable on a small screen.
2. One thumb for move, one thumb for skills.
3. Bots make a solo match feel full.

## Scope by milestone
| Milestone | Content |
|---|---|
| M1 | One lane, two bases, towers, minion waves. Camera only. No heroes. |
| M2 | 10 heroes (1 human, 9 bots). Touch controls. Bot AI. |
| M3 | Balance data, performance, polish. Second lane only if asked. |

## Win condition
Destroy the enemy base. The team whose base health reaches 0 loses.

## Acceptance criteria
- Given a new match, When it starts, Then two teams exist and each has one base.
- Given a base with 0 health, When the sim ticks, Then the match state is `ENDED` and the other team is the winner.
