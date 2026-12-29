class_name HealSystem
extends SimSystem
## Units with base healing recover HP while they stand at their own base.


func run(sim: Sim) -> void:
	for unit in sim.units:
		if _can_heal_now(unit):
			unit.heal(unit.stats.base_heal_per_tick)


func _can_heal_now(unit: Unit) -> bool:
	if unit.is_dead() or unit.stats.base_heal_per_tick <= 0:
		return false
	return unit.position.distance_to(LaneData.base_position(unit.team)) <= GameData.BASE_HEAL_RADIUS
