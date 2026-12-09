class_name DeploymentRules
extends RefCounted
## Règles de placement (étape 4 de la préparation) :
## le commandant sur une case de niveau 3, les sous-unités librement sur les autres cases.
##
## Un placement est un Dictionary { Vector2i (case locale du camp) : UnitData }.


static func validate(army: ArmyComposition, camp: CampLayout, placement: Dictionary) -> PackedStringArray:
	var errors := PackedStringArray()
	var expected := {}  # UnitData -> nombre attendu
	for unit in army.sub_units:
		expected[unit] = expected.get(unit, 0) + 1
	var placed := {}  # UnitData -> nombre placé
	var commander_count := 0
	for cell: Vector2i in placement:
		var unit: UnitData = placement[cell]
		if not CampLayout.is_inside(cell):
			errors.append("Unité placée hors du camp.")
		elif unit == army.commander:
			commander_count += 1
			if camp.get_level(cell) != GameRules.COMMANDER_CELL_LEVEL:
				errors.append("Le commandant doit être sur une case de niveau 3.")
		else:
			placed[unit] = placed.get(unit, 0) + 1
	if commander_count == 0:
		errors.append("Le commandant n'est pas placé.")
	elif commander_count > 1:
		errors.append("Le commandant est placé plusieurs fois.")
	var missing := 0
	for unit: UnitData in expected:
		missing += maxi(expected[unit] - placed.get(unit, 0), 0)
	if missing > 0:
		errors.append("%d unité(s) restent à placer." % missing)
	for unit: UnitData in placed:
		if placed[unit] > expected.get(unit, 0):
			errors.append("Unité placée qui n'est pas dans l'armée : %s." % unit.display_name)
	return errors
