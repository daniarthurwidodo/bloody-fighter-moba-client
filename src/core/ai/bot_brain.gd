class_name BotBrain
extends RefCounted
## The mind of one hero bot. Holds the current state, returns one command per decision.

const LOG_TAG: String = "bot"

var state_id: BotState.Id = BotState.Id.PUSH

var _bot: Unit
var _states: Dictionary = {
	BotState.Id.PUSH: PushState.new(),
	BotState.Id.FIGHT: FightState.new(),
	BotState.Id.RETREAT: RetreatState.new(),
	BotState.Id.RECALL: RecallState.new(),
}


func _init(bot: Unit) -> void:
	_bot = bot


func decide(units: Array[Unit]) -> MoveCommand:
	if _bot.is_dead():
		state_id = BotState.Id.PUSH
		return MoveCommand.new(_bot, Vector2.ZERO)
	var next_id: BotState.Id = _states[state_id].next_state(_bot, units)
	if next_id != state_id:
		Log.debug(LOG_TAG, "%s -> %s" % [BotState.Id.keys()[state_id], BotState.Id.keys()[next_id]])
	state_id = next_id
	return MoveCommand.new(_bot, _states[state_id].steer(_bot, units))
