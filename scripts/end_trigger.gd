extends Area3D

@export var win_message: String = "You passed!"

var triggered: bool = false
func _process(delta: float) -> void:
	pass


func _on_body_entered(body: Node3D) -> void:
	if triggered: return
	
	if body is CharacterBody3D:
		triggered = true
		body.set_physics_process(false)
		GameState.trigger_game_over(true, win_message)
