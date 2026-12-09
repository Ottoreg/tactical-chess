class_name AbilityData
extends Resource
## Une compétence d'unité (attaque, déplacement ou spéciale).
## Le coût en points d'action va de 1 à 3 selon le potentiel de l'action.

@export var id: StringName
@export var display_name: String
@export_multiline var description: String
@export var kind: Types.AbilityKind = Types.AbilityKind.ATTACK
@export_range(1, 3) var ap_cost: int = 1
@export_range(0, 7) var min_range: int = 1
@export_range(0, 7) var max_range: int = 1
## Puissance générique (dégâts, soin, bonus...). Interprétée selon `kind`.
@export var power: int = 0
