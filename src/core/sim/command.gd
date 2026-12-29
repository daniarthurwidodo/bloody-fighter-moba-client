@abstract
class_name Command
extends RefCounted
## An order for one unit. Human input and bots send the same commands. The sim applies them
## at the start of a tick. Add a new order by adding a subclass.

var unit: Unit


func _init(target_unit: Unit) -> void:
	unit = target_unit


func is_valid() -> bool:
	return unit != null


@abstract func apply(sim: Sim) -> void
