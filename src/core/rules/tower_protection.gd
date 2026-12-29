class_name TowerProtection
extends ProtectionRule
## A tower is safe while a tower closer to the enemy (lower rank) of its team lives.


func is_protected(target: Unit, units: Array[Unit]) -> bool:
	return ProtectionRule.has_living_tower_below(units, target.team, target.stats.tower_rank)
