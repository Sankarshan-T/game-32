extends CanvasLayer

@onready var panel_container: PanelContainer = $PanelContainer
@onready var message_label: Label = $PanelContainer/MarginContainer/MessageLabel

var active_tween: Tween

func _ready() -> void:
	panel_container.modulate.a = 0.0
	panel_container.hide()

func show_alert(text: String, duration: float = 2.0) -> void:
	if active_tween and active_tween.is_valid():
		active_tween.kill()
	
	message_label.text = text
	panel_container.show()
	panel_container.modulate.a = 0.0
	
	active_tween = create_tween()
	active_tween.tween_property(panel_container, "modulate:a", 1.0, 0.2)
	active_tween.tween_interval(duration)
	active_tween.tween_property(panel_container, "modulate:a", 0.0, 0.3)
	active_tween.tween_callback(panel_container.hide)
