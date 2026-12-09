extends Control
## Écran générique d'une étape de préparation (placeholder).
## Chaque étape aura son propre script ; celui-ci gère seulement la navigation.

@export var step: Types.PreparationStep = Types.PreparationStep.FACTION_AND_COMMANDER
@export_file("*.tscn") var previous_scene: String = "res://scenes/main/main.tscn"
@export_file("*.tscn") var next_scene: String


func _ready() -> void:
	%BackButton.pressed.connect(GameSession.go_to.bind(previous_scene))
	%NextButton.pressed.connect(_on_next_pressed)


func _on_next_pressed() -> void:
	if next_scene.is_empty():
		return
	GameSession.go_to(next_scene)
