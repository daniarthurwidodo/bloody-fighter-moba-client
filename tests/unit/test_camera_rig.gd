extends GutTest

const FRAME: float = 1.0 / 60.0
const TARGET_X: float = 40.0
const RANGE_MIN: float = -60.0
const RANGE_MAX: float = 60.0
const OUTSIDE_X: float = 500.0
const MANY_FRAMES: int = 600


func test_rig_moves_toward_target_but_not_all_the_way_in_one_frame() -> void:
	var rig: CameraRig = _make_rig(TARGET_X)
	rig.advance(FRAME)
	assert_gt(rig.position.x, 0.0)
	assert_lt(rig.position.x, TARGET_X)


func test_rig_settles_on_target() -> void:
	var rig: CameraRig = _make_rig(TARGET_X)
	for i in MANY_FRAMES:
		rig.advance(FRAME)
	assert_almost_eq(rig.position.x, TARGET_X, 0.01)


func test_higher_sensitivity_moves_further_in_one_frame() -> void:
	var slow: CameraRig = _make_rig(TARGET_X)
	var fast: CameraRig = _make_rig(TARGET_X)
	slow.sensitivity = CameraMath.MIN_SENSITIVITY
	fast.sensitivity = CameraMath.MAX_SENSITIVITY
	slow.advance(FRAME)
	fast.advance(FRAME)
	assert_gt(fast.position.x, slow.position.x)


func test_sensitivity_setter_clamps() -> void:
	var rig: CameraRig = _make_rig(TARGET_X)
	rig.sensitivity = 99.0
	assert_eq(rig.sensitivity, CameraMath.MAX_SENSITIVITY)


func test_rig_never_leaves_the_follow_range() -> void:
	var rig: CameraRig = _make_rig(OUTSIDE_X)
	for i in MANY_FRAMES:
		rig.advance(FRAME)
	assert_lte(rig.position.x, RANGE_MAX + CameraRig.FOLLOW_MARGIN + 0.01)


func test_snap_puts_rig_on_target_at_once() -> void:
	var rig: CameraRig = _make_rig(TARGET_X)
	rig.snap_to_target()
	assert_eq(rig.position.x, TARGET_X)


func test_rig_without_target_does_not_move() -> void:
	var rig: CameraRig = CameraRig.new()
	add_child_autofree(rig)
	rig.advance(FRAME)
	assert_eq(rig.position.x, 0.0)


func _make_rig(target_x: float) -> CameraRig:
	var rig: CameraRig = CameraRig.new()
	add_child_autofree(rig)
	rig.set_follow_range(RANGE_MIN, RANGE_MAX)
	var target: Node3D = Node3D.new()
	add_child_autofree(target)
	target.position.x = target_x
	rig.target = target
	return rig
