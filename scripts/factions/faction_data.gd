class_name FactionData
extends Resource
## Une faction : tendance, commandants disponibles et unités uniques.

@export var id: StringName
@export var display_name: String
@export var tendency: Types.Tendency = Types.Tendency.BALANCED
@export_multiline var description: String
@export var color: Color = Color.WHITE
@export var commanders: Array[CommanderData] = []
## Unités propres à la faction, en plus de la base commune.
@export var unique_units: Array[UnitData] = []


func tendency_name() -> String:
	match tendency:
		Types.Tendency.OFFENSIVE:
			return "Offensive"
		Types.Tendency.DEFENSIVE:
			return "Défensive"
		_:
			return "Équilibrée"
