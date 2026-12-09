class_name GameRules
extends RefCounted
## Constantes de règles tirées du GDD. Centralisées ici pour l'équilibrage.
## Les valeurs marquées « À ÉQUILIBRER » ne sont pas fixées par le GDD.

# --- Plateau -----------------------------------------------------------------
const BOARD_SIZE := 8
const TEAM_COUNT := 2
## Chaque camp occupe 2 lignes (16 cases). Les 4 lignes centrales forment le champ de bataille.
const CAMP_ROWS := 2
const CAMP_CELL_COUNT := BOARD_SIZE * CAMP_ROWS
## Le plateau a 4 niveaux : 0 (champ de bataille) à 3.
const MIN_LEVEL := 0
const MAX_LEVEL := 3
const BATTLEFIELD_LEVEL := 0

# --- Camp --------------------------------------------------------------------
const CAMP_MIN_CELL_LEVEL := 1
const CAMP_MAX_CELL_LEVEL := 3
const COMMANDER_CELL_LEVEL := 3
const CAMP_MIN_COMMANDER_CELLS := 1
const CAMP_MAX_TOTAL_LEVEL := 26

# --- Armée -------------------------------------------------------------------
const ARMY_SIZE := 16
## Le commandant occupe une case, les sous-unités se placent sur les 15 restantes.
const MAX_SUB_UNITS := ARMY_SIZE - 1
## Limite de garnison de l'armée. À ÉQUILIBRER : le GDD ne fixe pas encore la valeur.
const MAX_GARRISON := 24

# --- Points d'action ---------------------------------------------------------
const AP_PER_TURN := 3
const AP_RESERVE_MAX := 3
const ACTION_COST_MIN := 1
const ACTION_COST_MAX := 3

# --- Combat ------------------------------------------------------------------
## Bonus/malus quand l'attaquant est plus haut/plus bas que sa cible. À ÉQUILIBRER.
const HEIGHT_ADVANTAGE := 1
const MIN_DAMAGE := 1
