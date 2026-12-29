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
	var target: Unit = TargetSelector.find_target(unit, units)
	if target == null:
		return
	unit.attack(target)
	unit.cooldown_ticks_left = unit.stats.attack_cooldown_ticks
