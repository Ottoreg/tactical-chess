class_name ArmyFactory
extends RefCounted
## Armées, camps et déploiements par défaut, utilisés par la bataille de démo
## tant que les écrans de préparation ne sont pas implémentés.

const DEFAULT_SUB_UNITS := {
	&"fantassin": 6,
	&"combattant": 3,
	&"tireur": 2,
	&"soutien": 2,
	&"gardien": 1,
	&"specialiste": 1,
}


static func default_army(faction_id: StringName) -> ArmyComposition:
	var army := ArmyComposition.new()
	fill_default(army, GameDatabase.faction(faction_id))
	return army


## Remplit une armée existante avec la composition par défaut.
static func fill_default(army: ArmyComposition, faction_data: FactionData) -> void:
	army.faction = faction_data
	army.commander = faction_data.commanders[0]
	army.sub_units.clear()
	for unit_id: StringName in DEFAULT_SUB_UNITS:
		for i in DEFAULT_SUB_UNITS[unit_id]:
			army.sub_units.append(GameDatabase.common_unit(unit_id))


## Déploiement automatique (étape 4) : commandant sur la première case de niveau 3,
## sous-unités sur les autres cases, ligne avant d'abord.
## Retourne un Dictionary { Vector2i (case locale du camp) : UnitData }.
static func auto_deploy(army: ArmyComposition, camp: CampLayout) -> Dictionary:
	var placement := {}
	var commander_cell: Vector2i = camp.commander_cells()[0]
	placement[commander_cell] = army.commander
	var free_cells: Array[Vector2i] = []
	for y in range(GameRules.CAMP_ROWS - 1, -1, -1):
		for x in GameRules.BOARD_SIZE:
			var cell := Vector2i(x, y)
			if cell != commander_cell:
				free_cells.append(cell)
	for i in mini(army.sub_units.size(), free_cells.size()):
		placement[free_cells[i]] = army.sub_units[i]
	return placement
