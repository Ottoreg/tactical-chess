class_name VictoryChecker
extends RefCounted
## Conditions de victoire (GDD § Gameplay) : éliminer le commandant adverse
## ou toute l'armée adverse.

const NO_WINNER := -1


## Retourne l'équipe gagnante, ou NO_WINNER si la partie continue.
static func check(board: BoardModel) -> int:
	for team in Types.Team.values():
		if is_defeated(board, team):
			return TurnManager.other_team(team)
	return NO_WINNER


static func is_defeated(board: BoardModel, team: Types.Team) -> bool:
	var alive := board.units_of(team).filter(func(u: UnitState) -> bool: return u.is_alive())
	if alive.is_empty():
		return true
	return not alive.any(func(u: UnitState) -> bool: return u.is_commander())
