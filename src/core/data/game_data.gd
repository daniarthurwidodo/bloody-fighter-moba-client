class_name GameData
extends RefCounted
## Tunable numbers. Starting values, change here only.

const TICKS_PER_SECOND: int = 20
## The match runs at most this many ticks in one frame to catch up, so a slow frame cannot snowball.
const MAX_TICKS_PER_FRAME: int = 5

## The team the player controls.
const HUMAN_TEAM: Team.Id = Team.Id.BLUE

const FIRST_WAVE_TICK: int = 100
const WAVE_INTERVAL_TICKS: int = 600
const WAVE_MELEE_COUNT: int = 3
const WAVE_RANGED_COUNT: int = 1

const MELEE_MINION_HP: int = 300
const MELEE_MINION_DAMAGE: int = 20
const MELEE_MINION_RANGE: float = 2.0
const MELEE_MINION_COOLDOWN_TICKS: int = 20

const RANGED_MINION_HP: int = 200
const RANGED_MINION_DAMAGE: int = 25
const RANGED_MINION_RANGE: float = 7.0
const RANGED_MINION_COOLDOWN_TICKS: int = 25

const MINION_MOVE_SPEED: float = 5.0

const TOWER_HP: int = 1500
const TOWER_DAMAGE: int = 90
const TOWER_RANGE: float = 10.0
const TOWER_COOLDOWN_TICKS: int = 30

const BASE_HP: int = 3000

## An attack range at or above this is a ranged attack, below it is melee.
const RANGED_MIN_RANGE: float = 3.5

const HERO_HP: int = 800
const HERO_DAMAGE: int = 60
const HERO_RANGE: float = 2.5
const HERO_COOLDOWN_TICKS: int = 15
const HERO_MOVE_SPEED: float = 9.0
const HERO_RESPAWN_TICKS: int = 200
const HERO_BASE_HEAL_PER_TICK: int = 4

## Heal zone around the own base.
const BASE_HEAL_RADIUS: float = 6.0

## Hero bots: retreat below the first ratio, go back at or above the second.
const BOT_RETREAT_HP_RATIO: float = 0.3
const BOT_RESUME_HP_RATIO: float = 0.7
const BOT_ARRIVE_DISTANCE: float = 3.0


static func melee_minion_stats() -> UnitStats:
	var stats: UnitStats = UnitStats.new()
	stats.kind = UnitStats.Kind.MINION
	stats.max_hp = MELEE_MINION_HP
	stats.attack_damage = MELEE_MINION_DAMAGE
	stats.attack_range = MELEE_MINION_RANGE
	stats.attack_cooldown_ticks = MELEE_MINION_COOLDOWN_TICKS
	stats.move_speed = MINION_MOVE_SPEED
	return stats


static func ranged_minion_stats() -> UnitStats:
	var stats: UnitStats = UnitStats.new()
	stats.kind = UnitStats.Kind.MINION
	stats.max_hp = RANGED_MINION_HP
	stats.attack_damage = RANGED_MINION_DAMAGE
	stats.attack_range = RANGED_MINION_RANGE
	stats.attack_cooldown_ticks = RANGED_MINION_COOLDOWN_TICKS
	stats.move_speed = MINION_MOVE_SPEED
	return stats


static func tower_stats(rank: int) -> UnitStats:
	var stats: UnitStats = UnitStats.new()
	stats.kind = UnitStats.Kind.TOWER
	stats.tower_rank = rank
	stats.max_hp = TOWER_HP
	stats.attack_damage = TOWER_DAMAGE
	stats.attack_range = TOWER_RANGE
	stats.attack_cooldown_ticks = TOWER_COOLDOWN_TICKS
	return stats


static func base_stats() -> UnitStats:
	var stats: UnitStats = UnitStats.new()
	stats.kind = UnitStats.Kind.BASE
	stats.max_hp = BASE_HP
	return stats


static func hero_stats() -> UnitStats:
	var stats: UnitStats = UnitStats.new()
	stats.kind = UnitStats.Kind.HERO
	stats.max_hp = HERO_HP
	stats.attack_damage = HERO_DAMAGE
	stats.attack_range = HERO_RANGE
	stats.attack_cooldown_ticks = HERO_COOLDOWN_TICKS
	stats.move_speed = HERO_MOVE_SPEED
	stats.respawn_ticks = HERO_RESPAWN_TICKS
	stats.base_heal_per_tick = HERO_BASE_HEAL_PER_TICK
	return stats


## A hero built from a generated spec. Returns null and logs an error when the spec cannot attack.
static func hero_stats_from_spec(spec: HeroSpec) -> UnitStats:
	if spec.attack_speed <= 0.0:
		Log.error("game_data", "hero spec has no attack speed (role %d, seed %d)" % [spec.role, spec.rng_seed])
		return null
	var stats: UnitStats = hero_stats()
	stats.max_hp = roundi(spec.max_hp)
	stats.attack_damage = roundi(spec.physical_attack + spec.magic_power)
	stats.attack_range = spec.attack_range
	stats.attack_cooldown_ticks = maxi(roundi(TICKS_PER_SECOND / spec.attack_speed), 1)
	stats.move_speed = spec.move_speed
	stats.damage_type = spec.damage_type
	stats.physical_defense = spec.physical_defense
	stats.magic_defense = spec.magic_defense
	return stats
