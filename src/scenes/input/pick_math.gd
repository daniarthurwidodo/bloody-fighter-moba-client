class_name PickMath
extends RefCounted
## Pure math to turn a mouse click into a point on the ground and then into an enemy unit.

const PICK_MARGIN: float = 1.0
const HALF: float = 0.5


## Where a camera ray meets the ground (y = 0), as (x, z). Null if it never does.
static func ground_point(ray_origin: Vector3, ray_direction: Vector3) -> Variant:
	var hit: Variant = Plane(Vector3.UP, 0.0).intersects_ray(ray_origin, ray_direction)
	if hit == null:
		return null
	return Vector2(hit.x, hit.z)


## The nearest living enemy of `team` whose body (plus a margin) covers `point`. Null if none.
static func pick_enemy(point: Vector2, units: Array[Unit], team: Team.Id) -> Unit:
	var best: Unit = null
	var best_distance: float = INF
	for unit in units:
		if unit.team == team or unit.is_dead():
			continue
		var distance: float = unit.position.distance_to(point)
		if distance <= _pick_radius(unit) and distance < best_distance:
			best = unit
			best_distance = distance
	return best


static func _pick_radius(unit: Unit) -> float:
	return ViewStyle.body_size(unit.stats.kind).x * HALF + PICK_MARGIN
