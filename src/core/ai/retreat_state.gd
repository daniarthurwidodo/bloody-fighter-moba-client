class_name RetreatState
extends BotState
## Walk back to the own base. Ignores enemies until healed enough.


func next_state(bot: Unit, units: Array[Unit]) -> Id:
	if bot.hp_ratio() >= GameData.BOT_RESUME_HP_RATIO:
		return BotState.choose_active_state(bot, units)
	var base_distance: float = bot.position.distance_to(LaneData.base_position(bot.team))
	return Id.RECALL if base_distance <= GameData.BOT_ARRIVE_DISTANCE else Id.RETREAT


func steer(bot: Unit, _units: Array[Unit]) -> Vector2:
	return BotState.direction_to_own_base(bot)
