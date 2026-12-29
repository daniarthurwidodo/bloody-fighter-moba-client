class_name CameraRig
extends Node3D
## Fixed isometric camera, like Mobile Legends: orthographic, turned 45 degrees, tilted down.
## It follows `target` smoothly. `sensitivity` scales how fast it catches up (0.25 slow, 2 fast).

const PITCH_DEGREES: float = -50.0
const YAW_DEGREES: float = 45.0
## Height of the view in world units. Smaller shows less of the map.
const VIEW_SIZE: float = 32.0
const CLIP_DISTANCE: float = 70.0
const FOLLOW_SMOOTHING: float = 6.0
const FOLLOW_MARGIN: float = 10.0
const FOLLOW_LIMIT_Z: float = 10.0
const DEFAULT_SENSITIVITY: float = 1.0
## Runs after every default node, so the target has already moved this frame.
const LATE_PROCESS_PRIORITY: int = 100

var target: Node3D
var sensitivity: float = DEFAULT_SENSITIVITY:
	set(value):
		sensitivity = CameraMath.clamp_sensitivity(value)

var _camera: Camera3D
var _min_x: float = 0.0
var _max_x: float = 0.0


func _ready() -> void:
	process_priority = LATE_PROCESS_PRIORITY
	rotation_degrees = Vector3(PITCH_DEGREES, YAW_DEGREES, 0.0)
	_camera = Camera3D.new()
	_camera.name = "Camera"
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.size = VIEW_SIZE
	_camera.position.z = CLIP_DISTANCE
	add_child(_camera)
	_camera.make_current()


func _process(delta: float) -> void:
	advance(delta)


func set_follow_range(min_x: float, max_x: float) -> void:
	_min_x = min_x - FOLLOW_MARGIN
	_max_x = max_x + FOLLOW_MARGIN
	position.x = clampf(position.x, _min_x, _max_x)


func yaw_radians() -> float:
	return deg_to_rad(YAW_DEGREES)


## The ground point (x, z) under a screen position. Null if the ray misses the ground.
func screen_to_ground(screen_position: Vector2) -> Variant:
	return PickMath.ground_point(_camera.project_ray_origin(screen_position), _camera.project_ray_normal(screen_position))


func advance(delta: float) -> void:
	if target == null:
		return
	var weight: float = CameraMath.follow_weight(delta, FOLLOW_SMOOTHING, sensitivity)
	var goal: Vector2 = _clamped_target()
	position.x = lerpf(position.x, goal.x, weight)
	position.z = lerpf(position.z, goal.y, weight)


func snap_to_target() -> void:
	if target == null:
		return
	var goal: Vector2 = _clamped_target()
	position.x = goal.x
	position.z = goal.y


func _clamped_target() -> Vector2:
	return Vector2(
		clampf(target.position.x, _min_x, _max_x),
		clampf(target.position.z, -FOLLOW_LIMIT_Z, FOLLOW_LIMIT_Z),
	)
