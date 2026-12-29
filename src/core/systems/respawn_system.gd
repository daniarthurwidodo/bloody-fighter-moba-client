class_name RespawnSystem
extends SimSystem
## Counts down for dead units that respawn, and brings them back.


func run(sim: Sim) -> void:
	for unit in sim.units:
		if unit.is_dead() and unit.can_respawn():
			_count_down(unit)


func _count_down(unit: Unit) -> void:
	unit.respawn_ticks_left = maxi(unit.respawn_ticks_left - 1, 0)
	if unit.respawn_ticks_left == 0:
		unit.respawn()
