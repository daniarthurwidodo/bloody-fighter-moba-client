class_name CameraRig
extends Node3D
## Fixed top-down camera, like Wild Rift. Only drag pans it, along the lane.

const PITCH_DEGREES: float = -60.0
const DISTANCE: float = 70.0
const FIELD_OF_VIEW: float = 45.0
const PAN_SPEED: float = 0.12
const PAN_MARGIN: float = 10.0

var _min_x: float = 0.0
var _max_x: float = 0.0


func _ready() -> void:
	rotation_degrees.x = PITCH_DEGREES
	var camera: Camera3D = Camera3D.new()
	camera.fov = FIELD_OF_VIEW
	camera.position.z = DISTANCE
	add_child(camera)
	camera.make_current()


func set_pan_range(min_x: float, max_x: float) -> void:
	_min_x = min_x - PAN_MARGIN
	_max_x = max_x + PAN_MARGIN
	position.x = clampf(position.x, _min_x, _max_x)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		position.x = clampf(position.x - event.relative.x * PAN_SPEED, _min_x, _max_x)
