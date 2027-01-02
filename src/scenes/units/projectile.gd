class_name Projectile
extends Node3D
## A bullet that flies from a shooter to a unit and then removes itself. Draws only, deals no damage.

const SPEED: float = 40.0
const TARGET_HEIGHT: float = 1.2
const RADIUS: float = 0.3
const LOG_TAG: String = "projectile"

var _target: Unit


func launch(start: Vector3, target: Unit) -> void:
	if target == null:
		Log.error(LOG_TAG, "launched without a target")
		queue_free()
		return
	_target = target
	position = start
	add_child(_make_mesh())


func step(delta: float) -> void:
	if _target == null:
		return
	var goal: Vector3 = Vector3(_target.position.x, TARGET_HEIGHT, _target.position.y)
	var reach: float = SPEED * delta
	if position.distance_to(goal) <= reach:
		position = goal
		queue_free()
		return
	position = position.move_toward(goal, reach)


func _process(delta: float) -> void:
	step(delta)


func _make_mesh() -> MeshInstance3D:
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = RADIUS
	sphere.height = RADIUS * 2.0
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = ViewStyle.PROJECTILE_COLOR
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = sphere
	instance.material_override = material
	return instance
