class_name UiStyle
extends RefCounted
## Couleurs et styles partagés par les écrans.

const TEAM_COLORS := {
	Types.Team.PLAYER_1: Color("3498db"),
	Types.Team.PLAYER_2: Color("e74c3c"),
}
const ERROR_COLOR := Color("ff7b6b")
const SELECTION_COLOR := Color.WHITE


static func team_color(team: Types.Team) -> Color:
	return TEAM_COLORS[team]


static func team_name(team: Types.Team) -> String:
	return "Joueur %d" % (team + 1)


## Applique à un bouton la couleur d'une case de niveau donné (mêmes couleurs que le plateau).
static func style_cell_button(button: Button, level: int, highlighted: bool = false) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = BoardView.LEVEL_COLORS[level]
	box.set_corner_radius_all(4)
	if highlighted:
		box.border_color = SELECTION_COLOR
		box.set_border_width_all(4)
	for state in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		button.add_theme_stylebox_override(state, box)
	button.add_theme_color_override("font_color", Color(0.1, 0.1, 0.1))
	button.add_theme_color_override("font_hover_color", Color(0.1, 0.1, 0.1))
	button.add_theme_color_override("font_pressed_color", Color(0.1, 0.1, 0.1))
	button.add_theme_color_override("font_focus_color", Color(0.1, 0.1, 0.1))
