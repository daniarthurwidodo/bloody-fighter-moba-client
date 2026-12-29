class_name CleanupSystem
extends SimSystem
## Removes dead units from the sim. Units that respawn stay.


func run(sim: Sim) -> void:
	sim.units = sim.units.filter(func(unit: Unit) -> bool: return unit.can_respawn() or not unit.is_dead())
