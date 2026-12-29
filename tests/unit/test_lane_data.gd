extends GutTest

const NEAR_DISTANCE: float = 1.0
const OUTER_RANK: int = 0
const INNER_RANK: int = 1


func test_lane_has_at_least_two_waypoints() -> void:
	assert_gte(LaneData.WAYPOINTS.size(), 2)


func test_first_waypoint_is_near_blue_base() -> void:
	var first: Vector2 = LaneData.WAYPOINTS[0]
	assert_lt(first.distance_to(LaneData.base_position(Team.Id.BLUE)), NEAR_DISTANCE)


func test_bases_are_on_opposite_ends() -> void:
	var blue: Vector2 = LaneData.base_position(Team.Id.BLUE)
	var red: Vector2 = LaneData.base_position(Team.Id.RED)
	assert_lt(blue.x, red.x)
	assert_eq(red, LaneData.WAYPOINTS[LaneData.WAYPOINTS.size() - 1])


func test_inner_tower_is_closer_to_own_base_than_outer_tower() -> void:
	for team in [Team.Id.BLUE, Team.Id.RED]:
		var base: Vector2 = LaneData.base_position(team)
		var inner: Vector2 = LaneData.tower_position(team, INNER_RANK)
		var outer: Vector2 = LaneData.tower_position(team, OUTER_RANK)
		assert_lt(base.distance_to(inner), base.distance_to(outer))


func test_blue_path_starts_at_blue_base_and_red_path_at_red_base() -> void:
	assert_eq(LaneData.path_for(Team.Id.BLUE)[0], LaneData.base_position(Team.Id.BLUE))
	assert_eq(LaneData.path_for(Team.Id.RED)[0], LaneData.base_position(Team.Id.RED))


func test_point_inside_platform_is_unchanged() -> void:
	var inside: Vector2 = Vector2(10.0, 2.0)
	assert_eq(LaneData.clamp_to_platform(inside), inside)


func test_point_past_the_side_edge_is_pulled_back() -> void:
	var result: Vector2 = LaneData.clamp_to_platform(Vector2(0.0, 100.0))
	assert_almost_eq(result.y, LaneData.PLATFORM_HALF_DEPTH - LaneData.PLATFORM_EDGE_INSET, 0.0001)
	assert_almost_eq(LaneData.clamp_to_platform(Vector2(0.0, -100.0)).y, -result.y, 0.0001)


func test_point_past_either_end_is_pulled_back() -> void:
	var reach: float = LaneData.WAYPOINTS[LaneData.WAYPOINTS.size() - 1].x + LaneData.PLATFORM_END_MARGIN - LaneData.PLATFORM_EDGE_INSET
	assert_almost_eq(LaneData.clamp_to_platform(Vector2(1000.0, 0.0)).x, reach, 0.0001)
	assert_almost_eq(LaneData.clamp_to_platform(Vector2(-1000.0, 0.0)).x, -reach, 0.0001)
