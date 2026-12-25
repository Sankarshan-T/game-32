extends Control

const WORLD = "res://scenes/world.tscn"
const INSTRUCTIONS_SCENE := "res://scenes/instructions.tscn"
@onready var constrols_panel: PopupPanel = $ConstrolsPanel

var is_starting: bool = false


func _on_play_pressed() -> void:
	if is_starting:
		return
	is_starting = true

	SceneManager.change_scene(INSTRUCTIONS_SCENE)

func _on_controls_pressed() -> void:
	constrols_panel.popup_centered()
