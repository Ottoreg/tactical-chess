extends Control
## Étape 3 de la préparation : niveau de chacune des 16 cases du camp.
## Un clic sur une case fait passer son niveau de 1 à 2, de 2 à 3, puis de 3 à 1.

const CELL_SIZE := Vector2(72, 72)

var camp: CampLayout
var _buttons: Dictionary = {}  # Vector2i (case locale) -> Button


func _ready() -> void:
	camp = GameSession.current_camp()
	var team := GameSession.preparing_team
	%Title.text = "%s — Création du camp" % UiStyle.team_name(team)
	%Title.add_theme_color_override("font_color", UiStyle.team_color(team))
	%Errors.add_theme_color_override("font_color", UiStyle.ERROR_COLOR)
	# Ligne avant (côté champ de bataille) en haut, ligne arrière en bas.
	for y in range(GameRules.CAMP_ROWS - 1, -1, -1):
		for x in GameRules.BOARD_SIZE:
			var cell := Vector2i(x, y)
			var button := Button.new()
			button.custom_minimum_size = CELL_SIZE
			button.add_theme_font_size_override("font_size", 24)
			button.pressed.connect(_on_cell_pressed.bind(cell))
			%Grid.add_child(button)
			_buttons[cell] = button
	%BackButton.pressed.connect(GameSession.go_to.bind(GameSession.SCENE_ARMY_BUILDER))
	%ResetButton.pressed.connect(_on_reset_pressed)
	%NextButton.pressed.connect(GameSession.go_to.bind(GameSession.SCENE_DEPLOYMENT))
	refresh()


func refresh() -> void:
	for cell: Vector2i in _buttons:
		var level := camp.get_level(cell)
		var button: Button = _buttons[cell]
		button.text = str(level)
		UiStyle.style_cell_button(button, level)
	%Summary.text = "Niveau total : %d / %d     Cases de niveau 3 : %d" % [
		camp.total_level(), GameRules.CAMP_MAX_TOTAL_LEVEL, camp.commander_cells().size()]
	var errors := camp.validate()
	%Errors.text = "\n".join(errors)
	%NextButton.disabled = not errors.is_empty()


func _on_cell_pressed(cell: Vector2i) -> void:
	var level := camp.get_level(cell)
	camp.set_level(cell, level % GameRules.CAMP_MAX_CELL_LEVEL + 1)
	refresh()


func _on_reset_pressed() -> void:
	var fresh := CampLayout.create_default()
	camp.levels = fresh.levels
	refresh()
