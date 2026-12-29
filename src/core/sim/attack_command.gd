class_name AttackCommand
extends Command
## "Attack this unit." The unit walks into range, then hits only this target.
## It is ignored if the target is not a legal target (a friend, dead, or protected).

var target: Unit


func _init(attacker: Unit, attack_target: Unit) -> void:
	super(attacker)
	target = attack_target


func is_valid() -> bool:
	return super() and target != null


func apply(sim: Sim) -> void:
	if CombatRules.can_attack(unit, target, sim.units):
		unit.focus_target = target
