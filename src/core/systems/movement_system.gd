class_name MovementSystem
extends SimSystem
## Units with a steering direction (heroes) move by it. A unit with an attack order walks to its target.
## Others walk their path.
## A path walker with a target in range stands still.


func run(sim: Sim) -> void:
	for unit in sim.units:
		_move_unit(unit, sim.units)


func _move_unit(unit: Unit, units: Array[Unit]) -> void:
	if unit.is_dead() or unit.is_structure():
		return
	if unit.move_direction != Vector2.ZERO:
		unit.position = LaneData.clamp_to_platform(unit.position + unit.move_direction * _step_length(unit))
		return
	var focus: Unit = TargetSelector.valid_focus(unit, units)
	if focus != null:
		_chase(unit, focus)
		return
	_follow_path(unit, units)


## Walk toward the ordered target, and stop as soon as it is in range.
func _chase(unit: Unit, focus: Unit) -> void:
	var gap: float = unit.distance_to(focus) - unit.stats.attack_range
	if gap <= 0.0:
		return
	unit.position += unit.position.direction_to(focus.position) * minf(gap, _step_length(unit))


func _follow_path(unit: Unit, units: Array[Unit]) -> void:
	if unit.path_index >= unit.path.size() or TargetSelector.find_target(unit, units) != null:
		return
	var waypoint: Vector2 = unit.path[unit.path_index]
	var step: float = _step_length(unit)
	if unit.position.distance_to(waypoint) <= step:
		unit.position = waypoint
		unit.path_index += 1
		return
	unit.position += unit.position.direction_to(waypoint) * step


func _step_length(unit: Unit) -> float:
	return unit.stats.move_speed / GameData.TICKS_PER_SECOND
