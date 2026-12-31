class_name HeroSpecData
extends RefCounted
## Tables for `HeroSpecGenerator`. Design numbers from `docs/gdd/09-hero-research.md`, not measured data.
## Every share row has one column per `HeroSpec.Stat`: HP, Defense, Attack, Attack speed, Range, Move speed, Utility.

## Power of a mid hero at level 1. Prices below make a fighter come out near the draft fighter (HP 800, attack 60).
const BASE_BUDGET: float = 1000.0
## A mixed hero pays 10% of its budget, because enemies cannot counter it with one defense type.
const MIXED_BUDGET_FACTOR: float = 0.9
const MIXED_PHYSICAL_SHARE: float = 0.6
const MAX_SPECIALTIES: int = 2
## Most that the tilts of all specialties may move one stat share.
const MAX_TILT_PER_STAT: float = 0.15
## Each share moves by up to this fraction of itself when a seed is applied.
const SHARE_JITTER: float = 0.25
const POWER_TOLERANCE: float = 0.05
const MIN_LANE_FIT: float = 0.5
const MAX_ATTEMPTS: int = 10

## Free part of each stat. It costs no power. Attack, defense and utility are totals over both types.
const STAT_BASE: PackedFloat64Array = [400.0, 0.0, 20.0, 0.6, 1.5, 7.0, 0.0]
## Power per point above the base.
const STAT_PRICE: PackedFloat64Array = [0.55, 2.5, 6.25, 136.0, 50.0, 65.0, 5.0]
const STAT_MAX: PackedFloat64Array = [2500.0, 300.0, 250.0, 3.5, 12.0, 12.0, 100.0]

const ROLE_SHARES: Dictionary = {
	HeroSpec.Role.TANK: [0.30, 0.25, 0.05, 0.05, 0.05, 0.10, 0.20],
	HeroSpec.Role.FIGHTER: [0.22, 0.15, 0.25, 0.10, 0.05, 0.13, 0.10],
	HeroSpec.Role.ASSASSIN: [0.12, 0.05, 0.33, 0.10, 0.05, 0.25, 0.10],
	HeroSpec.Role.MAGE: [0.10, 0.05, 0.35, 0.05, 0.20, 0.10, 0.15],
	HeroSpec.Role.MARKSMAN: [0.10, 0.05, 0.30, 0.30, 0.15, 0.05, 0.05],
	HeroSpec.Role.SUPPORT: [0.20, 0.15, 0.05, 0.05, 0.10, 0.15, 0.30],
}

## Added to the role shares. Each row sums to 0, so a specialty moves power and never adds it.
const SPECIALTY_TILT: Dictionary = {
	HeroSpec.Specialty.BURST: [-0.05, -0.05, 0.10, 0.0, 0.0, 0.0, 0.0],
	HeroSpec.Specialty.DAMAGE: [0.0, -0.05, 0.05, 0.05, 0.0, 0.0, -0.05],
	HeroSpec.Specialty.POKE: [-0.05, 0.0, 0.0, 0.0, 0.10, -0.05, 0.0],
	HeroSpec.Specialty.CHASE: [0.0, -0.05, 0.0, 0.0, 0.0, 0.10, -0.05],
	HeroSpec.Specialty.CROWD_CONTROL: [0.0, 0.0, -0.05, -0.05, 0.0, 0.0, 0.10],
	HeroSpec.Specialty.INITIATOR: [0.05, 0.05, -0.10, -0.05, 0.0, 0.0, 0.05],
	HeroSpec.Specialty.GUARD: [0.05, 0.10, -0.10, -0.05, 0.0, 0.0, 0.0],
	HeroSpec.Specialty.REGEN: [0.05, 0.0, -0.10, 0.0, -0.05, 0.0, 0.10],
	HeroSpec.Specialty.PUSH: [-0.05, 0.0, 0.0, 0.05, 0.05, 0.0, -0.05],
	HeroSpec.Specialty.REAP: [-0.05, -0.05, 0.05, 0.0, 0.0, 0.05, 0.0],
}

const ALLOWED_SPECIALTIES: Dictionary = {
	HeroSpec.Role.TANK: [HeroSpec.Specialty.GUARD, HeroSpec.Specialty.INITIATOR, HeroSpec.Specialty.CROWD_CONTROL, HeroSpec.Specialty.REGEN],
	HeroSpec.Role.FIGHTER: [HeroSpec.Specialty.DAMAGE, HeroSpec.Specialty.BURST, HeroSpec.Specialty.CHASE, HeroSpec.Specialty.INITIATOR, HeroSpec.Specialty.PUSH, HeroSpec.Specialty.REAP, HeroSpec.Specialty.CROWD_CONTROL],
	HeroSpec.Role.ASSASSIN: [HeroSpec.Specialty.BURST, HeroSpec.Specialty.CHASE, HeroSpec.Specialty.REAP, HeroSpec.Specialty.DAMAGE],
	HeroSpec.Role.MAGE: [HeroSpec.Specialty.BURST, HeroSpec.Specialty.POKE, HeroSpec.Specialty.CROWD_CONTROL, HeroSpec.Specialty.PUSH, HeroSpec.Specialty.REGEN],
	HeroSpec.Role.MARKSMAN: [HeroSpec.Specialty.DAMAGE, HeroSpec.Specialty.PUSH, HeroSpec.Specialty.POKE],
	HeroSpec.Role.SUPPORT: [HeroSpec.Specialty.GUARD, HeroSpec.Specialty.REGEN, HeroSpec.Specialty.CROWD_CONTROL, HeroSpec.Specialty.INITIATOR, HeroSpec.Specialty.POKE],
}

const DEFAULT_DAMAGE_TYPE: Dictionary = {
	HeroSpec.Role.TANK: HeroSpec.DamageType.PHYSICAL,
	HeroSpec.Role.FIGHTER: HeroSpec.DamageType.PHYSICAL,
	HeroSpec.Role.ASSASSIN: HeroSpec.DamageType.PHYSICAL,
	HeroSpec.Role.MAGE: HeroSpec.DamageType.MAGIC,
	HeroSpec.Role.MARKSMAN: HeroSpec.DamageType.PHYSICAL,
	HeroSpec.Role.SUPPORT: HeroSpec.DamageType.MAGIC,
}

const ALLOWED_DAMAGE_TYPES: Dictionary = {
	HeroSpec.Role.TANK: [HeroSpec.DamageType.PHYSICAL],
	HeroSpec.Role.FIGHTER: [HeroSpec.DamageType.PHYSICAL, HeroSpec.DamageType.MAGIC, HeroSpec.DamageType.MIXED],
	HeroSpec.Role.ASSASSIN: [HeroSpec.DamageType.PHYSICAL, HeroSpec.DamageType.MAGIC, HeroSpec.DamageType.MIXED],
	HeroSpec.Role.MAGE: [HeroSpec.DamageType.MAGIC],
	HeroSpec.Role.MARKSMAN: [HeroSpec.DamageType.PHYSICAL],
	HeroSpec.Role.SUPPORT: [HeroSpec.DamageType.MAGIC],
}

## How much each lane values each stat. A hero fits a lane by the cosine of its shares and this row.
const LANE_WEIGHTS: Dictionary = {
	HeroSpec.Lane.EXP: [0.25, 0.20, 0.20, 0.05, 0.00, 0.10, 0.20],
	HeroSpec.Lane.GOLD: [0.05, 0.05, 0.30, 0.30, 0.20, 0.05, 0.05],
	HeroSpec.Lane.MID: [0.10, 0.05, 0.30, 0.05, 0.25, 0.10, 0.15],
	HeroSpec.Lane.JUNGLE: [0.15, 0.05, 0.30, 0.10, 0.00, 0.30, 0.10],
	HeroSpec.Lane.ROAM: [0.25, 0.20, 0.05, 0.00, 0.05, 0.15, 0.30],
}
