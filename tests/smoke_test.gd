extends Node
## Test de fumée : lancé comme scène principale (avec les autoloads), il ouvre
## chaque écran de préparation pour les deux joueurs puis la bataille.
##
##   godot --headless --path . res://tests/smoke_test.tscn

var _failures := 0
var _checks := 0


func _ready() -> void:
	await _run()
	print("Smoke test : %d vérifications, %d échec(s)." % [_checks, _failures])
	get_tree().quit(1 if _failures > 0 else 0)


func check(condition: bool, message: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		push_error("ÉCHEC : " + message)


func _run() -> void:
	GameSession.reset()
	for team in [Types.Team.PLAYER_1, Types.Team.PLAYER_2]:
		GameSession.preparing_team = team

		var builder = await _open(GameSession.SCENE_ARMY_BUILDER)
		check(builder.get_node("%FactionList").get_child_count() == 3, "3 factions affichées")
		check(builder.get_node("%UnitList").get_child_count() >= 6, "unités recrutables affichées")
		check(GameSession.current_army().commander != null, "un commandant est présélectionné")
		builder._on_faction_chosen(GameDatabase.all_factions()[team])
		builder._on_default_pressed()
		await get_tree().process_frame
		check(GameSession.current_army().validate().is_empty(), "armée par défaut valide (J%d)" % (team + 1))
		check(not builder.get_node("%NextButton").disabled, "bouton Suivant actif")
		builder.free()

		var editor = await _open(GameSession.SCENE_CAMP_EDITOR)
		check(editor.get_node("%Grid").get_child_count() == GameRules.CAMP_CELL_COUNT, "16 cases de camp")
		editor._on_cell_pressed(Vector2i(0, 1))
		check(GameSession.current_camp().get_level(Vector2i(0, 1)) == 2, "clic : niveau 1 -> 2")
		check(GameSession.current_camp().validate().is_empty(), "camp valide")
		editor.free()

		var deployment = await _open(GameSession.SCENE_DEPLOYMENT)
		check(deployment.get_node("%Pool").get_child_count() == GameRules.ARMY_SIZE, "16 unités à placer")
		check(deployment.get_node("%NextButton").disabled, "Valider inactif tant que rien n'est placé")
		deployment._on_auto_pressed()
		var placement: Dictionary = deployment.placement()
		check(DeploymentRules.validate(GameSession.current_army(), GameSession.current_camp(), placement).is_empty(),
			"placement auto valide (J%d)" % (team + 1))
		GameSession.deployments[team] = placement
		deployment.free()

	var battle = await _open(GameSession.SCENE_BATTLE)
	check(battle.board.units().size() == GameRules.ARMY_SIZE * 2, "32 unités sur le plateau")
	check(battle.board.get_level(Vector2i(0, 6)) == 2, "le camp édité par J1 est appliqué")
	battle.free()


func _open(path: String) -> Node:
	var node: Node = load(path).instantiate()
	add_child(node)
	await get_tree().process_frame
	return node
