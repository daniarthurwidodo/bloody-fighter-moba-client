class_name BotSystem
extends SimSystem
## Asks the brain of every bot unit what to do and submits its command. Runs first.

var _brains: Dictionary = {}


func run(sim: Sim) -> void:
	for unit in sim.units:
		if unit.is_bot:
			sim.submit(_brain_for(unit).decide(sim.units))


func state_of(unit: Unit) -> BotState.Id:
	return _brain_for(unit).state_id


func _brain_for(unit: Unit) -> BotBrain:
	if not _brains.has(unit):
		_brains[unit] = BotBrain.new(unit)
	return _brains[unit]
