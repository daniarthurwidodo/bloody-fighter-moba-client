class_name BaseProtection
extends ProtectionRule
## A base is safe while any tower of its team lives.

const ANY_RANK: int = 1 << 30


func is_protected(target: Unit, units: Array[Unit]) -> bool:
	return ProtectionRule.has_living_tower_below(units, target.team, ANY_RANK)
