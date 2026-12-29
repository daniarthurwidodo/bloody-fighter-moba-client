class_name RecallState
extends BotState
## Stand at the own base and heal until HP is high enough to go back.


func next_state(bot: Unit, units: Array[Unit]) -> Id:
	if bot.hp_ratio() >= GameData.BOT_RESUME_HP_RATIO:
		return BotState.choose_active_state(bot, units)
	return Id.RECALL


func steer(_bot: Unit, _units: Array[Unit]) -> Vector2:
	return Vector2.ZERO
