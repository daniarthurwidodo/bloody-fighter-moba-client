class_name MoveCommand
extends Command
## "Steer this unit this way." Zero direction means stop moving.

var direction: Vector2


func _init(target_unit: Unit, move_direction: Vector2) -> void:
	super(target_unit)
	direction = move_direction


func apply(_sim: Sim) -> void:
	unit.set_move_direction(direction)
