extends GutTest

const Factory = preload("res://tests/helpers/unit_factory.gd")

const TOWER_RANK: int = 1
const INSIDE_RANGE: float = 2.0
const IN_WARNING_BAND: float = Factory.DEFAULT_RANGE + TowerWarning.SHOW_MARGIN - 1.0
const FAR_AWAY: float = Factory.DEFAULT_RANGE + TowerWarning.SHOW_MARGIN + 1.0


func test_enemy_tower_is_near_when_hero_is_in_its_range() -> void:
	assert_true(TowerWarning.is_near(_hero_at(INSIDE_RANGE), _tower(Team.Id.RED)))


func test_enemy_tower_is_near_in_the_warning_band_outside_its_range() -> void:
	assert_true(TowerWarning.is_near(_hero_at(IN_WARNING_BAND), _tower(Team.Id.RED)))


func test_enemy_tower_is_not_near_when_hero_is_far() -> void:
	assert_false(TowerWarning.is_near(_hero_at(FAR_AWAY), _tower(Team.Id.RED)))


func test_own_tower_is_never_near() -> void:
	assert_false(TowerWarning.is_near(_hero_at(INSIDE_RANGE), _tower(Team.Id.BLUE)))


func test_nothing_is_near_a_dead_hero() -> void:
	var hero: Unit = _hero_at(INSIDE_RANGE)
	hero.take_damage(hero.hp)
	assert_false(TowerWarning.is_near(hero, _tower(Team.Id.RED)))


func test_non_tower_is_never_near() -> void:
	var minion: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, Vector2.ZERO)
	assert_false(TowerWarning.is_near(_hero_at(INSIDE_RANGE), minion))


func test_tower_targets_hero_after_hitting_it_while_hero_is_in_range() -> void:
	var tower: Unit = _tower(Team.Id.RED)
	var hero: Unit = _hero_at(INSIDE_RANGE)
	tower.attack(hero)
	assert_true(TowerWarning.is_targeting(tower, hero))


func test_tower_does_not_target_hero_when_it_last_hit_something_else() -> void:
	var tower: Unit = _tower(Team.Id.RED)
	var hero: Unit = _hero_at(INSIDE_RANGE)
	tower.attack(Factory.make(Team.Id.BLUE, UnitStats.Kind.MINION, Vector2.ZERO))
	assert_false(TowerWarning.is_targeting(tower, hero))


func test_tower_stops_targeting_hero_once_it_leaves_the_range() -> void:
	var tower: Unit = _tower(Team.Id.RED)
	var hero: Unit = _hero_at(INSIDE_RANGE)
	tower.attack(hero)
	hero.position = Vector2(FAR_AWAY, 0.0)
	assert_false(TowerWarning.is_targeting(tower, hero))


func test_tower_that_never_attacked_targets_nobody() -> void:
	assert_false(TowerWarning.is_targeting(_tower(Team.Id.RED), _hero_at(INSIDE_RANGE)))


func _tower(team: Team.Id) -> Unit:
	return Factory.make_tower(team, Vector2.ZERO, TOWER_RANK)


func _hero_at(distance: float) -> Unit:
	return Factory.make_hero(Team.Id.BLUE, Vector2(distance, 0.0))
