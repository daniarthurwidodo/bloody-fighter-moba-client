class_name PushState
extends BotState
## Walk toward the enemy base.


func next_state(bot: Unit, units: Array[Unit]) -> Id:
	return BotState.choose_active_state(bot, units)


func steer(bot: Unit, _units: Array[Unit]) -> Vector2:
	return bot.position.direction_to(LaneData.base_position(Team.opponent(bot.team)))
