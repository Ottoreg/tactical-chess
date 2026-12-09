extends Control
## Étape 4 de la préparation : placement des unités dans le camp.
## Choisir une unité dans la liste, puis cliquer sur une case.
## Cliquer sur une unité déjà placée la reprend pour la déplacer (ou l'échanger).

const CELL_SIZE := Vector2(72, 72)
const UNPLACED := Vector2i(-1, -1)

var army: ArmyComposition
var camp: CampLayout
var slots: Array[UnitData] = []         # commandant puis sous-unités
var slot_cells: Array[Vector2i] = []    # case de chaque slot, ou UNPLACED
var selected_slot := -1
var _buttons: Dictionary = {}  # Vector2i -> Button


func _ready() -> void:
	var team := GameSession.preparing_team
	army = GameSession.current_army()
	camp = GameSession.current_camp()
	slots.append(army.commander)
	slots.append_array(army.sub_units)
	for i in slots.size():
		slot_cells.append(UNPLACED)
	var saved: Variant = GameSession.valid_deployment(team)
	if saved != null:
		_load_placement(saved)
	selected_slot = _first_unplaced()

	%Title.text = "%s — Placement des unités" % UiStyle.team_name(team)
	%Title.add_theme_color_override("font_color", UiStyle.team_color(team))
	%Errors.add_theme_color_override("font_color", UiStyle.ERROR_COLOR)
	for y in range(GameRules.CAMP_ROWS - 1, -1, -1):
		for x in GameRules.BOARD_SIZE:
			var cell := Vector2i(x, y)
			var button := Button.new()
			button.custom_minimum_size = CELL_SIZE
			button.pressed.connect(_on_cell_pressed.bind(cell))
			%Grid.add_child(button)
			_buttons[cell] = button
	if team == Types.Team.PLAYER_2:
		%NextButton.text = "Lancer la bataille"
	%BackButton.pressed.connect(GameSession.go_to.bind(GameSession.SCENE_CAMP_EDITOR))
	%AutoButton.pressed.connect(_on_auto_pressed)
	%ClearButton.pressed.connect(_on_clear_pressed)
	%NextButton.pressed.connect(_on_next_pressed)
	refresh()


## Placement courant au format { Vector2i : UnitData }.
func placement() -> Dictionary:
	var result := {}
	for i in slots.size():
		if slot_cells[i] != UNPLACED:
			result[slot_cells[i]] = slots[i]
	return result


func refresh() -> void:
	_build_pool()
	for cell: Vector2i in _buttons:
		var button: Button = _buttons[cell]
		var occupant := slot_cells.find(cell)
		var level := camp.get_level(cell)
		if occupant >= 0:
			var unit := slots[occupant]
			button.text = ("★ " if unit.is_commander() else "") + unit.display_name.left(4) + "\n" + str(level)
		else:
			button.text = str(level)
		UiStyle.style_cell_button(button, level, occupant >= 0 and occupant == selected_slot)
	var errors := DeploymentRules.validate(army, camp, placement())
	%Errors.text = "\n".join(errors)
	%NextButton.disabled = not errors.is_empty()
	if selected_slot >= 0:
		%Hint.text = "Choisis une case pour : %s" % slots[selected_slot].display_name
	else:
		%Hint.text = "Clique sur une unité placée pour la déplacer."


func _build_pool() -> void:
	for child in %Pool.get_children():
		child.queue_free()
	for i in slots.size():
		var unit := slots[i]
		var button := Button.new()
		button.toggle_mode = true
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var label := ("★ Commandant : " if unit.is_commander() else "") + unit.display_name
		if slot_cells[i] != UNPLACED:
			label += "  ✓"
			button.modulate.a = 0.6
		button.text = label
		button.set_pressed_no_signal(i == selected_slot)
		button.pressed.connect(_on_slot_pressed.bind(i))
		%Pool.add_child(button)


func _on_slot_pressed(index: int) -> void:
	selected_slot = -1 if selected_slot == index else index
	refresh()


func _on_cell_pressed(cell: Vector2i) -> void:
	var occupant := slot_cells.find(cell)
	if selected_slot < 0:
		if occupant >= 0:
			selected_slot = occupant
			refresh()
		return
	if occupant == selected_slot:
		selected_slot = -1
		refresh()
		return
	if slots[selected_slot].is_commander() and camp.get_level(cell) != GameRules.COMMANDER_CELL_LEVEL:
		%Errors.text = "Le commandant doit être placé sur une case de niveau 3."
		return
	var previous := slot_cells[selected_slot]
	if occupant >= 0:
		# Échange : l'occupant prend l'ancienne case de l'unité sélectionnée.
		var can_take := previous != UNPLACED and (not slots[occupant].is_commander() \
			or camp.get_level(previous) == GameRules.COMMANDER_CELL_LEVEL)
		slot_cells[occupant] = previous if can_take else UNPLACED
	slot_cells[selected_slot] = cell
	selected_slot = _first_unplaced()
	refresh()


func _on_auto_pressed() -> void:
	for i in slots.size():
		slot_cells[i] = UNPLACED
	_load_placement(ArmyFactory.auto_deploy(army, camp))
	selected_slot = _first_unplaced()
	refresh()


func _on_clear_pressed() -> void:
	for i in slots.size():
		slot_cells[i] = UNPLACED
	selected_slot = _first_unplaced()
	refresh()


func _on_next_pressed() -> void:
	GameSession.finish_team_preparation(placement())


## Associe chaque unité d'un placement à un slot libre du même type.
func _load_placement(source: Dictionary) -> void:
	for cell: Vector2i in source:
		for i in slots.size():
			if slots[i] == source[cell] and slot_cells[i] == UNPLACED:
				slot_cells[i] = cell
				break


func _first_unplaced() -> int:
	return slot_cells.find(UNPLACED)
