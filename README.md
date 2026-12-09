# Tactical Chess

**▶ Jouer dans le navigateur : https://ottoreg.github.io/tactical-chess/**

Jeu de stratégie au tour par tour, développé avec **Godot 4.7** (GDScript).

Deux armées de 16 unités s'affrontent sur un plateau 8x8 à niveaux, dans le monde de Heraclaw.
Le premier joueur qui élimine le commandant adverse (ou toute son armée) remporte la bataille.
Le document de conception complet est dans [`docs/GDD.pdf`](docs/GDD.pdf).

## Le jeu en bref

| Système | Règle (GDD) | Où dans le code |
| --- | --- | --- |
| Plateau | 8x8, 4 niveaux (0 à 3). Les 4 lignes centrales sont au niveau 0. | `scripts/board/board_model.gd` |
| Hauteur | Plus haut que sa cible = avantage, plus bas = désavantage. | `scripts/battle/combat_resolver.gd` |
| Factions | Pantomorphes (offensive), Provectéens (défensive), Androphibiens (équilibrée). | `data/factions/`, `scripts/factions/` |
| Commandants | 3 par faction, unique dans l'armée, placé sur une case de niveau 3. | `data/commanders/` |
| Unités | Fantassin, Combattant, Gardien, Tireur, Soutien, Spécialiste. Une compétence d'attaque, de déplacement et une spéciale. | `data/units/`, `scripts/units/` |
| Préparation | 1. faction + commandant, 2. sous-unités (garnison), 3. camp, 4. placement. | `scripts/army/`, `scripts/preparation/`, `scenes/preparation/` |
| Camp | 2 lignes x 8 cases, niveaux 1 à 3, au moins une case de niveau 3, total ≤ 26. | `scripts/board/camp_layout.gd` |
| Points d'action | 3 PA par tour, les PA non utilisés vont en réserve (max 3). Actions de 1 à 3 PA. | `scripts/core/action_points.gd` |
| Tours | Premier joueur tiré au hasard. | `scripts/core/turn_manager.gd` |
| Victoire | Commandant adverse ou toute l'armée adverse éliminé. | `scripts/battle/victory_checker.gd` |

Toutes les constantes de règles sont centralisées dans `scripts/core/game_rules.gd`.

## Ouvrir le projet

1. Installer [Godot 4.7](https://godotengine.org/download) (version standard, pas besoin de la version .NET).
2. Lancer Godot, cliquer sur **Importer** et choisir le fichier `project.godot` à la racine du repo.
3. Appuyer sur **F5** pour lancer le jeu.

Le menu principal propose :
- **Préparer une partie** : chaque joueur, l'un après l'autre, choisit sa faction et son commandant,
  compose son armée (garnison), crée son camp puis place ses unités, avant la bataille ;
- **Bataille de démo** : bataille directe avec des armées et des camps par défaut.

## Jouer dans le navigateur

Le jeu est en ligne sur **https://ottoreg.github.io/tactical-chess/**.

Il est exporté pour le Web (preset « Web » dans `export_presets.cfg`, sans threads pour être
compatible avec n'importe quel hébergeur statique) et publié automatiquement sur **GitHub Pages**
à chaque push sur `main` (workflow `.github/workflows/web.yml`).

Pré-requis côté GitHub : *Settings > Pages > Build and deployment > Source : GitHub Actions*.
Pages sur un repo privé nécessite un compte GitHub payant ; sinon il faut rendre le repo public.

Export local : Projet > Exporter > Web (installer d'abord les modèles d'export depuis l'éditeur),
puis servir le dossier `build/web/` avec un serveur HTTP (par ex. `python3 -m http.server`).

## Arborescence

```
autoload/            Singletons : Events (bus de signaux), GameSession (état entre les scènes)
scripts/
  core/              Types, constantes de règles, points d'action, tours
  board/             Modèle du plateau, camp, affichage du plateau
  units/             Données d'unité, état en bataille, compétences, pion
  factions/          Données de faction et de commandant
  army/              Composition d'armée et validation de garnison
  preparation/       Base de données, armées par défaut, écrans de préparation
  battle/            Contrôleur de bataille, combat, conditions de victoire
  ui/                Menus
scenes/              Scènes .tscn (main, preparation, battle, board, units)
data/                Ressources .tres éditables dans l'inspecteur (factions, commandants, unités)
assets/              Art, audio, polices
tests/               Tests des règles (sans addon externe)
docs/                GDD
```

Principe : la **logique** (`BoardModel`, `TurnManager`, `ActionPoints`, `CombatResolver`...) est
séparée de l'**affichage** (`BoardView`, `UnitView`, HUD). On peut donc remplacer la vue 2D provisoire
par une vue 3D ou isométrique sans toucher aux règles.

## Ajouter du contenu

- **Une unité** : dans l'éditeur, clic droit sur `data/units/` > Nouvelle ressource > `UnitData`.
  Pour une unité propre à une faction, renseigner `faction_id` et l'ajouter à `unique_units` de la faction.
- **Une compétence** : créer une ressource `AbilityData` (type, coût 1 à 3 PA, portée) et l'assigner à une unité.
- **Un commandant** : ressource `CommanderData` dans `data/commanders/`, à ajouter à `commanders` de sa faction.

## Tests

```sh
godot --headless --import
godot --headless -s res://tests/run_tests.gd
godot --headless res://tests/smoke_test.tscn   # ouvre chaque écran
```

Les tests tournent aussi automatiquement sur GitHub Actions à chaque pull request.

## Règles validées (hors GDD)

Ces points n'étaient pas fixés par le GDD et ont été validés le 9 décembre 2026 :

- **Garnison maximale** de l'armée : 24 (`MAX_GARRISON`), pour 15 sous-unités au plus.
- **Camp** : toutes les cases sont au moins de niveau 1, au moins une est de niveau 3, total ≤ 26.
- **Avantage de hauteur** : ±1 fixe, quel que soit l'écart de niveau (`HEIGHT_ADVANTAGE`).
- **Déplacement** : comme un roi (diagonales comprises), avec une portée propre à chaque unité.

Restent à définir : statistiques définitives des unités, formule de dégâts, noms des commandants
androphibiens. Monétisation et plateau physique connecté sont hors périmètre pour l'instant.
