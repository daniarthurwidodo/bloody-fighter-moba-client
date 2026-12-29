class_name CommandSystem
extends SimSystem
## Applies the move commands that were submitted since the last tick. Runs first.


func run(sim: Sim) -> void:
	for command in sim.take_commands():
		if not command.unit.is_dead():
			command.unit.set_move_direction(command.direction)
