class_name HeroSpec
extends RefCounted
## The numbers of one generated hero at level 1. Made by `HeroSpecGenerator`.

enum Role { TANK, FIGHTER, ASSASSIN, MAGE, MARKSMAN, SUPPORT }
enum Lane { EXP, GOLD, MID, JUNGLE, ROAM }
enum Specialty { BURST, DAMAGE, POKE, CHASE, CROWD_CONTROL, INITIATOR, GUARD, REGEN, PUSH, REAP }
enum DamageType { PHYSICAL, MAGIC, MIXED }
## Order of the columns in every share table of `HeroSpecData`.
enum Stat { HP, DEFENSE, ATTACK, ATTACK_SPEED, RANGE, MOVE_SPEED, UTILITY }

## Damage reduction scale: damage taken = damage * 120 / (120 + defense).
const DEFENSE_SCALE: float = 120.0

var role: Role = Role.FIGHTER
var lane: Lane = Lane.EXP
var specialties: Array[Specialty] = []
var damage_type: DamageType = DamageType.PHYSICAL
## The seed that made this spec. It is the request seed plus the retries.
var rng_seed: int = 0
## Power the generator aimed for.
var budget: float = 0.0

var max_hp: float = 0.0
var physical_defense: float = 0.0
var magic_defense: float = 0.0
var physical_attack: float = 0.0
var magic_power: float = 0.0
## Attacks per second.
var attack_speed: float = 0.0
var attack_range: float = 0.0
var move_speed: float = 0.0
## Unitless score for skills and crowd control. It becomes real once skills exist (T17).
var utility: float = 0.0


func copy() -> HeroSpec:
	var other: HeroSpec = HeroSpec.new()
	other.role = role
	other.lane = lane
	other.specialties = specialties.duplicate()
	other.damage_type = damage_type
	other.rng_seed = rng_seed
	other.budget = budget
	other.max_hp = max_hp
	other.physical_defense = physical_defense
	other.magic_defense = magic_defense
	other.physical_attack = physical_attack
	other.magic_power = magic_power
	other.attack_speed = attack_speed
	other.attack_range = attack_range
	other.move_speed = move_speed
	other.utility = utility
	return other


func attack_type() -> UnitStats.AttackType:
	return UnitStats.attack_type_for_range(attack_range)


func ehp_physical() -> float:
	return max_hp * (DEFENSE_SCALE + physical_defense) / DEFENSE_SCALE


func ehp_magic() -> float:
	return max_hp * (DEFENSE_SCALE + magic_defense) / DEFENSE_SCALE


## Gold-like price of the stats above the free baseline. Both attack types count as one attack stat.
func power() -> float:
	var price: PackedFloat64Array = HeroSpecData.STAT_PRICE
	var base: PackedFloat64Array = HeroSpecData.STAT_BASE
	return (
		(max_hp - base[Stat.HP]) * price[Stat.HP]
		+ (physical_defense + magic_defense - base[Stat.DEFENSE]) * price[Stat.DEFENSE]
		+ (physical_attack + magic_power - base[Stat.ATTACK]) * price[Stat.ATTACK]
		+ (attack_speed - base[Stat.ATTACK_SPEED]) * price[Stat.ATTACK_SPEED]
		+ (attack_range - base[Stat.RANGE]) * price[Stat.RANGE]
		+ (move_speed - base[Stat.MOVE_SPEED]) * price[Stat.MOVE_SPEED]
		+ (utility - base[Stat.UTILITY]) * price[Stat.UTILITY]
	)
