extends GutTest

const Factory = preload("res://tests/helpers/unit_factory.gd")

const EPSILON: float = 0.0001
const HEIGHT: float = 10.0
const BASE_EDGE_OFFSET: float = 3.0


func test_straight_down_ray_hits_the_ground_below() -> void:
	var point: Variant = PickMath.ground_point(Vector3(4.0, HEIGHT, -2.0), Vector3.DOWN)
	assert_almost_eq((point as Vector2).x, 4.0, EPSILON)
	assert_almost_eq((point as Vector2).y, -2.0, EPSILON)


func test_slanted_ray_hits_further_along() -> void:
	var point: Variant = PickMath.ground_point(Vector3(0.0, HEIGHT, 0.0), Vector3(1.0, -1.0, 0.0).normalized())
	assert_almost_eq((point as Vector2).x, HEIGHT, EPSILON)


func test_upward_ray_hits_nothing() -> void:
	assert_null(PickMath.ground_point(Vector3(0.0, HEIGHT, 0.0), Vector3.UP))


func test_ray_parallel_to_the_ground_hits_nothing() -> void:
	assert_null(PickMath.ground_point(Vector3(0.0, HEIGHT, 0.0), Vector3.RIGHT))


func test_picks_enemy_under_the_point() -> void:
	var enemy: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, Vector2(10.0, 0.0))
	assert_eq(PickMath.pick_enemy(Vector2(10.3, 0.2), [enemy], Team.Id.BLUE), enemy)


func test_picks_nothing_when_far_from_every_enemy() -> void:
	var enemy: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, Vector2(10.0, 0.0))
	assert_null(PickMath.pick_enemy(Vector2(30.0, 0.0), [enemy], Team.Id.BLUE))


func test_ignores_own_team() -> void:
	var friend: Unit = Factory.make(Team.Id.BLUE, UnitStats.Kind.MINION, Vector2.ZERO)
	assert_null(PickMath.pick_enemy(Vector2.ZERO, [friend], Team.Id.BLUE))


func test_ignores_dead_units() -> void:
	var enemy: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, Vector2.ZERO)
	enemy.take_damage(enemy.hp)
	assert_null(PickMath.pick_enemy(Vector2.ZERO, [enemy], Team.Id.BLUE))


func test_picks_the_nearest_of_two_enemies() -> void:
	var near: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, Vector2(0.5, 0.0))
	var far: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, Vector2(-0.8, 0.0))
	assert_eq(PickMath.pick_enemy(Vector2.ZERO, [far, near], Team.Id.BLUE), near)


func test_big_base_can_be_picked_near_its_edge() -> void:
	var base: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.BASE, Vector2.ZERO)
	assert_eq(PickMath.pick_enemy(Vector2(BASE_EDGE_OFFSET, 0.0), [base], Team.Id.BLUE), base)
