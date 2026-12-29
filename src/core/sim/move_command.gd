class_name MoveCommand
extends RefCounted
## "Move this unit this way." Human input and bots both send this. Zero direction means stop.

var unit: Unit
var direction: Vector2


func _init(target_unit: Unit, move_direction: Vector2) -> void:
	unit = target_unit
	direction = move_direction
