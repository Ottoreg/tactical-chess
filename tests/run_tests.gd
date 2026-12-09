extends SceneTree
## Tests des règles, sans dépendance externe.
##
## Lancement (depuis la racine du projet) :
##   godot --headless --import
##   godot --headless -s res://tests/run_tests.gd

const SCENES := [
	"res://scenes/main/main.tscn",
	"res://scenes/preparation/army_builder.tscn",
	"res://scenes/preparation/camp_editor.tscn",
	"res://scenes/preparation/deployment.tscn",
	"res://scenes/battle/battle.tscn",
	"res://scenes/board/board_view.tscn",
	"res://scenes/units/unit_view.tscn",
]

var _failures := 0
var _checks := 0


func _initialize() -> void:
	for method in get_method_list():
		var method_name: String = method["name"]
		if method_name.begins_with("test_"):
			call(method_name)
	print("%d vérifications, %d échec(s)." % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


func check(condition: bool, message: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		push_error("ÉCHEC : " + message)


# --- Points d'action ---------------------------------------------------------

func test_action_points_reserve() -> void:
	var ap := ActionPoints.new()
	ap.start_turn()
	check(ap.available == 3, "3 PA au premier tour")
	check(ap.spend(2), "dépense de 2 PA")
	ap.end_turn()
	check(ap.reserve == 1, "1 PA mis en réserve")
	ap.start_turn()
	check(ap.available == 4, "3 PA + 1 de réserve")
	ap.end_turn()
	check(ap.reserve == 3, "réserve plafonnée à 3")
	ap.start_turn()
	check(ap.available == 6, "maximum 6 PA en un tour")
	check(not ap.spend(0), "une action coûte au moins 1 PA")
	check(not ap.spend(7), "pas de dépense au-delà du disponible")


# --- Camp --------------------------------------------------------------------

func test_camp_default_is_valid() -> void:
	var camp := CampLayout.create_default()
	check(camp.validate().is_empty(), "camp par défaut valide")
	check(camp.total_level() == 18, "15 cases niv. 1 + 1 case niv. 3 = 18")


func test_camp_requires_commander_cell() -> void:
	var camp := CampLayout.new()
	check(not camp.validate().is_empty(), "camp sans case de niveau 3 refusé")


func test_camp_total_level_limit() -> void:
	var camp := CampLayout.create_default()
	for x in 4:
		camp.set_level(Vector2i(x, 1), 3)
	# 18 + 4 x 2 = 26 : limite atteinte.
	check(camp.validate().is_empty(), "niveau total 26 accepté")
	camp.set_level(Vector2i(4, 1), 2)
	check(not camp.validate().is_empty(), "niveau total 27 refusé")


func test_camp_rejects_level_zero() -> void:
	var camp := CampLayout.create_default()
	camp.set_level(Vector2i(0, 0), 0)
	check(not camp.validate().is_empty(), "case de niveau 0 refusée dans le camp")


# --- Plateau -----------------------------------------------------------------

func test_board_camps() -> void:
	var board := BoardModel.new()
	var camp := CampLayout.create_default()
	board.apply_camp(Types.Team.PLAYER_1, camp)
	board.apply_camp(Types.Team.PLAYER_2, camp)
	check(board.get_level(Vector2i(3, 7)) == 3, "case commandant J1 sur la ligne arrière")
	check(board.get_level(Vector2i(4, 0)) == 3, "case commandant J2 symétrique")
	for y in range(2, 6):
		for x in GameRules.BOARD_SIZE:
			check(board.get_level(Vector2i(x, y)) == 0, "champ de bataille au niveau 0")


# --- Armée -------------------------------------------------------------------

func test_default_army_is_valid() -> void:
	for faction in GameDatabase.all_factions():
		var army := ArmyFactory.default_army(faction.id)
		check(army.validate().is_empty(), "armée par défaut valide : %s" % faction.id)
		check(army.unit_count() == GameRules.ARMY_SIZE, "armée de 16 unités")


func test_army_rejects_foreign_commander() -> void:
	var army := ArmyFactory.default_army(&"pantomorphes")
	army.commander = GameDatabase.faction(&"provecteens").commanders[0]
	check(not army.validate().is_empty(), "commandant d'une autre faction refusé")


func test_auto_deploy_puts_commander_on_level_3() -> void:
	var camp := CampLayout.create_default()
	var army := ArmyFactory.default_army(&"androphibiens")
	var placement := ArmyFactory.auto_deploy(army, camp)
	check(placement.size() == GameRules.ARMY_SIZE, "16 unités placées")
	for cell: Vector2i in placement:
		if (placement[cell] as UnitData).is_commander():
			check(camp.get_level(cell) == 3, "commandant sur une case de niveau 3")


# --- Combat & victoire -------------------------------------------------------

func test_height_modifier() -> void:
	check(CombatResolver.height_modifier(3, 0) > 0, "avantage en hauteur")
	check(CombatResolver.height_modifier(0, 3) < 0, "désavantage en contrebas")
	check(CombatResolver.height_modifier(1, 1) == 0, "même niveau : neutre")


func test_victory_on_commander_death() -> void:
	var board := BoardModel.new()
	var faction := GameDatabase.faction(&"provecteens")
	var commander := UnitState.new(faction.commanders[0], Types.Team.PLAYER_1)
	var soldier := UnitState.new(GameDatabase.common_unit(&"fantassin"), Types.Team.PLAYER_1)
	var enemy := UnitState.new(GameDatabase.faction(&"pantomorphes").commanders[0], Types.Team.PLAYER_2)
	board.place_unit(commander, Vector2i(0, 7))
	board.place_unit(soldier, Vector2i(1, 7))
	board.place_unit(enemy, Vector2i(0, 0))
	check(VictoryChecker.check(board) == VictoryChecker.NO_WINNER, "partie en cours")
	commander.take_damage(999)
	check(VictoryChecker.check(board) == Types.Team.PLAYER_2, "commandant éliminé : défaite")


# --- Scènes ------------------------------------------------------------------

func test_scenes_load() -> void:
	for path: String in SCENES:
		var scene := load(path) as PackedScene
		check(scene != null, "chargement de " + path)
		if scene != null:
			var node := scene.instantiate()
			check(node != null, "instanciation de " + path)
			node.free()


func test_scripts_compile() -> void:
	for path in _find_files("res://", ".gd"):
		var script := load(path) as GDScript
		check(script != null and script.can_instantiate(), "compilation de " + path)


func _find_files(dir_path: String, extension: String) -> PackedStringArray:
	var result := PackedStringArray()
	for sub_dir in DirAccess.get_directories_at(dir_path):
		if sub_dir.begins_with("."):
			continue
		result.append_array(_find_files(dir_path.path_join(sub_dir), extension))
	for file in DirAccess.get_files_at(dir_path):
		if file.ends_with(extension):
			result.append(dir_path.path_join(file))
	return result
