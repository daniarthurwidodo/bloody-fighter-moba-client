@abstract
class_name ProtectionRule
extends RefCounted
## Says if a target cannot be attacked yet. One subclass per kind that has protection.

@abstract func is_protected(target: Unit, units: Array[Unit]) -> bool


## True if `team` has a living tower with a rank lower than `rank_limit`.
static func has_living_tower_below(units: Array[Unit], team: Team.Id, rank_limit: int) -> bool:
	for unit in units:
		if unit.team != team or unit.is_dead():
			continue
		if unit.stats.kind == UnitStats.Kind.TOWER and unit.stats.tower_rank < rank_limit:
			return true
	return false
