class_name CombatSystem
extends SimSystem
## Each tick: count cooldowns down, then let ready units hit their target.


func run(sim: Sim) -> void:
	for unit in sim.units:
		_run_unit(unit, sim.units)


func _run_unit(unit: Unit, units: Array[Unit]) -> void:
	if unit.is_dead():
		return
	unit.cooldown_ticks_left = maxi(unit.cooldown_ticks_left - 1, 0)
	if unit.cooldown_ticks_left > 0:
		return
	var target: Unit = _choose_target(unit, units)
	if target == null:
		return
	unit.attack(target)
	unit.cooldown_ticks_left = unit.stats.attack_cooldown_ticks
	if target.is_dead() and unit.focus_target == target:
		unit.focus_target = null


## An ordered target wins, but only once it is in range. Without an order, use the priority rules.
func _choose_target(unit: Unit, units: Array[Unit]) -> Unit:
	var focus: Unit = TargetSelector.valid_focus(unit, units)
	if focus == null:
		return TargetSelector.find_target(unit, units)
	return focus if unit.distance_to(focus) <= unit.stats.attack_range else null
