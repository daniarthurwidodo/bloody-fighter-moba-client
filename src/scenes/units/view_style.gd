class_name ViewStyle
extends RefCounted
## Look of units. Blue is round, red is angular, so teams differ by shape and not only by color.

const BLUE_COLOR: Color = Color(0.2, 0.5, 1.0)
const RED_COLOR: Color = Color(1.0, 0.3, 0.25)
const HERO_MODEL_PATH: String = "res://src/assets/characters/male/Male_Anim.glb"
const RANGE_RING_COLOR: Color = Color(1.0, 1.0, 1.0, 0.8)
const TOWER_RING_SAFE_COLOR: Color = Color(1.0, 0.85, 0.2, 0.8)
const TOWER_RING_DANGER_COLOR: Color = Color(1.0, 0.1, 0.1, 0.9)
const PROJECTILE_COLOR: Color = Color(1.0, 0.55, 0.1)
const BAR_BACK_COLOR: Color = Color(0.1, 0.1, 0.1)
const BAR_FILL_COLOR: Color = Color(0.3, 0.9, 0.3)

const BODY_SIZES: Dictionary = {
	UnitStats.Kind.MINION: Vector3(1.0, 1.6, 1.0),
	UnitStats.Kind.TOWER: Vector3(2.0, 6.0, 2.0),
	UnitStats.Kind.BASE: Vector3(7.0, 3.0, 7.0),
	UnitStats.Kind.HERO: Vector3(1.4, 2.4, 1.4),
}


static func body_size(kind: UnitStats.Kind) -> Vector3:
	return BODY_SIZES[kind]


static func team_color(team: Team.Id) -> Color:
	return BLUE_COLOR if team == Team.Id.BLUE else RED_COLOR


static func body_mesh(team: Team.Id, size: Vector3) -> Mesh:
	if team == Team.Id.BLUE:
		var round_mesh: CylinderMesh = CylinderMesh.new()
		round_mesh.top_radius = size.x / 2.0
		round_mesh.bottom_radius = size.x / 2.0
		round_mesh.height = size.y
		return round_mesh
	var angular_mesh: BoxMesh = BoxMesh.new()
	angular_mesh.size = size
	return angular_mesh
