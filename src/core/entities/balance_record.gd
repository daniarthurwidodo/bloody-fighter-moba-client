class_name BalanceRecord
extends RefCounted
## Match results of one hero over a batch of matches. Fed to `HeroBalancer`.

var spec: HeroSpec
## Matches the hero played, and how many of them it won.
var games: int = 0
var wins: int = 0
## Matches in which the hero was banned.
var bans: int = 0
## Matches in the whole batch.
var matches: int = 0


func _init(p_spec: HeroSpec) -> void:
	spec = p_spec


func pick_rate() -> float:
	return float(games) / matches if matches > 0 else 0.0


func ban_rate() -> float:
	return float(bans) / matches if matches > 0 else 0.0
