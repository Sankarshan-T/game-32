class_name TransitionDoor2D
extends Area2D

@export_file("*.tscn") var target_scene: String = ""

@export_group("Lock Conditions")
@export var required_flag: String = ""
@export var required_collectibles: int = 0

@export_group("Rewards & Visuals")
@export var completion_flag: String = ""

@onready var locked_sprite: Sprite2D = $StaticBody2D/DoorLocked
@onready var unlocked_sprite: Sprite2D = $StaticBody2D/DoorClosed

var triggered: bool = false
var is_unlocked: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_update_lock_status()


func _update_lock_status() -> void:
	var has_flag_condition = (required_flag == "" or GameState.has_flag(required_flag))
	var has_collectible_condition = (required_collectibles <= 0 or GameState.collectibles >= required_collectibles)

	if has_flag_condition and has_collectible_condition:
		is_unlocked = true
		if locked_sprite:
			locked_sprite.hide()
		if unlocked_sprite:
			unlocked_sprite.show()
	else:
		is_unlocked = false
		if locked_sprite:
			locked_sprite.show()
		if unlocked_sprite:
			unlocked_sprite.hide()


func _on_body_entered(body: Node2D) -> void:
	if not (body is CharacterBody2D):
		return

	if triggered or target_scene == "":
		return

	_update_lock_status()

	if not is_unlocked:
		if required_flag != "" and not GameState.has_flag(required_flag):
			AlertPopup.show_alert("This door is currently locked, make sure to finish previous levels")
		elif required_collectibles > 0 and GameState.collectibles < required_collectibles:
			var needed = required_collectibles - GameState.collectibles
			AlertPopup.show_alert("Need %d more coins to open" % needed)
		return

	triggered = true
	body.set_physics_process(false)

	if completion_flag != "":
		GameState.set_flag(completion_flag, true)

	SceneManager.change_scene(target_scene)
