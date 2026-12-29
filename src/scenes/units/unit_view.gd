class_name UnitView
extends Node3D
## Draws one core unit: body, health bar, smooth movement. Holds no game state.

const SMOOTHING: float = 15.0
const MIN_BAR_WIDTH: float = 1.6
const BAR_HEIGHT: float = 0.18
const BAR_LIFT: float = 0.6
const BAR_FILL_FORWARD: float = 0.01
const HALF: float = 0.5

var _unit: Unit
var _body_height: float = 0.0
var _bar_width: float = MIN_BAR_WIDTH
var _bar_fill: MeshInstance3D


func bind(unit: Unit) -> void:
	_unit = unit
	var size: Vector3 = ViewStyle.body_size(unit.stats.kind)
	_body_height = size.y
	_bar_width = maxf(size.x, MIN_BAR_WIDTH)
	_add_body(size)
	_add_health_bar()
	position = _target_position()
	refresh_health_bar()


func body_height() -> float:
	return _body_height


func refresh_health_bar() -> void:
	var ratio: float = float(_unit.hp) / _unit.stats.max_hp
	_bar_fill.scale.x = ratio
	_bar_fill.position.x = -(1.0 - ratio) * _bar_width * HALF


func refresh_visibility() -> void:
	visible = not _unit.is_dead()


func _process(delta: float) -> void:
	position = position.lerp(_target_position(), 1.0 - exp(-SMOOTHING * delta))
	refresh_health_bar()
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
