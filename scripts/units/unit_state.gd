class_name UnitState
extends RefCounted
## État d'une unité pendant une bataille (PV courants, position, équipe).

var data: UnitData
var team: Types.Team
var cell: Vector2i
var hp: int


func _init(p_data: UnitData, p_team: Types.Team, p_cell: Vector2i = Vector2i.ZERO) -> void:
	data = p_data
	team = p_team
	cell = p_cell
	hp = p_data.max_hp


func is_alive() -> bool:
	return hp > 0


func is_commander() -> bool:
	return data.is_commander()


func take_damage(amount: int) -> void:
	hp = maxi(hp - amount, 0)
