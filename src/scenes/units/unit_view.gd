class_name UnitView
extends Node3D
## Draws one core unit: body, health bar, smooth movement. Holds no game state.

## Sent once per shot, with the unit that was hit.
signal attack_fired(target: Unit)

const SMOOTHING: float = 15.0
const MIN_BAR_WIDTH: float = 1.6
const BAR_HEIGHT: float = 0.18
const BAR_LIFT: float = 0.6
const BAR_FILL_FORWARD: float = 0.01
const HALF: float = 0.5
const RING_THICKNESS: float = 0.1
const RING_LIFT: float = 0.05
const RING_TUBE_EDGES: int = 6
const RING_SEGMENTS: int = 64
const MOVING_DISTANCE: float = 0.1
const FACE_INSTANTLY_SECONDS: float = 10.0
const CORPSE_LINGER_SECONDS: float = 1.0
const MIN_DEAD_STEP: float = 0.0001
const STOP_DELAY_SECONDS: float = 0.1

var _unit: Unit
var _body_height: float = 0.0
var _bar_width: float = MIN_BAR_WIDTH
var _bar_fill: MeshInstance3D
var _model: HeroModel
var _still_seconds: float = STOP_DELAY_SECONDS
var _last_cooldown: int = 0
var _range_ring: MeshInstance3D
var _range_color: Color = ViewStyle.RANGE_RING_COLOR
var _dead_seconds: float = 0.0


func bind(unit: Unit, model_scene: PackedScene = null) -> void:
	_unit = unit
	_last_cooldown = unit.cooldown_ticks_left
	var size: Vector3 = ViewStyle.body_size(unit.stats.kind)
	_body_height = size.y
	_bar_width = maxf(size.x, MIN_BAR_WIDTH)
	if model_scene != null:
		_add_model(model_scene)
	else:
		_add_body(size)
	_add_health_bar()
	position = _target_position()
	refresh_health_bar()


func body_height() -> float:
	return _body_height


func set_range_visible(is_shown: bool) -> void:
	if _range_ring == null and not is_shown:
		return
	if _range_ring == null:
		_range_ring = _make_range_ring()
	_range_ring.visible = is_shown


func set_range_color(color: Color) -> void:
	_range_color = color
	if _range_ring != null:
		(_range_ring.material_override as StandardMaterial3D).albedo_color = color


func is_range_visible() -> bool:
	return _range_ring != null and _range_ring.visible


func refresh_health_bar() -> void:
	var ratio: float = float(_unit.hp) / _unit.stats.max_hp
	_bar_fill.scale.x = ratio
	_bar_fill.position.x = -(1.0 - ratio) * _bar_width * HALF


func refresh_visibility() -> void:
	visible = not _unit.is_dead() or _is_corpse_shown()


func refresh_animation(delta: float = 0.0) -> void:
	if _model == null:
		return
	if _unit.is_dead():
		_refresh_dead(delta)
		return
	_revive_if_dead()
	refresh_attack()
	var offset: Vector3 = _target_position() - position
	var is_moving: bool = offset.length() > MOVING_DISTANCE
	_still_seconds = 0.0 if is_moving else _still_seconds + delta
	# Keep jogging through a short stop, for example when the direction reverses.
	_model.set_moving(_still_seconds < STOP_DELAY_SECONDS)
	if is_moving:
		_model.face(offset, delta)


func _refresh_dead(delta: float) -> void:
	if _dead_seconds == 0.0:
		_model.play_death()
	_dead_seconds += maxf(delta, MIN_DEAD_STEP)


func _revive_if_dead() -> void:
	if _dead_seconds == 0.0:
		return
	_dead_seconds = 0.0
	position = _target_position()
	_last_cooldown = _unit.cooldown_ticks_left
	_model.revive()


func _is_corpse_shown() -> bool:
	return _model != null and _dead_seconds < _model.death_seconds() + CORPSE_LINGER_SECONDS


func refresh_attack() -> void:
	var has_attacked: bool = _unit.cooldown_ticks_left > _last_cooldown
	_last_cooldown = _unit.cooldown_ticks_left
	if not has_attacked or _unit.last_target == null:
		return
	attack_fired.emit(_unit.last_target)
	if _model == null:
		return
	_face_last_target()
	_model.play_attack(float(_unit.stats.attack_cooldown_ticks) / GameData.TICKS_PER_SECOND)


func _face_last_target() -> void:
	if _unit.last_target == null:
		return
	var to_target: Vector2 = _unit.last_target.position - _unit.position
	_model.face(Vector3(to_target.x, 0.0, to_target.y), FACE_INSTANTLY_SECONDS)


func _process(delta: float) -> void:
	position = position.lerp(_target_position(), 1.0 - exp(-SMOOTHING * delta))
	refresh_health_bar()
	refresh_attack()
	refresh_animation(delta)
	refresh_visibility()


func _target_position() -> Vector3:
	return Vector3(_unit.position.x, 0.0, _unit.position.y)


func _add_body(size: Vector3) -> void:
	var body: MeshInstance3D = MeshInstance3D.new()
	body.name = "Body"
	body.mesh = ViewStyle.body_mesh(_unit.team, size)
	body.material_override = _flat_material(ViewStyle.team_color(_unit.team), false)
	body.position.y = size.y * HALF
	add_child(body)


func _make_range_ring() -> MeshInstance3D:
	var radius: float = _unit.stats.attack_range
	var torus: TorusMesh = TorusMesh.new()
	torus.outer_radius = radius
	torus.inner_radius = maxf(radius - RING_THICKNESS, 0.0)
	torus.rings = RING_SEGMENTS
	torus.ring_segments = RING_TUBE_EDGES
	var ring: MeshInstance3D = MeshInstance3D.new()
	ring.name = "RangeRing"
	ring.mesh = torus
	ring.material_override = _flat_material(_range_color, false)
	ring.position.y = RING_LIFT
	add_child(ring)
	return ring


func _add_model(scene: PackedScene) -> void:
	_model = HeroModel.new()
	_model.name = "Model"
	add_child(_model)
	_model.bind(scene)
	_model.set_move_speed(_unit.stats.move_speed)


func _add_health_bar() -> void:
	var back: MeshInstance3D = _make_bar_quad("HealthBarBack", ViewStyle.BAR_BACK_COLOR)
	_bar_fill = _make_bar_quad("HealthBarFill", ViewStyle.BAR_FILL_COLOR)
	_bar_fill.position.z = BAR_FILL_FORWARD
	back.position.y = _body_height + BAR_LIFT
	_bar_fill.position.y = _body_height + BAR_LIFT


func _make_bar_quad(node_name: String, color: Color) -> MeshInstance3D:
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(_bar_width, BAR_HEIGHT)
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = quad
	instance.material_override = _flat_material(color, true)
	add_child(instance)
	return instance


func _flat_material(color: Color, is_billboard: bool) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if is_billboard:
		material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		material.billboard_keep_scale = true
	return material
