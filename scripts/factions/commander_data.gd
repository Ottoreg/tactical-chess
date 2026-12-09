class_name CommanderData
extends UnitData
## Un commandant : unité unique qui définit et amplifie le style de son armée.

@export_multiline var lore: String


func _init() -> void:
	role = Types.UnitRole.COMMANDER
	garrison_cost = 0
