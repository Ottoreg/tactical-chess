class_name Types
extends RefCounted
## Énumérations partagées par tout le jeu.

enum Team { PLAYER_1, PLAYER_2 }

## Tendance d'une faction (GDD § Factions).
enum Tendency { OFFENSIVE, DEFENSIVE, BALANCED }

## Types d'unités (GDD § Unités). COMMANDER est réservé au chef d'armée.
enum UnitRole { COMMANDER, FANTASSIN, COMBATTANT, GARDIEN, TIREUR, SOUTIEN, SPECIALISTE }

## Types de compétences. Une compétence spéciale peut être de n'importe quel type.
enum AbilityKind { ATTACK, MOVE, DEFENSE, SUPPORT, PLACEMENT, REINFORCEMENT }

## Phases d'une partie.
enum Phase { PREPARATION, BATTLE, GAME_OVER }

## Étapes de la préparation (GDD § Brique de gameplay - Préparation).
enum PreparationStep { FACTION_AND_COMMANDER, SUB_UNITS, CAMP, DEPLOYMENT }
