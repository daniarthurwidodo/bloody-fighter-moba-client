class_name CommandSystem
extends SimSystem
## Applies the commands that were submitted since the last tick. Dead units ignore them.


func run(sim: Sim) -> void:
	for command in sim.take_commands():
		if not command.unit.is_dead():
			command.apply(sim)
