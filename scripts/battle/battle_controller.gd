extends Node2D
## Contrôleur de la scène de bataille.
## Relie le modèle (BoardModel, TurnManager) à l'affichage (BoardView, UnitView, HUD).
##
## Contrôles provisoires : clic sur une de ses unités pour la sélectionner,
## clic sur une case bleue pour se déplacer, sur une case rouge pour attaquer.

const UNIT_VIEW_SCENE := preload("res://scenes/units/unit_view.tscn")
const TEAM_COLORS := UiStyle.TEAM_COLORS
## Factions utilisées par la démo si la préparation n'a pas été faite.
const DEMO_FACTIONS := {
	Types.Team.PLAYER_1: &"androphibiens",
	Types.Team.PLAYER_2: &"pantomorphes",
}

var board := BoardModel.new()
var turns := TurnManager.new()
var selected: UnitState
var _views: Dictionary = {}  # UnitState -> UnitView
var _game_over := false

@onready var board_view: BoardView = $BoardView
@onready var units_root: Node2D = $BoardView/Units
@onready var turn_label: Label = %TurnLabel
@onready var ap_label: Label = %APLabel
@onready var info_label: Label = %InfoLabel
@onready var end_turn_button: Button = %EndTurnButton
@onready var menu_button: Button = %MenuButton


func _ready() -> void:
	_setup_teams()
	board_view.board = board
	board_view.cell_clicked.connect(_on_cell_clicked)
	turns.turn_started.connect(_on_turn_started)
	end_turn_button.pressed.connect(_on_end_turn_pressed)
	menu_button.pressed.connect(GameSession.go_to.bind(GameSession.SCENE_MAIN_MENU))
	GameSession.phase = Types.Phase.BATTLE
	turns.start_battle()
	Events.battle_started.emit(turns.current_team)


func _setup_teams() -> void:
	for team in Types.Team.values():
		var army: ArmyComposition = GameSession.armies.get(team)
		if army == null:
			army = ArmyFactory.default_army(DEMO_FACTIONS[team])
		var camp: CampLayout = GameSession.camps.get(team)
		if camp == null:
			camp = CampLayout.create_default()
		board.apply_camp(team, camp)
		var placement: Dictionary
		var saved: Variant = GameSession.valid_deployment(team)
		if saved != null:
			placement = saved
		else:
			placement = ArmyFactory.auto_deploy(army, camp)
		for local_cell: Vector2i in placement:
			var unit := UnitState.new(placement[local_cell], team)
			board.place_unit(unit, BoardModel.camp_to_board(team, local_cell))
			_spawn_view(unit)


func _spawn_view(unit: UnitState) -> void:
	var view: UnitView = UNIT_VIEW_SCENE.instantiate()
	units_root.add_child(view)
	view.position = board_view.cell_to_position(unit.cell)
	view.setup(unit, TEAM_COLORS[unit.team])
	_views[unit] = view


# --- Sélection & actions -----------------------------------------------------

func _on_cell_clicked(cell: Vector2i) -> void:
	if _game_over:
		return
	var target := board.get_unit(cell)
	if target != null and target.team == turns.current_team:
		_select(target)
	elif selected == null:
		return
	elif target == null:
		_try_move(selected, cell)
	else:
		_try_attack(selected, target)


func _select(unit: UnitState) -> void:
	if selected != null and _views.has(selected):
		_views[selected].selected = false
	selected = unit
	if unit == null:
		board_view.move_cells = []
		board_view.attack_cells = []
		return
	_views[unit].selected = true
	_update_highlights()
	Events.unit_selected.emit(unit)


func _update_highlights() -> void:
	var moves: Array[Vector2i] = []
	var attacks: Array[Vector2i] = []
	for y in GameRules.BOARD_SIZE:
		for x in GameRules.BOARD_SIZE:
			var cell := Vector2i(x, y)
			var distance := BoardModel.distance(selected.cell, cell)
			var other := board.get_unit(cell)
			if other == null and distance > 0 and distance <= selected.data.move_range:
				moves.append(cell)
			elif other != null and CombatResolver.can_attack(selected, other):
				attacks.append(cell)
	board_view.move_cells = moves
	board_view.attack_cells = attacks


func _cost_of(ability: AbilityData) -> int:
	return ability.ap_cost if ability != null else GameRules.ACTION_COST_MIN


func _try_move(unit: UnitState, cell: Vector2i) -> void:
	if BoardModel.distance(unit.cell, cell) > unit.data.move_range:
		_info("Case hors de portée de déplacement.")
		return
	if not turns.current_ap().spend(_cost_of(unit.data.move_ability)):
		_info("Pas assez de points d'action.")
		return
	var from := unit.cell
	board.move_unit(unit, cell)
	_views[unit].position = board_view.cell_to_position(cell)
	Events.unit_moved.emit(unit, from, cell)
	_select(unit)
	_refresh_hud()


func _try_attack(unit: UnitState, target: UnitState) -> void:
	if not CombatResolver.can_attack(unit, target):
		_info("Cible hors de portée.")
		return
	if not turns.current_ap().spend(_cost_of(unit.data.attack_ability)):
		_info("Pas assez de points d'action.")
		return
	var damage := CombatResolver.compute_damage(unit, target, board)
	target.take_damage(damage)
	Events.unit_damaged.emit(target, damage)
	_info("%s inflige %d dégâts à %s." % [unit.data.display_name, damage, target.data.display_name])
	if not target.is_alive():
		board.remove_unit(target)
		Events.unit_eliminated.emit(target)
	_views[target].refresh()
	_select(unit)
	_refresh_hud()
	_check_victory()


func _check_victory() -> void:
	var winner := VictoryChecker.check(board)
	if winner == VictoryChecker.NO_WINNER:
		return
	_game_over = true
	GameSession.phase = Types.Phase.GAME_OVER
	_select(null)
	end_turn_button.disabled = true
	_info("Victoire du joueur %d !" % (winner + 1))
	Events.battle_ended.emit(winner)


# --- Tours & HUD -------------------------------------------------------------

func _on_end_turn_pressed() -> void:
	_select(null)
	turns.end_turn()


func _on_turn_started(team: Types.Team, turn_number: int) -> void:
	_info("")
	_refresh_hud()
	Events.turn_started.emit(team, turn_number)


func _refresh_hud() -> void:
	var ap := turns.current_ap()
	turn_label.text = "Tour %d — Joueur %d" % [turns.turn_number, turns.current_team + 1]
	turn_label.modulate = TEAM_COLORS[turns.current_team]
	ap_label.text = "Points d'action : %d" % ap.available
	Events.action_points_changed.emit(turns.current_team, ap.available, ap.reserve)


func _info(text: String) -> void:
	info_label.text = text
