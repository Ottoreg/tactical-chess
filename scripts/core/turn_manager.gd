class_name TurnManager
extends RefCounted
## Enchaînement des tours. Le premier joueur est tiré au hasard (GDD § Gameplay).

signal turn_started(team: Types.Team, turn_number: int)
signal turn_ended(team: Types.Team)

var current_team: Types.Team = Types.Team.PLAYER_1
var turn_number: int = 0
var action_points: Dictionary = {}  # Types.Team -> ActionPoints


func _init() -> void:
	for team in Types.Team.values():
		action_points[team] = ActionPoints.new()


func start_battle(rng: RandomNumberGenerator = null) -> void:
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	current_team = Types.Team.PLAYER_1 if rng.randi_range(0, 1) == 0 else Types.Team.PLAYER_2
	turn_number = 0
	_begin_turn()


func current_ap() -> ActionPoints:
	return action_points[current_team]


func end_turn() -> void:
	current_ap().end_turn()
	turn_ended.emit(current_team)
	current_team = other_team(current_team)
	_begin_turn()


static func other_team(team: Types.Team) -> Types.Team:
	return Types.Team.PLAYER_2 if team == Types.Team.PLAYER_1 else Types.Team.PLAYER_1


func _begin_turn() -> void:
	turn_number += 1
	current_ap().start_turn()
	turn_started.emit(current_team, turn_number)
