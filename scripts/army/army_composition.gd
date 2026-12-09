class_name ArmyComposition
extends Resource
## Composition d'une armée (étapes 1 et 2 de la préparation).

@export var faction: FactionData
@export var commander: CommanderData
## Les sous-unités peuvent être choisies plusieurs fois.
@export var sub_units: Array[UnitData] = []


func total_garrison() -> int:
	var total := 0
	for unit in sub_units:
		total += unit.garrison_cost
	return total


func count_of(unit: UnitData) -> int:
	return sub_units.count(unit)


func can_add(unit: UnitData) -> bool:
	return unit != null and not unit.is_commander() \
		and sub_units.size() < GameRules.MAX_SUB_UNITS \
		and total_garrison() + unit.garrison_cost <= GameRules.MAX_GARRISON


func add_unit(unit: UnitData) -> bool:
	if not can_add(unit):
		return false
	sub_units.append(unit)
	return true


func remove_unit(unit: UnitData) -> bool:
	var index := sub_units.find(unit)
	if index < 0:
		return false
	sub_units.remove_at(index)
	return true


## Change de faction : choisit son premier commandant et retire les unités
## propres à l'ancienne faction.
func set_faction(new_faction: FactionData) -> void:
	if new_faction == faction:
		return
	faction = new_faction
	commander = new_faction.commanders[0] if new_faction and not new_faction.commanders.is_empty() else null
	var kept: Array[UnitData] = []
	for unit in sub_units:
		if unit.is_common() or (new_faction != null and unit.faction_id == new_faction.id):
			kept.append(unit)
	sub_units = kept


func unit_count() -> int:
	return sub_units.size() + (1 if commander != null else 0)


## Retourne la liste des erreurs. Vide = armée valide.
func validate() -> PackedStringArray:
	var errors := PackedStringArray()
	if faction == null:
		errors.append("Aucune faction choisie.")
	if commander == null:
		errors.append("Aucun commandant choisi.")
	elif faction != null and not faction.commanders.has(commander):
		errors.append("Le commandant n'appartient pas à la faction.")
	if sub_units.size() > GameRules.MAX_SUB_UNITS:
		errors.append("Trop de sous-unités (%d > %d)." % [sub_units.size(), GameRules.MAX_SUB_UNITS])
	if total_garrison() > GameRules.MAX_GARRISON:
		errors.append("Garnison dépassée (%d > %d)." % [total_garrison(), GameRules.MAX_GARRISON])
	for unit in sub_units:
		if unit.is_commander():
			errors.append("Un commandant ne peut pas être une sous-unité.")
		elif not unit.is_common() and (faction == null or unit.faction_id != faction.id):
			errors.append("%s n'appartient pas à la faction." % unit.display_name)
	return errors
