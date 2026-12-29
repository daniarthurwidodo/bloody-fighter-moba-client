@abstract
class_name BotState
extends RefCounted
## One state of a hero bot. Pure: reads units, returns the next state and a steering direction.

enum Id { PUSH, FIGHT, RETREAT, RECALL }

## The state to be in now. Called every tick with the current state's instance.
@abstract func next_state(bot: Unit, units: Array[Unit]) -> Id

## Steering direction for this state. Zero means stand still.
@abstract func steer(bot: Unit, units: Array[Unit]) -> Vector2


## Choice made by every state that is not retreating: retreat if hurt, else fight if a target is in range.
static func choose_active_state(bot: Unit, units: Array[Unit]) -> Id:
	if bot.hp_ratio() < GameData.BOT_RETREAT_HP_RATIO:
		return Id.RETREAT
	if TargetSelector.find_target(bot, units) != null:
		return Id.FIGHT
	return Id.PUSH


static func direction_to_own_base(bot: Unit) -> Vector2:
	return bot.position.direction_to(LaneData.base_position(bot.team))
