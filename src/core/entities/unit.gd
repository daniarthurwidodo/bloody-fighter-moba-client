class_name Unit
extends RefCounted
## One fighting thing on the map. Position is on the ground plane (x, z).

const LOG_TAG: String = "unit"

var team: Team.Id
var position: Vector2
var stats: UnitStats
## Read-only from outside. Change it with `take_damage` and `respawn`.
var hp: int:
	get:
		return _hp
var _hp: int
var spawn_position: Vector2
var respawn_ticks_left: int = 0
var cooldown_ticks_left: int = 0
## Minions: points to walk, and the index of the next one.
var path: PackedVector2Array = PackedVector2Array()
var path_index: int = 0
## Heroes: where the player or bot is steering, length 0 to 1. Zero means standing still.
var move_direction: Vector2 = Vector2.ZERO
var is_bot: bool = false
## Heroes: the unit the player ordered us to attack. The hero hits only this one while it is a legal target.
var focus_target: Unit
## The unit this one hit last. Read-only from outside: `attack` sets it. Views read it to face the target.
var last_target: Unit:
	get:
		return _last_target
var _last_target: Unit


func _init(unit_team: Team.Id, start_position: Vector2, unit_stats: UnitStats) -> void:
	team = unit_team
	position = start_position
	spawn_position = start_position
	stats = unit_stats
	_hp = unit_stats.max_hp


func attack(target: Unit) -> void:
	_last_target = target
	target.take_damage(DamageRules.damage_dealt(stats, target.stats))


func take_damage(amount: int) -> void:
	if amount < 0:
		Log.error(LOG_TAG, "negative damage rejected: %d" % amount)
		return
	var was_alive: bool = not is_dead()
	_hp = maxi(_hp - amount, 0)
	if was_alive and is_dead():
		respawn_ticks_left = stats.respawn_ticks


func is_dead() -> bool:
	return hp <= 0


func set_move_direction(direction: Vector2) -> void:
	if direction != Vector2.ZERO:
		focus_target = null
	move_direction = direction.limit_length(1.0)


func is_structure() -> bool:
	return stats.kind == UnitStats.Kind.TOWER or stats.kind == UnitStats.Kind.BASE


func distance_to(other: Unit) -> float:
	return position.distance_to(other.position)


func hp_ratio() -> float:
	return float(_hp) / stats.max_hp


func heal(amount: int) -> void:
	if amount < 0:
		Log.error(LOG_TAG, "negative heal rejected: %d" % amount)
		return
	if not is_dead():
		_hp = mini(_hp + amount, stats.max_hp)


func can_respawn() -> bool:
	return stats.respawn_ticks > 0


func respawn() -> void:
	_hp = stats.max_hp
	position = spawn_position
	cooldown_ticks_left = 0
	move_direction = Vector2.ZERO
	focus_target = null
