extends GutTest

const MAX_HP: int = 100
const DAMAGE: int = 30
const ATTACK_RANGE: float = 5.0
const COOLDOWN_TICKS: int = 10
const MOVE_SPEED: float = 2.0
const START_POSITION: Vector2 = Vector2(3.0, 4.0)
const BIG_DAMAGE: int = 1000
const NEGATIVE_DAMAGE: int = -5

var _errors: Array = []


func before_each() -> void:
	Log.reset()
	_errors = []
	Log.sink = func(level: int, _tag: String, _message: String) -> void:
		if level == Log.Level.ERROR:
			_errors.append(level)


func after_each() -> void:
	Log.reset()


func test_new_unit_has_team_position_and_full_hp() -> void:
	var unit: Unit = _make_unit(Team.Id.BLUE)
	assert_eq(unit.team, Team.Id.BLUE)
	assert_eq(unit.position, START_POSITION)
	assert_eq(unit.hp, MAX_HP)
	assert_false(unit.is_dead())


func test_new_unit_keeps_all_stats() -> void:
	var unit: Unit = _make_unit(Team.Id.RED)
	assert_eq(unit.stats.max_hp, MAX_HP)
	assert_eq(unit.stats.attack_damage, DAMAGE)
	assert_eq(unit.stats.attack_range, ATTACK_RANGE)
	assert_eq(unit.stats.attack_cooldown_ticks, COOLDOWN_TICKS)
	assert_eq(unit.stats.move_speed, MOVE_SPEED)


func test_attack_remembers_its_target() -> void:
	var attacker: Unit = _make_unit(Team.Id.BLUE)
	var target: Unit = _make_unit(Team.Id.RED)
	attacker.attack(target)
	assert_eq(attacker.last_target, target)


func test_attack_lowers_target_hp_by_attack_damage() -> void:
	var attacker: Unit = _make_unit(Team.Id.BLUE)
	var target: Unit = _make_unit(Team.Id.RED)
	attacker.attack(target)
	assert_eq(target.hp, MAX_HP - DAMAGE)


func test_hp_never_goes_below_zero() -> void:
	var unit: Unit = _make_unit(Team.Id.RED)
	unit.take_damage(BIG_DAMAGE)
	assert_eq(unit.hp, 0)
	assert_true(unit.is_dead())


func test_negative_damage_is_rejected_and_logged() -> void:
	var unit: Unit = _make_unit(Team.Id.RED)
	unit.take_damage(NEGATIVE_DAMAGE)
	assert_eq(unit.hp, MAX_HP)
	assert_eq(_errors.size(), 1)


func _make_unit(team: Team.Id) -> Unit:
	var stats: UnitStats = UnitStats.new()
	stats.max_hp = MAX_HP
	stats.attack_damage = DAMAGE
	stats.attack_range = ATTACK_RANGE
	stats.attack_cooldown_ticks = COOLDOWN_TICKS
	stats.move_speed = MOVE_SPEED
	return Unit.new(team, START_POSITION, stats)
