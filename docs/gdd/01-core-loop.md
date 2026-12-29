# 01 Core Loop

## Loop
1. Minion waves spawn on a timer and walk the lane.
2. Waves fight enemy minions, then towers, then the base.
3. (M2) Heroes help push, defend and kill.
4. The match ends when one base falls.

## Sim step
- The sim runs at a fixed rate. Starting value: 20 ticks per second (tunable, one constant).
- All game time counts in ticks, not in real seconds.
- Systems run in a fixed order each tick: spawn, ai, move, combat, cleanup, win check.

## Acceptance criteria
- Given a sim with the same seed and inputs, When it runs twice for 1000 ticks, Then both runs give the same state.
- Given a sim, When `tick()` runs once, Then the tick count goes up by 1.
- Given a match in state `ENDED`, When `tick()` runs, Then no unit state changes.
