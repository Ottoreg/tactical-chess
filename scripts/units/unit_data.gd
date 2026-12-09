class_name UnitData
extends Resource
## Définition statique d'un type d'unité (données éditables dans l'inspecteur).

@export var id: StringName
@export var display_name: String
@export_multiline var description: String
@export var role: Types.UnitRole = Types.UnitRole.FANTASSIN
## Identifiant de faction. Vide = unité de base commune à toutes les factions.
@export var faction_id: StringName
## Place occupée dans l'armée (unité légère = 1, lourde = 3...).
@export_range(0, 5) var garrison_cost: int = 1

@export_group("Statistiques")
@export var max_hp: int = 10
@export var attack: int = 3
@export var defense: int = 1
@export var move_range: int = 1
@export var attack_range: int = 1

@export_group("Compétences")
## Chaque unité a une compétence d'attaque, une de déplacement et une spéciale.
@export var attack_ability: AbilityData
@export var move_ability: AbilityData
@export var special_ability: AbilityData


func is_commander() -> bool:
	return role == Types.UnitRole.COMMANDER


func is_common() -> bool:
	return faction_id == &""
