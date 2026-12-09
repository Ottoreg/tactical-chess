class_name ActionPoints
extends RefCounted
## Gestion des points d'action d'un joueur (GDD § Points d'actions).
##
## - Chaque tour commence avec AP_PER_TURN points + la réserve.
## - À la fin du tour, la réserve est vidée puis reçoit les points non utilisés,
##   plafonnés à AP_RESERVE_MAX.

signal changed(available: int, reserve: int)

var available: int = 0
var reserve: int = 0


func start_turn() -> void:
	available = GameRules.AP_PER_TURN + reserve
	reserve = 0
	changed.emit(available, reserve)


func can_spend(cost: int) -> bool:
	return cost >= GameRules.ACTION_COST_MIN and cost <= available


func spend(cost: int) -> bool:
	if not can_spend(cost):
		return false
	available -= cost
	changed.emit(available, reserve)
	return true


func end_turn() -> void:
	reserve = mini(available, GameRules.AP_RESERVE_MAX)
	available = 0
	changed.emit(available, reserve)
