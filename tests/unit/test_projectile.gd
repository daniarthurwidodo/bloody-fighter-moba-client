extends GutTest

const Factory = preload("res://tests/helpers/unit_factory.gd")

const EPSILON: float = 0.0001
const START: Vector3 = Vector3(0.0, 5.0, 0.0)
const TARGET_POSITION: Vector2 = Vector2(10.0, 0.0)
const SMALL_STEP_SECONDS: float = 0.01
const LONG_STEP_SECONDS: float = 10.0


func test_projectile_starts_at_the_launch_point() -> void:
	var bullet: Projectile = _launch()
	assert_eq(bullet.position, START)


func test_projectile_moves_toward_the_target() -> void:
	var bullet: Projectile = _launch()
	var before: float = bullet.position.distance_to(_target_point())
	bullet.step(SMALL_STEP_SECONDS)
	assert_lt(bullet.position.distance_to(_target_point()), before)


func test_projectile_is_not_removed_before_it_arrives() -> void:
	var bullet: Projectile = _launch()
	bullet.step(SMALL_STEP_SECONDS)
	assert_false(bullet.is_queued_for_deletion())


func test_projectile_is_removed_when_it_arrives() -> void:
	var bullet: Projectile = _launch()
	bullet.step(LONG_STEP_SECONDS)
	assert_true(bullet.is_queued_for_deletion())


func test_projectile_follows_a_moving_target() -> void:
	var target: Unit = Factory.make_hero(Team.Id.BLUE, TARGET_POSITION)
	var bullet: Projectile = Projectile.new()
	add_child_autofree(bullet)
	bullet.launch(START, target)
	target.position = -TARGET_POSITION
	bullet.step(SMALL_STEP_SECONDS)
	assert_lt(bullet.position.x, START.x)


func _launch() -> Projectile:
	var bullet: Projectile = Projectile.new()
	add_child_autofree(bullet)
	bullet.launch(START, Factory.make_hero(Team.Id.BLUE, TARGET_POSITION))
	return bullet


func _target_point() -> Vector3:
	return Vector3(TARGET_POSITION.x, Projectile.TARGET_HEIGHT, TARGET_POSITION.y)
