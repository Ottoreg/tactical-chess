extends Control
## Menu principal provisoire.


func _ready() -> void:
	%DemoButton.pressed.connect(_on_demo_pressed)
	%PrepareButton.pressed.connect(_on_prepare_pressed)
	%QuitButton.pressed.connect(get_tree().quit)
	%DemoButton.grab_focus()


func _on_demo_pressed() -> void:
	GameSession.reset()
	GameSession.go_to(GameSession.SCENE_BATTLE)


func _on_prepare_pressed() -> void:
	GameSession.reset()
	GameSession.go_to(GameSession.SCENE_ARMY_BUILDER)
