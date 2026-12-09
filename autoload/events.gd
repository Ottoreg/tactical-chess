extends Node
## Bus de signaux global (autoload « Events »).
## Permet à l'UI et au gameplay de communiquer sans dépendances directes.

@warning_ignore_start("unused_signal")
signal preparation_completed(team: Types.Team)
signal battle_started(first_team: Types.Team)
signal turn_started(team: Types.Team, turn_number: int)
signal action_points_changed(team: Types.Team, available: int, reserve: int)
signal unit_selected(unit: UnitState)
signal unit_moved(unit: UnitState, from: Vector2i, to: Vector2i)
signal unit_damaged(unit: UnitState, amount: int)
signal unit_eliminated(unit: UnitState)
signal battle_ended(winner: Types.Team)
@warning_ignore_restore("unused_signal")
