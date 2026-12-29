extends RefCounted
## Builds units for tests. Load with preload, call the static functions.

const DEFAULT_HP: int = 100
const DEFAULT_DAMAGE: int = 10
const DEFAULT_RANGE: float = 5.0
const DEFAULT_COOLDOWN_TICKS: int = 3
const DEFAULT_SPEED: float = 2.0


static func make(team: Team.Id, kind: UnitStats.Kind, position: Vector2) -> Unit:
	return Unit.new(team, position, make_stats(kind))


static func make_stats(kind: UnitStats.Kind) -> UnitStats:
	var stats: UnitStats = UnitStats.new()
	stats.kind = kind
	stats.max_hp = DEFAULT_HP
	stats.attack_damage = DEFAULT_DAMAGE
	stats.attack_range = DEFAULT_RANGE
	stats.attack_cooldown_ticks = DEFAULT_COOLDOWN_TICKS
	stats.move_speed = 0.0 if kind != UnitStats.Kind.MINION else DEFAULT_SPEED
	return stats


static func make_tower(team: Team.Id, position: Vector2, rank: int) -> Unit:
	var tower: Unit = make(team, UnitStats.Kind.TOWER, position)
	tower.stats.tower_rank = rank
	return tower


const HERO_HP: int = 800
const HERO_RESPAWN_TICKS: int = 5
const HERO_SPEED: float = 6.0


static func make_hero(team: Team.Id, position: Vector2) -> Unit:
	var stats: UnitStats = make_stats(UnitStats.Kind.HERO)
	stats.max_hp = HERO_HP
	stats.move_speed = HERO_SPEED
	stats.respawn_ticks = HERO_RESPAWN_TICKS
	return Unit.new(team, position, stats)
