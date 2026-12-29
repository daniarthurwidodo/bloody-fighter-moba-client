class_name MovementSystem
extends SimSystem
## Minions walk their path. A minion with a target in range stands still.


func run(sim: Sim) -> void:
	for unit in sim.units:
		_move_unit(unit, sim.units)


func _move_unit(unit: Unit, units: Array[Unit]) -> void:
	if unit.is_dead() or unit.is_structure() or unit.path_index >= unit.path.size():
		return
	if TargetSelector.find_target(unit, units) != null:
		return
	var waypoint: Vector2 = unit.path[unit.path_index]
	var step: float = unit.stats.move_speed / GameData.TICKS_PER_SECOND
	if unit.position.distance_to(waypoint) <= step:
		unit.position = waypoint
		unit.path_index += 1
		return
	unit.position += unit.position.direction_to(waypoint) * step
