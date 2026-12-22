extends Control

const WORLD = "res://scenes/world.tscn"
@onready var constrols_panel: PopupPanel = $ConstrolsPanel


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_play_pressed() -> void:
	SceneManager.change_scene(WORLD)


func _on_controls_pressed() -> void:
	constrols_panel.popup_centered()
