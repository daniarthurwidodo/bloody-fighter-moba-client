class_name CombatRules
extends RefCounted
## Who may attack whom. Range and cooldown are not checked here.

static var _protection_rules: Dictionary = {
	UnitStats.Kind.TOWER: TowerProtection.new(),
	UnitStats.Kind.BASE: BaseProtection.new(),
}


static func can_attack(attacker: Unit, target: Unit, units: Array[Unit]) -> bool:
	if attacker.team == target.team or target.is_dead():
		return false
	if attacker.is_structure() and target.is_structure():
		return false
	return not _is_protected(target, units)


## Kinds without a rule (minion, hero) are never protected.
static func _is_protected(target: Unit, units: Array[Unit]) -> bool:
	var rule: ProtectionRule = _protection_rules.get(target.stats.kind)
	return rule != null and rule.is_protected(target, units)
