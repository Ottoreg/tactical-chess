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
var deployments: Dictionary = {}  # Types.Team -> Dictionary { Vector2i : UnitData }
## Joueur en train de préparer son armée (les deux joueurs se préparent l'un après l'autre).
var preparing_team: Types.Team = Types.Team.PLAYER_1


func reset() -> void:
	phase = Types.Phase.PREPARATION
	preparing_team = Types.Team.PLAYER_1
	armies.clear()
	camps.clear()
	deployments.clear()


func start_preparation() -> void:
	reset()
	go_to(SCENE_ARMY_BUILDER)


func current_army() -> ArmyComposition:
	if not armies.has(preparing_team):
		armies[preparing_team] = ArmyComposition.new()
	return armies[preparing_team]


func current_camp() -> CampLayout:
	if not camps.has(preparing_team):
		camps[preparing_team] = CampLayout.create_default()
	return camps[preparing_team]


## Placement valide du joueur, ou null s'il n'existe pas ou n'est plus valide
## (par exemple si l'armée ou le camp ont changé depuis).
func valid_deployment(team: Types.Team) -> Variant:
	var placement: Variant = deployments.get(team)
	if placement == null or not armies.has(team) or not camps.has(team):
		return null
	if not DeploymentRules.validate(armies[team], camps[team], placement).is_empty():
		return null
	return placement


## Termine la préparation du joueur courant : passe au joueur 2 ou lance la bataille.
func finish_team_preparation(placement: Dictionary) -> void:
	deployments[preparing_team] = placement
	if preparing_team == Types.Team.PLAYER_1:
		preparing_team = Types.Team.PLAYER_2
		go_to(SCENE_ARMY_BUILDER)
	else:
		go_to(SCENE_BATTLE)


func is_team_ready(team: Types.Team) -> bool:
	var army: ArmyComposition = armies.get(team)
	var camp: CampLayout = camps.get(team)
	return army != null and camp != null and army.validate().is_empty() \
		and camp.validate().is_empty() and valid_deployment(team) != null


func go_to(scene_path: String) -> void:
	get_tree().change_scene_to_file(scene_path)
