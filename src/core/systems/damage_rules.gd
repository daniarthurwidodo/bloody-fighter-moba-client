class_name DamageRules
extends RefCounted
## How much of a hit gets through. Damage is physical, magic, or a split of both (mixed).
## Each part is cut by the matching defense of the target: part * 120 / (120 + defense).

## Share of a hit that is physical. The rest is magic.
const PHYSICAL_SHARE: Dictionary = {
	HeroSpec.DamageType.PHYSICAL: 1.0,
	HeroSpec.DamageType.MAGIC: 0.0,
	HeroSpec.DamageType.MIXED: HeroSpecData.MIXED_PHYSICAL_SHARE,
}


## Damage the target loses from one hit. A hit with damage always deals at least 1.
static func damage_dealt(attacker: UnitStats, defender: UnitStats) -> int:
	if attacker.attack_damage <= 0:
		return 0
	var physical: float = attacker.attack_damage * PHYSICAL_SHARE[attacker.damage_type]
	var magic: float = attacker.attack_damage - physical
	var taken: float = _after_defense(physical, defender.physical_defense) + _after_defense(magic, defender.magic_defense)
	return maxi(roundi(taken), 1)


static func _after_defense(damage: float, defense: float) -> float:
	return damage * HeroSpec.DEFENSE_SCALE / (HeroSpec.DEFENSE_SCALE + maxf(defense, 0.0))
