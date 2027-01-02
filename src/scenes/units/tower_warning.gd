class_name TowerWarning
extends RefCounted
## Decides when an enemy tower shows its range ring and when it counts as shooting the hero.

## The ring shows this far outside the tower range, so the player sees it before walking in.
const SHOW_MARGIN: float = 6.0


static func is_near(hero: Unit, tower: Unit) -> bool:
	if hero.is_dead() or tower.stats.kind != UnitStats.Kind.TOWER or tower.team == hero.team:
		return false
	return hero.distance_to(tower) <= tower.stats.attack_range + SHOW_MARGIN


static func is_targeting(tower: Unit, hero: Unit) -> bool:
	if tower.last_target != hero or hero.is_dead():
		return false
	return tower.distance_to(hero) <= tower.stats.attack_range
