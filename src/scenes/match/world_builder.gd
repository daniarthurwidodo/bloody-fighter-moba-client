class_name WorldBuilder
extends RefCounted
## Adds the scenery of the lane (environment, light, ground) to a scene root.

const GROUND_MARGIN: float = 20.0
const GROUND_DEPTH: float = 16.0
const GROUND_THICKNESS: float = 0.2
const GROUND_COLOR: Color = Color(0.25, 0.4, 0.25)
const BACKGROUND_COLOR: Color = Color(0.08, 0.1, 0.14)
const LIGHT_ROTATION_DEGREES: Vector3 = Vector3(-60.0, -30.0, 0.0)
const AMBIENT_ENERGY: float = 0.6


static func build(root: Node3D, first_x: float, last_x: float) -> void:
	root.add_child(_make_environment())
	root.add_child(_make_light())
	root.add_child(_make_ground(first_x, last_x))


static func _make_environment() -> WorldEnvironment:
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = BACKGROUND_COLOR
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color.WHITE
	environment.ambient_light_energy = AMBIENT_ENERGY
	var holder: WorldEnvironment = WorldEnvironment.new()
	holder.environment = environment
	return holder


static func _make_light() -> DirectionalLight3D:
	var light: DirectionalLight3D = DirectionalLight3D.new()
	light.rotation_degrees = LIGHT_ROTATION_DEGREES
	return light


static func _make_ground(first_x: float, last_x: float) -> MeshInstance3D:
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = Vector3(last_x - first_x + GROUND_MARGIN, GROUND_THICKNESS, GROUND_DEPTH)
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = GROUND_COLOR
	var ground: MeshInstance3D = MeshInstance3D.new()
	ground.mesh = mesh
	ground.material_override = material
	ground.position = Vector3((first_x + last_x) / 2.0, -GROUND_THICKNESS / 2.0, 0.0)
	return ground
