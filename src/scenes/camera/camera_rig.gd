class_name CameraRig
extends Node3D
## Fixed top-down camera, like Wild Rift. It follows `target` along the lane, smoothly.
## `sensitivity` scales how fast it catches up (0.25 slow, 1 default, 2 fast).

const PITCH_DEGREES: float = -60.0
const DISTANCE: float = 70.0
const FIELD_OF_VIEW: float = 45.0
const FOLLOW_SMOOTHING: float = 6.0
const FOLLOW_MARGIN: float = 10.0
const DEFAULT_SENSITIVITY: float = 1.0
## Runs after every default node, so the target has already moved this frame.
const LATE_PROCESS_PRIORITY: int = 100

var target: Node3D
var sensitivity: float = DEFAULT_SENSITIVITY:
	set(value):
		sensitivity = CameraMath.clamp_sensitivity(value)

var _min_x: float = 0.0
var _max_x: float = 0.0


func _ready() -> void:
	process_priority = LATE_PROCESS_PRIORITY
	rotation_degrees.x = PITCH_DEGREES
	var camera: Camera3D = Camera3D.new()
	camera.fov = FIELD_OF_VIEW
	camera.position.z = DISTANCE
	add_child(camera)
	camera.make_current()


func _process(delta: float) -> void:
	advance(delta)


func set_follow_range(min_x: float, max_x: float) -> void:
	_min_x = min_x - FOLLOW_MARGIN
	_max_x = max_x + FOLLOW_MARGIN
	position.x = clampf(position.x, _min_x, _max_x)


func advance(delta: float) -> void:
	if target == null:
		return
	var weight: float = CameraMath.follow_weight(delta, FOLLOW_SMOOTHING, sensitivity)
	position.x = lerpf(position.x, _clamped_target_x(), weight)


func snap_to_target() -> void:
	if target != null:
		position.x = _clamped_target_x()


func _clamped_target_x() -> float:
	return clampf(target.position.x, _min_x, _max_x)
