extends Node
## État de la session en cours (autoload « GameSession »).
## Conserve les armées et les camps entre la préparation et la bataille.

const SCENE_MAIN_MENU := "res://scenes/main/main.tscn"
const SCENE_ARMY_BUILDER := "res://scenes/preparation/army_builder.tscn"
const SCENE_CAMP_EDITOR := "res://scenes/preparation/camp_editor.tscn"
const SCENE_DEPLOYMENT := "res://scenes/preparation/deployment.tscn"
const SCENE_BATTLE := "res://scenes/battle/battle.tscn"

var phase: Types.Phase = Types.Phase.PREPARATION
var armies: Dictionary = {}  # Types.Team -> ArmyComposition
var camps: Dictionary = {}   # Types.Team -> CampLayout


func reset() -> void:
	phase = Types.Phase.PREPARATION
	armies.clear()
	camps.clear()


func is_team_ready(team: Types.Team) -> bool:
	var army: ArmyComposition = armies.get(team)
	var camp: CampLayout = camps.get(team)
	return army != null and camp != null and army.validate().is_empty() and camp.validate().is_empty()


func go_to(scene_path: String) -> void:
	get_tree().change_scene_to_file(scene_path)
