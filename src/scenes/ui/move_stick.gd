class_name MoveStick
extends Control
## Touch stick for moving the hero. Sends a direction (length 0 to 1). Zero means released.

signal direction_changed(direction: Vector2)

const RADIUS: float = 90.0
const KNOB_RADIUS: float = 36.0
const MARGIN: float = 24.0
const NO_TOUCH: int = -1
const BASE_COLOR: Color = Color(1.0, 1.0, 1.0, 0.15)
const KNOB_COLOR: Color = Color(1.0, 1.0, 1.0, 0.5)

var _touch_index: int = NO_TOUCH
var _knob_offset: Vector2 = Vector2.ZERO


func _ready() -> void:
	size = Vector2(2.0 * RADIUS, 2.0 * RADIUS)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_place_in_safe_area()
	get_viewport().size_changed.connect(_place_in_safe_area)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_handle_touch(event)
	elif event is InputEventScreenDrag and event.index == _touch_index:
		_steer(event.position)


func _draw() -> void:
	var center: Vector2 = Vector2(RADIUS, RADIUS)
	draw_circle(center, RADIUS, BASE_COLOR)
	draw_circle(center + _knob_offset, KNOB_RADIUS, KNOB_COLOR)


func _handle_touch(event: InputEventScreenTouch) -> void:
	if event.pressed and _touch_index == NO_TOUCH:
		_touch_index = event.index
		_steer(event.position)
	elif not event.pressed and event.index == _touch_index:
		_release()


func _steer(local_position: Vector2) -> void:
	var offset: Vector2 = local_position - Vector2(RADIUS, RADIUS)
	_knob_offset = offset.limit_length(RADIUS)
	queue_redraw()
	direction_changed.emit(JoystickMath.direction_from_offset(offset, RADIUS))


func _release() -> void:
	_touch_index = NO_TOUCH
	_knob_offset = Vector2.ZERO
	queue_redraw()
	direction_changed.emit(Vector2.ZERO)


func _place_in_safe_area() -> void:
	var center: Vector2 = JoystickMath.center_in_safe_area(_safe_area_in_viewport(), RADIUS, MARGIN)
	position = center - Vector2(RADIUS, RADIUS)


## The phone safe area (notch, round corners) in viewport units. Falls back to the whole viewport.
func _safe_area_in_viewport() -> Rect2:
	var viewport_rect: Rect2 = get_viewport_rect()
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	var window_size: Vector2 = Vector2(DisplayServer.window_get_size())
	if safe.size == Vector2i.ZERO or window_size.x <= 0.0 or window_size.y <= 0.0:
		return viewport_rect
	var viewport_per_window: Vector2 = viewport_rect.size / window_size
	var area: Rect2 = Rect2(Vector2(safe.position) * viewport_per_window, Vector2(safe.size) * viewport_per_window)
	return area.intersection(viewport_rect)
