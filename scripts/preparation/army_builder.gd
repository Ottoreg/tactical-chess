extends Control
## Étapes 1 et 2 de la préparation : faction, commandant et sous-unités.

var army: ArmyComposition
var _faction_group := ButtonGroup.new()
var _commander_group := ButtonGroup.new()


func _ready() -> void:
	army = GameSession.current_army()
	var team := GameSession.preparing_team
	%Title.text = "%s — Composition de l'armée" % UiStyle.team_name(team)
	%Title.add_theme_color_override("font_color", UiStyle.team_color(team))
	%Errors.add_theme_color_override("font_color", UiStyle.ERROR_COLOR)
	for faction in GameDatabase.all_factions():
		var button := Button.new()
		button.text = faction.display_name
		button.toggle_mode = true
		button.button_group = _faction_group
		button.custom_minimum_size = Vector2(150, 40)
		button.set_meta("faction", faction)
		button.pressed.connect(_on_faction_chosen.bind(faction))
		%FactionList.add_child(button)
	%BackButton.pressed.connect(_on_back_pressed)
	%DefaultButton.pressed.connect(_on_default_pressed)
	%ClearButton.pressed.connect(_on_clear_pressed)
	%NextButton.pressed.connect(_on_next_pressed)
	if army.faction == null:
		army.set_faction(GameDatabase.all_factions()[0])
	refresh()


func refresh() -> void:
	for button: Button in %FactionList.get_children():
		button.set_pressed_no_signal(button.get_meta("faction") == army.faction)
	%FactionDescription.text = "Tendance : %s\n%s" % [army.faction.tendency_name(), army.faction.description]
	_build_commander_list()
	_build_unit_list()
	%Summary.text = "Unités : %d / %d     Garnison : %d / %d" % [
		army.unit_count(), GameRules.ARMY_SIZE, army.total_garrison(), GameRules.MAX_GARRISON]
	var errors := army.validate()
	%Errors.text = "\n".join(errors)
	%NextButton.disabled = not errors.is_empty()


func _build_commander_list() -> void:
	for child in %CommanderList.get_children():
		child.queue_free()
	for commander in army.faction.commanders:
		var button := Button.new()
		button.text = commander.display_name
		button.toggle_mode = true
		button.button_group = _commander_group
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.set_pressed_no_signal(commander == army.commander)
		button.pressed.connect(_on_commander_chosen.bind(commander))
		%CommanderList.add_child(button)
	%CommanderDescription.text = army.commander.lore if army.commander != null else ""


func _build_unit_list() -> void:
	for child in %UnitList.get_children():
		child.queue_free()
	for unit in GameDatabase.available_units(army.faction):
		var row := HBoxContainer.new()
		row.tooltip_text = unit.description
		row.add_theme_constant_override("separation", 12)

		var name_label := Label.new()
		name_label.text = unit.display_name
		name_label.custom_minimum_size.x = 120
		row.add_child(name_label)

		var stats := Label.new()
		stats.text = "PV %d · ATT %d · DÉF %d · DÉP %d · POR %d" % [
			unit.max_hp, unit.attack, unit.defense, unit.move_range, unit.attack_range]
		stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		stats.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75))
		row.add_child(stats)

		var garrison := Label.new()
		garrison.text = "%dg" % unit.garrison_cost
		garrison.custom_minimum_size.x = 32
		row.add_child(garrison)

		var minus := Button.new()
		minus.text = "−"
		minus.custom_minimum_size = Vector2(36, 32)
		minus.disabled = army.count_of(unit) == 0
		minus.pressed.connect(_on_remove_unit.bind(unit))
		row.add_child(minus)

		var count := Label.new()
		count.text = str(army.count_of(unit))
		count.custom_minimum_size.x = 28
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		row.add_child(count)

		var plus := Button.new()
		plus.text = "+"
		plus.custom_minimum_size = Vector2(36, 32)
		plus.disabled = not army.can_add(unit)
		plus.pressed.connect(_on_add_unit.bind(unit))
		row.add_child(plus)

		%UnitList.add_child(row)


func _on_faction_chosen(faction: FactionData) -> void:
	army.set_faction(faction)
	refresh()


func _on_commander_chosen(commander: CommanderData) -> void:
	army.commander = commander
	refresh()


func _on_add_unit(unit: UnitData) -> void:
	army.add_unit(unit)
	refresh()


func _on_remove_unit(unit: UnitData) -> void:
	army.remove_unit(unit)
	refresh()


func _on_default_pressed() -> void:
	ArmyFactory.fill_default(army, army.faction)
	refresh()


func _on_clear_pressed() -> void:
	army.sub_units.clear()
	refresh()


func _on_back_pressed() -> void:
	GameSession.go_to(GameSession.SCENE_MAIN_MENU)


func _on_next_pressed() -> void:
	GameSession.go_to(GameSession.SCENE_CAMP_EDITOR)
