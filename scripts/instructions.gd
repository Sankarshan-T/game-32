extends Control

@export_file("*.tscn") var next_scene: String = "res://scenes/world.tscn" # Set this to your WORLD scene
@export var display_time: float = 7.0

var transitioning: bool = false

func _ready() -> void:
	await get_tree().create_timer(display_time).timeout
	_go_to_game()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		_go_to_game()
	elif event is InputEventMouseButton and event.pressed:
		_go_to_game()


func _go_to_game() -> void:
	if transitioning:
		return
	transitioning = true
	SceneManager.change_scene(next_scene)
