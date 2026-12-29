class_name FightState
extends BotState
## Stand still. The hero attacks on its own when a target is in range.


func next_state(bot: Unit, units: Array[Unit]) -> Id:
	return BotState.choose_active_state(bot, units)


func steer(_bot: Unit, _units: Array[Unit]) -> Vector2:
	return Vector2.ZERO
