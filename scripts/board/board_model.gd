class_name BoardModel
extends RefCounted
## Modèle logique du plateau 8x8 : niveaux des cases et unités présentes.
## Indépendant de l'affichage (voir BoardView).
##
## Coordonnées plateau : x = colonne (0..7), y = ligne (0..7).
## PLAYER_2 occupe les lignes 0-1, PLAYER_1 les lignes 6-7.
## Les 4 lignes centrales (2..5) sont le champ de bataille, au niveau 0.

var _levels: PackedInt32Array = PackedInt32Array()
var _units: Dictionary = {}  # Vector2i -> UnitState


func _init() -> void:
	_levels.resize(GameRules.BOARD_SIZE * GameRules.BOARD_SIZE)
	_levels.fill(GameRules.BATTLEFIELD_LEVEL)


func is_inside(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < GameRules.BOARD_SIZE \
		and cell.y >= 0 and cell.y < GameRules.BOARD_SIZE


func get_level(cell: Vector2i) -> int:
	return _levels[cell.y * GameRules.BOARD_SIZE + cell.x]


func set_level(cell: Vector2i, level: int) -> void:
	_levels[cell.y * GameRules.BOARD_SIZE + cell.x] = clampi(level, GameRules.MIN_LEVEL, GameRules.MAX_LEVEL)


## Convertit une case locale de camp en case du plateau.
## Les deux camps sont tournés de 180° l'un par rapport à l'autre.
static func camp_to_board(team: Types.Team, local_cell: Vector2i) -> Vector2i:
	var last := GameRules.BOARD_SIZE - 1
	if team == Types.Team.PLAYER_1:
		return Vector2i(local_cell.x, last - local_cell.y)
	return Vector2i(last - local_cell.x, local_cell.y)


func is_in_camp(team: Types.Team, cell: Vector2i) -> bool:
	if team == Types.Team.PLAYER_1:
		return cell.y >= GameRules.BOARD_SIZE - GameRules.CAMP_ROWS
	return cell.y < GameRules.CAMP_ROWS


func apply_camp(team: Types.Team, camp: CampLayout) -> void:
	for y in GameRules.CAMP_ROWS:
		for x in GameRules.BOARD_SIZE:
			var local := Vector2i(x, y)
			set_level(camp_to_board(team, local), camp.get_level(local))


# --- Unités ------------------------------------------------------------------

func get_unit(cell: Vector2i) -> UnitState:
	return _units.get(cell)


func is_free(cell: Vector2i) -> bool:
	return is_inside(cell) and not _units.has(cell)


func place_unit(unit: UnitState, cell: Vector2i) -> bool:
	if not is_free(cell):
		return false
	unit.cell = cell
	_units[cell] = unit
	return true


func move_unit(unit: UnitState, to: Vector2i) -> bool:
	if not is_free(to):
		return false
	_units.erase(unit.cell)
	unit.cell = to
	_units[to] = unit
	return true


func remove_unit(unit: UnitState) -> void:
	_units.erase(unit.cell)


func units() -> Array[UnitState]:
	var result: Array[UnitState] = []
	for unit: UnitState in _units.values():
		result.append(unit)
	return result


func units_of(team: Types.Team) -> Array[UnitState]:
	var result: Array[UnitState] = []
	for unit in units():
		if unit.team == team:
			result.append(unit)
	return result


## Distance de Tchebychev (déplacement type roi). À ajuster selon les règles finales.
static func distance(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))
