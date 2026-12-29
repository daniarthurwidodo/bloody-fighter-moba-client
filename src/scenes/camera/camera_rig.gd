class_name CameraRig
extends Node3D
## Fixed top-down camera, like Wild Rift. It only follows a point along the lane.

const PITCH_DEGREES: float = -60.0
const DISTANCE: float = 70.0
const FIELD_OF_VIEW: float = 45.0
const FOLLOW_SMOOTHING: float = 6.0
const FOLLOW_MARGIN: float = 10.0

var _min_x: float = 0.0
var _max_x: float = 0.0


func _ready() -> void:
	rotation_degrees.x = PITCH_DEGREES
	var camera: Camera3D = Camera3D.new()
	camera.fov = FIELD_OF_VIEW
	camera.position.z = DISTANCE
	add_child(camera)
	camera.make_current()


func set_follow_range(min_x: float, max_x: float) -> void:
	_min_x = min_x - FOLLOW_MARGIN
	_max_x = max_x + FOLLOW_MARGIN
	position.x = clampf(position.x, _min_x, _max_x)


func follow(world_position: Vector3, delta: float) -> void:
	var target_x: float = clampf(world_position.x, _min_x, _max_x)
	position.x = lerpf(position.x, target_x, 1.0 - exp(-FOLLOW_SMOOTHING * delta))
