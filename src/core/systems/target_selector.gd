class_name TargetSelector
extends RefCounted
## Picks who a unit would attack now. The only change it makes: it drops a focus target that is no longer legal.


## The target the player ordered, if it is still a legal target. Otherwise clears the order and gives null.
static func valid_focus(attacker: Unit, units: Array[Unit]) -> Unit:
	var focus: Unit = attacker.focus_target
	if focus == null:
		return null
	if CombatRules.can_attack(attacker, focus, units):
		return focus
	attacker.focus_target = null
	return null


## Lowest kind first (see `UnitStats.Kind`), then closest. Ties keep list order.
static func find_target(attacker: Unit, units: Array[Unit]) -> Unit:
	var best: Unit = null
	for candidate in units:
		if not _is_valid_target(attacker, candidate, units):
			continue
		if best == null or _is_better_target(attacker, candidate, best):
			best = candidate
	return best


static func _is_valid_target(attacker: Unit, candidate: Unit, units: Array[Unit]) -> bool:
	if attacker.distance_to(candidate) > attacker.stats.attack_range:
		return false
	return CombatRules.can_attack(attacker, candidate, units)


static func _is_better_target(attacker: Unit, candidate: Unit, best: Unit) -> bool:
	if candidate.stats.kind != best.stats.kind:
		return candidate.stats.kind < best.stats.kind
	return attacker.distance_to(candidate) < attacker.distance_to(best)
