class_name UnitView
extends Node2D
## Pion provisoire : un disque coloré avec l'abréviation de l'unité et ses PV.

const RADIUS := 26.0
const COMMANDER_RING := Color("f1c40f")

var unit: UnitState
var team_color: Color = Color.WHITE
var selected: bool = false:
	set(value):
		selected = value
		queue_redraw()

@onready var _label: Label = $Label


func setup(p_unit: UnitState, p_color: Color) -> void:
	unit = p_unit
	team_color = p_color
	refresh()


func refresh() -> void:
	visible = unit.is_alive()
	_label.text = "%s\n%d" % [unit.data.display_name.left(3), unit.hp]
	queue_redraw()


func _draw() -> void:
	draw_circle(Vector2.ZERO, RADIUS, team_color)
	if unit != null and unit.is_commander():
		draw_arc(Vector2.ZERO, RADIUS, 0.0, TAU, 32, COMMANDER_RING, 4.0)
	if selected:
		draw_arc(Vector2.ZERO, RADIUS + 5.0, 0.0, TAU, 32, Color.WHITE, 2.0)
