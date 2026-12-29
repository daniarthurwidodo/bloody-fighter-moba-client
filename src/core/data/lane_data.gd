class_name LaneData
extends RefCounted
## The one lane. Straight along x. BLUE base is the first waypoint, RED base is the last.

const WAYPOINTS: PackedVector2Array = [
	Vector2(-60.0, 0.0),
	Vector2(-30.0, 0.0),
	Vector2(0.0, 0.0),
	Vector2(30.0, 0.0),
	Vector2(60.0, 0.0),
]
## The platform units walk on. It reaches past the end bases by the end margin and 8 units to each side.
const PLATFORM_END_MARGIN: float = 10.0
const PLATFORM_HALF_DEPTH: float = 8.0
## Units stop this far inside the edge, so the body stays on the ground.
const PLATFORM_EDGE_INSET: float = 1.0
## Distance from own base to the tower, by tower rank (0 = outer, 1 = inner).
const TOWER_OFFSETS: PackedFloat32Array = [35.0, 10.0]


static func base_position(team: Team.Id) -> Vector2:
	return path_for(team)[0]


static func tower_position(team: Team.Id, rank: int) -> Vector2:
	var path: PackedVector2Array = path_for(team)
	var toward_enemy: Vector2 = path[1] - path[0]
	return path[0] + toward_enemy.normalized() * TOWER_OFFSETS[rank]


## Waypoints in walking order for `team`, starting at its own base.
static func path_for(team: Team.Id) -> PackedVector2Array:
	var path: PackedVector2Array = WAYPOINTS.duplicate()
	if team == Team.Id.RED:
		path.reverse()
	return path


static func clamp_to_platform(point: Vector2) -> Vector2:
	var reach_x: float = WAYPOINTS[WAYPOINTS.size() - 1].x + PLATFORM_END_MARGIN - PLATFORM_EDGE_INSET
	var reach_y: float = PLATFORM_HALF_DEPTH - PLATFORM_EDGE_INSET
	return Vector2(clampf(point.x, -reach_x, reach_x), clampf(point.y, -reach_y, reach_y))
