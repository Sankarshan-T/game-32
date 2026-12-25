extends CanvasLayer

@export_file("*.tscn") var start_scene: String = "res://scenes/world.tscn"
@export_file("*.tscn") var main_scene: String = "res://scenes/world.tscn"

@onready var panel: PanelContainer = $CenterContainer/PanelContainer
@onready var title_label: Label = $CenterContainer/PanelContainer/VBoxContainer/TitleLabel
@onready var subtitle_label: Label = $CenterContainer/PanelContainer/VBoxContainer/SubtitleLabel
@onready var stats_label: Label = $CenterContainer/PanelContainer/VBoxContainer/StatsLabel
@onready var restart_button: Button = $CenterContainer/PanelContainer/VBoxContainer/ButtonContainer/RestartButton
@onready var quit_button: Button = $CenterContainer/PanelContainer/VBoxContainer/ButtonContainer/QuitButton


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	var panel_style = panel.get_theme_stylebox("panel").duplicate() as StyleBoxFlat

	if GameState.game_won:
		title_label.text = "YOU WIN!"
		title_label.modulate = Color("#4ade80")
		subtitle_label.text = GameState.end_message if GameState.end_message != "" else "All levels cleared!"
		if panel_style:
			panel_style.border_color = Color("#4ade80")
	else:
		title_label.text = "YOU LOSE"
		title_label.modulate = Color("#f87171")
		subtitle_label.text = GameState.end_message if GameState.end_message != "" else "Better luck next time."
		if panel_style:
			panel_style.border_color = Color("#f87171")

	if panel_style:
		panel.add_theme_stylebox_override("panel", panel_style)

	stats_label.text = "Collectibles Gathered: %d" % GameState.collectibles

	await get_tree().process_frame
	panel.pivot_offset = panel.size / 2.0
	panel.scale = Vector2(0.9, 0.9)
	var tween = create_tween()
	tween.tween_property(panel, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_restart_pressed() -> void:
	GameState.reset_state()
	GameState.active_game_over = null
	queue_free()
	SceneManager.change_scene(start_scene)

func _on_quit_pressed() -> void:
	SceneManager.change_scene(main_scene)
