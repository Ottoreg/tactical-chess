class_name CombatResolver
extends RefCounted
## Résolution des attaques. Formules provisoires, à équilibrer.
##
## Règle de hauteur (GDD § Plateau) : une unité plus haute que sa cible gagne un
## avantage ; une unité plus basse subit un désavantage en attaquant l'unité en supériorité.


static func height_modifier(attacker_level: int, defender_level: int) -> int:
	if attacker_level > defender_level:
		return GameRules.HEIGHT_ADVANTAGE
	if attacker_level < defender_level:
		return -GameRules.HEIGHT_ADVANTAGE
	return 0


static func compute_damage(attacker: UnitState, defender: UnitState, board: BoardModel) -> int:
	var modifier := height_modifier(board.get_level(attacker.cell), board.get_level(defender.cell))
	var raw := attacker.data.attack + modifier - defender.data.defense
	return maxi(raw, GameRules.MIN_DAMAGE)


static func can_attack(attacker: UnitState, defender: UnitState) -> bool:
	if attacker.team == defender.team or not attacker.is_alive() or not defender.is_alive():
		return false
	return BoardModel.distance(attacker.cell, defender.cell) <= attacker.data.attack_range
