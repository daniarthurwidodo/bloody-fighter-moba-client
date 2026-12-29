extends GutTest

const SMOOTHING: float = 6.0
const FRAME_60: float = 1.0 / 60.0
const FRAME_30: float = 1.0 / 30.0
const EPSILON: float = 0.0001
const HUGE_DELTA: float = 10.0


func test_zero_delta_gives_no_movement() -> void:
	assert_eq(CameraMath.follow_weight(0.0, SMOOTHING, 1.0), 0.0)


func test_weight_stays_below_one_so_camera_never_overshoots() -> void:
	assert_lt(CameraMath.follow_weight(HUGE_DELTA, SMOOTHING, CameraMath.MAX_SENSITIVITY), 1.0 + EPSILON)
	assert_gt(CameraMath.follow_weight(HUGE_DELTA, SMOOTHING, 1.0), 0.99)


func test_result_does_not_depend_on_frame_rate() -> void:
	var one_slow_frame: float = CameraMath.follow_weight(FRAME_30, SMOOTHING, 1.0)
	var fast: float = CameraMath.follow_weight(FRAME_60, SMOOTHING, 1.0)
	var two_fast_frames: float = 1.0 - (1.0 - fast) * (1.0 - fast)
	assert_almost_eq(two_fast_frames, one_slow_frame, EPSILON)


func test_higher_sensitivity_follows_faster() -> void:
	var low: float = CameraMath.follow_weight(FRAME_60, SMOOTHING, CameraMath.MIN_SENSITIVITY)
	var high: float = CameraMath.follow_weight(FRAME_60, SMOOTHING, CameraMath.MAX_SENSITIVITY)
	assert_gt(high, low)


func test_sensitivity_is_clamped_to_its_range() -> void:
	assert_eq(CameraMath.clamp_sensitivity(0.0), CameraMath.MIN_SENSITIVITY)
	assert_eq(CameraMath.clamp_sensitivity(99.0), CameraMath.MAX_SENSITIVITY)
	assert_eq(CameraMath.clamp_sensitivity(1.0), 1.0)


func test_negative_delta_is_treated_as_zero() -> void:
	assert_eq(CameraMath.follow_weight(-1.0, SMOOTHING, 1.0), 0.0)


func test_no_yaw_leaves_direction_unchanged() -> void:
	assert_eq(CameraMath.screen_to_world_direction(Vector2.UP, 0.0), Vector2.UP)


func test_screen_up_points_where_the_camera_looks() -> void:
	# Camera turned 90 degrees to the left looks along -x. Screen up must go that way.
	var result: Vector2 = CameraMath.screen_to_world_direction(Vector2.UP, deg_to_rad(90.0))
	assert_almost_eq(result.x, -1.0, EPSILON)
	assert_almost_eq(result.y, 0.0, EPSILON)


func test_diagonal_camera_turns_screen_right_into_a_diagonal() -> void:
	var result: Vector2 = CameraMath.screen_to_world_direction(Vector2.RIGHT, deg_to_rad(45.0))
	assert_almost_eq(result.x, cos(deg_to_rad(45.0)), EPSILON)
	assert_almost_eq(result.y, -sin(deg_to_rad(45.0)), EPSILON)


func test_rotation_keeps_stick_strength() -> void:
	var stick: Vector2 = Vector2(0.3, -0.4)
	var result: Vector2 = CameraMath.screen_to_world_direction(stick, deg_to_rad(45.0))
	assert_almost_eq(result.length(), stick.length(), EPSILON)
