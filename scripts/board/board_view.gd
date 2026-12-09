class_name BoardView
extends Node2D
## Affichage provisoire du plateau en 2D (vue de dessus).
## La couleur de chaque case dépend de son niveau (0 à 3).

signal cell_clicked(cell: Vector2i)

const LEVEL_COLORS: Array[Color] = [
	Color("3d4a3a"),  # 0 : champ de bataille
	Color("6b7f5a"),  # 1
	Color("a39a6b"),  # 2
	Color("d8c99b"),  # 3 : case de commandant
]
const MOVE_HIGHLIGHT := Color(0.4, 0.8, 1.0, 0.35)
const ATTACK_HIGHLIGHT := Color(1.0, 0.3, 0.3, 0.4)

@export var cell_size: float = 72.0

var board: BoardModel:
	set(value):
		board = value
		queue_redraw()
var move_cells: Array[Vector2i] = []:
	set(value):
		move_cells = value
		queue_redraw()
var attack_cells: Array[Vector2i] = []:
	set(value):
		attack_cells = value
		queue_redraw()


func cell_to_position(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * cell_size


func position_to_cell(local_position: Vector2) -> Vector2i:
	return Vector2i(floori(local_position.x / cell_size), floori(local_position.y / cell_size))


func _draw() -> void:
	if board == null:
		return
	var font := ThemeDB.fallback_font
	for y in GameRules.BOARD_SIZE:
		for x in GameRules.BOARD_SIZE:
			var cell := Vector2i(x, y)
			var rect := Rect2(Vector2(cell) * cell_size, Vector2.ONE * cell_size)
			var level := board.get_level(cell)
			draw_rect(rect, LEVEL_COLORS[level])
			draw_rect(rect, Color(0, 0, 0, 0.35), false, 1.0)
			draw_string(font, rect.position + Vector2(4, 14), str(level),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0, 0, 0, 0.6))
	for cell in move_cells:
		draw_rect(Rect2(Vector2(cell) * cell_size, Vector2.ONE * cell_size), MOVE_HIGHLIGHT)
	for cell in attack_cells:
		draw_rect(Rect2(Vector2(cell) * cell_size, Vector2.ONE * cell_size), ATTACK_HIGHLIGHT)


func _unhandled_input(event: InputEvent) -> void:
	if board == null:
		return
	var mouse := event as InputEventMouseButton
	if mouse and mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT:
		var cell := position_to_cell(get_local_mouse_position())
		if board.is_inside(cell):
			cell_clicked.emit(cell)
			get_viewport().set_input_as_handled()
