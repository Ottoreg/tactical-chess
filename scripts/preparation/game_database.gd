class_name GameDatabase
extends RefCounted
## Accès centralisé aux données (.tres) du dossier data/.

const FACTION_PATHS := {
	&"pantomorphes": "res://data/factions/pantomorphes.tres",
	&"provecteens": "res://data/factions/provecteens.tres",
	&"androphibiens": "res://data/factions/androphibiens.tres",
}

const COMMON_UNIT_PATHS := {
	&"fantassin": "res://data/units/fantassin.tres",
	&"combattant": "res://data/units/combattant.tres",
	&"gardien": "res://data/units/gardien.tres",
	&"tireur": "res://data/units/tireur.tres",
	&"soutien": "res://data/units/soutien.tres",
	&"specialiste": "res://data/units/specialiste.tres",
}


static func faction(id: StringName) -> FactionData:
	return load(FACTION_PATHS[id]) as FactionData


static func all_factions() -> Array[FactionData]:
	var result: Array[FactionData] = []
	for id: StringName in FACTION_PATHS:
		result.append(faction(id))
	return result


static func common_unit(id: StringName) -> UnitData:
	return load(COMMON_UNIT_PATHS[id]) as UnitData
