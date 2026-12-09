class_name CampLayout
extends Resource
## Camp d'un joueur (étape 3 de la préparation) : 2 lignes x 8 colonnes de niveaux.
##
## Coordonnées locales : x = colonne (0..7), y = 0 pour la ligne arrière,
## y = 1 pour la ligne avant (côté champ de bataille).
##
## Règles (GDD) :
## - chaque case a un niveau de 1 à 3 ;
## - au moins une case de niveau 3 (pour le commandant) ;
## - niveau total du camp <= 26.

@export var levels: PackedInt32Array = PackedInt32Array()


func _init() -> void:
	if levels.is_empty():
		levels.resize(GameRules.CAMP_CELL_COUNT)
		levels.fill(GameRules.CAMP_MIN_CELL_LEVEL)


static func index_of(local_cell: Vector2i) -> int:
	return local_cell.y * GameRules.BOARD_SIZE + local_cell.x


static func is_inside(local_cell: Vector2i) -> bool:
	return local_cell.x >= 0 and local_cell.x < GameRules.BOARD_SIZE \
		and local_cell.y >= 0 and local_cell.y < GameRules.CAMP_ROWS


func get_level(local_cell: Vector2i) -> int:
	return levels[index_of(local_cell)]


func set_level(local_cell: Vector2i, level: int) -> void:
	levels[index_of(local_cell)] = level


func total_level() -> int:
	var total := 0
	for level in levels:
		total += level
	return total


func commander_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y in GameRules.CAMP_ROWS:
		for x in GameRules.BOARD_SIZE:
			if get_level(Vector2i(x, y)) == GameRules.COMMANDER_CELL_LEVEL:
				cells.append(Vector2i(x, y))
	return cells


## Retourne la liste des erreurs. Vide = camp valide.
func validate() -> PackedStringArray:
	var errors := PackedStringArray()
	if levels.size() != GameRules.CAMP_CELL_COUNT:
		errors.append("Le camp doit contenir %d cases." % GameRules.CAMP_CELL_COUNT)
		return errors
	for level in levels:
		if level < GameRules.CAMP_MIN_CELL_LEVEL or level > GameRules.CAMP_MAX_CELL_LEVEL:
			errors.append("Niveau de case invalide : %d (attendu 1 à 3)." % level)
			break
	if commander_cells().size() < GameRules.CAMP_MIN_COMMANDER_CELLS:
		errors.append("Le camp doit contenir au moins une case de niveau 3.")
	if total_level() > GameRules.CAMP_MAX_TOTAL_LEVEL:
		errors.append("Niveau total trop élevé (%d > %d)." % [total_level(), GameRules.CAMP_MAX_TOTAL_LEVEL])
	return errors


static func create_default() -> CampLayout:
	var camp := CampLayout.new()
	# Case de commandant au centre de la ligne arrière.
	camp.set_level(Vector2i(3, 0), GameRules.COMMANDER_CELL_LEVEL)
	return camp
