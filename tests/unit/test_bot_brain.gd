extends GutTest

const Factory = preload("res://tests/helpers/unit_factory.gd")

const NEAR: Vector2 = Vector2(1.0, 0.0)
const MID_LANE: Vector2 = Vector2(30.0, 0.0)
const HP: int = Factory.HERO_HP
const RETREAT_LEVEL_HP: int = 240
const BELOW_RETREAT_DAMAGE: int = 640
const AT_RETREAT_DAMAGE: int = HP - RETREAT_LEVEL_HP
const HALF_HP: int = 400
const RESUME_HP: int = 560
const EPSILON: float = 0.0001


func test_new_brain_starts_in_push() -> void:
	var brain: BotBrain = BotBrain.new(Factory.make_hero(Team.Id.BLUE, Vector2.ZERO))
	assert_eq(brain.state_id, BotState.Id.PUSH)


func test_blue_bot_pushes_toward_higher_x() -> void:
	var bot: Unit = Factory.make_hero(Team.Id.BLUE, Vector2.ZERO)
	var command: MoveCommand = BotBrain.new(bot).decide([bot])
	assert_almost_eq(command.direction.x, 1.0, EPSILON)
	assert_almost_eq(command.direction.y, 0.0, EPSILON)


func test_red_bot_pushes_toward_lower_x() -> void:
	var bot: Unit = Factory.make_hero(Team.Id.RED, Vector2.ZERO)
	var command: MoveCommand = BotBrain.new(bot).decide([bot])
	assert_almost_eq(command.direction.x, -1.0, EPSILON)


func test_command_is_for_the_bot_unit() -> void:
	var bot: Unit = Factory.make_hero(Team.Id.BLUE, Vector2.ZERO)
	assert_eq(BotBrain.new(bot).decide([bot]).unit, bot)


func test_enemy_in_range_makes_bot_fight_and_stand_still() -> void:
	var bot: Unit = Factory.make_hero(Team.Id.BLUE, Vector2.ZERO)
	var enemy: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, NEAR)
	var brain: BotBrain = BotBrain.new(bot)
	var command: MoveCommand = brain.decide([bot, enemy])
	assert_eq(brain.state_id, BotState.Id.FIGHT)
	assert_eq(command.direction, Vector2.ZERO)


func test_low_hp_makes_bot_retreat_toward_own_base_even_with_enemy_in_range() -> void:
	var bot: Unit = Factory.make_hero(Team.Id.BLUE, MID_LANE)
	var enemy: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, MID_LANE + NEAR)
	bot.take_damage(BELOW_RETREAT_DAMAGE)
	var brain: BotBrain = BotBrain.new(bot)
	var command: MoveCommand = brain.decide([bot, enemy])
	assert_eq(brain.state_id, BotState.Id.RETREAT)
	assert_lt(command.direction.x, 0.0)


func test_hp_exactly_at_retreat_level_does_not_retreat() -> void:
	var bot: Unit = Factory.make_hero(Team.Id.BLUE, Vector2.ZERO)
	bot.take_damage(AT_RETREAT_DAMAGE)
	var brain: BotBrain = BotBrain.new(bot)
	brain.decide([bot])
	assert_eq(brain.state_id, BotState.Id.PUSH)


func test_retreating_bot_keeps_retreating_until_resume_level() -> void:
	var bot: Unit = Factory.make_hero(Team.Id.BLUE, MID_LANE)
	bot.take_damage(BELOW_RETREAT_DAMAGE)
	var brain: BotBrain = BotBrain.new(bot)
	brain.decide([bot])
	bot.heal(HALF_HP - bot.hp)
	brain.decide([bot])
	assert_eq(brain.state_id, BotState.Id.RETREAT)


func test_bot_resumes_push_at_resume_level() -> void:
	var bot: Unit = Factory.make_hero(Team.Id.BLUE, MID_LANE)
	bot.take_damage(BELOW_RETREAT_DAMAGE)
	var brain: BotBrain = BotBrain.new(bot)
	brain.decide([bot])
	bot.heal(RESUME_HP - bot.hp)
	brain.decide([bot])
	assert_eq(brain.state_id, BotState.Id.PUSH)


func test_retreating_bot_at_base_recalls_and_stands_still() -> void:
	var bot: Unit = Factory.make_hero(Team.Id.BLUE, LaneData.base_position(Team.Id.BLUE))
	bot.take_damage(BELOW_RETREAT_DAMAGE)
	var brain: BotBrain = BotBrain.new(bot)
	brain.decide([bot])
	var command: MoveCommand = brain.decide([bot])
	assert_eq(brain.state_id, BotState.Id.RECALL)
	assert_eq(command.direction, Vector2.ZERO)


func test_recalling_bot_ignores_enemies_until_healed() -> void:
	var base: Vector2 = LaneData.base_position(Team.Id.BLUE)
	var bot: Unit = Factory.make_hero(Team.Id.BLUE, base)
	var enemy: Unit = Factory.make(Team.Id.RED, UnitStats.Kind.MINION, base + NEAR)
	bot.take_damage(BELOW_RETREAT_DAMAGE)
	var brain: BotBrain = BotBrain.new(bot)
	brain.decide([bot, enemy])
	brain.decide([bot, enemy])
	assert_eq(brain.state_id, BotState.Id.RECALL)


func test_same_input_gives_same_command() -> void:
	var bot: Unit = Factory.make_hero(Team.Id.BLUE, MID_LANE)
	var first: MoveCommand = BotBrain.new(bot).decide([bot])
	var second: MoveCommand = BotBrain.new(bot).decide([bot])
	assert_eq(first.direction, second.direction)


func test_dead_bot_stands_still_and_starts_over_in_push() -> void:
	var bot: Unit = Factory.make_hero(Team.Id.BLUE, MID_LANE)
	bot.take_damage(BELOW_RETREAT_DAMAGE)
	var brain: BotBrain = BotBrain.new(bot)
	brain.decide([bot])
	bot.take_damage(bot.hp)
	var command: MoveCommand = brain.decide([bot])
	assert_eq(command.direction, Vector2.ZERO)
	assert_eq(brain.state_id, BotState.Id.PUSH)
