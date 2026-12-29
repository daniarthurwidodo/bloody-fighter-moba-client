# 02 Map and Lane

## M1 map
- One straight lane. Team BLUE at one end, team RED at the other.
- Each team has one base at its end and towers along the lane.
- Lane is a list of waypoints. Minions walk waypoints in order.
- Ground is flat in M1. No jungle, no walls.

## Starting layout (tunable, in `src/core/data/`)
| Item | Per team |
|---|---|
| Base | 1 |
| Towers | 2 (outer, inner) |
| Spawn point | at the base |

## Acceptance criteria
- Given the lane data, When it loads, Then it has at least 2 waypoints and the first is near BLUE base.
- Given each team, When the map loads, Then the team has 1 base and 2 towers, placed in order along the lane.
- Given the two teams, When the map loads, Then the BLUE base and RED base are on opposite ends.

## Platform edge
- The platform reaches 10 units past each end base and 8 units to each side (140 by 16 units).
- A steered hero stops 1 unit inside the edge. It cannot walk off the platform.
- Numbers live in `LaneData` (`PLATFORM_*`). The ground mesh uses the same numbers.
