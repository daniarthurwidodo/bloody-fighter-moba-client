extends GutTest

const RADIUS: float = 100.0
const EPSILON: float = 0.0001
const MARGIN: float = 20.0
const SAFE_AREA: Rect2 = Rect2(40.0, 10.0, 1200.0, 680.0)


func test_drag_right_gives_right() -> void:
	assert_eq(JoystickMath.direction_from_offset(Vector2(RADIUS, 0.0), RADIUS), Vector2.RIGHT)


func test_drag_up_on_screen_gives_up() -> void:
	assert_eq(JoystickMath.direction_from_offset(Vector2(0.0, -RADIUS), RADIUS), Vector2.UP)


func test_drag_direction_matches_drag_angle() -> void:
	var offset: Vector2 = Vector2(30.0, -40.0)
	var result: Vector2 = JoystickMath.direction_from_offset(offset, RADIUS)
	assert_almost_eq(result.angle(), offset.angle(), EPSILON)


func test_half_drag_gives_half_strength() -> void:
	var result: Vector2 = JoystickMath.direction_from_offset(Vector2(RADIUS / 2.0, 0.0), RADIUS)
	assert_almost_eq(result.length(), 0.5, EPSILON)


func test_drag_past_the_edge_is_clamped_to_full_strength() -> void:
	var result: Vector2 = JoystickMath.direction_from_offset(Vector2(3.0 * RADIUS, 0.0), RADIUS)
	assert_almost_eq(result.length(), 1.0, EPSILON)


func test_tiny_drag_inside_dead_zone_gives_zero() -> void:
	var tiny: Vector2 = Vector2(RADIUS * JoystickMath.DEAD_ZONE_RATIO / 2.0, 0.0)
	assert_eq(JoystickMath.direction_from_offset(tiny, RADIUS), Vector2.ZERO)


func test_zero_radius_gives_zero() -> void:
	assert_eq(JoystickMath.direction_from_offset(Vector2.ONE, 0.0), Vector2.ZERO)


func test_joystick_sits_inside_the_safe_area() -> void:
	var center: Vector2 = JoystickMath.center_in_safe_area(SAFE_AREA, RADIUS, MARGIN)
	var pad: Rect2 = Rect2(center - Vector2(RADIUS, RADIUS), Vector2(2.0 * RADIUS, 2.0 * RADIUS))
	assert_true(SAFE_AREA.encloses(pad))
	assert_lt(center.x, SAFE_AREA.get_center().x, "left side")
	assert_gt(center.y, SAFE_AREA.get_center().y, "bottom")
