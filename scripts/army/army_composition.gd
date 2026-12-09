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
