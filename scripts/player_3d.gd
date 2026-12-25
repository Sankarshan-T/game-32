extends CharacterBody3D

@export_group("Movement")
@export var speed: float = 5.5
@export var sprint_multiplier: float = 2.0
@export var jump_velocity: float = 7.5
@export var acceleration: float = 12.0
@export var deceleration: float = 10.0
@export var air_control: float = 4.0

@export_group("Camera")
@export var mouse_sensitivity: float = 0.0025
@export var camera_smoothing: float = 20.0

@onready var camera: Camera3D = $Camera3D

var target_yaw: float = 0.0
var target_pitch: float = 0.0


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	target_yaw = rotation.y
	target_pitch = camera.rotation.x


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		target_yaw -= event.relative.x * mouse_sensitivity
		target_pitch -= event.relative.y * mouse_sensitivity
		target_pitch = clamp(target_pitch, deg_to_rad(-89), deg_to_rad(89))


func _process(delta: float) -> void:
	var smooth_factor = 1.0 - exp(-camera_smoothing * delta)
	rotation.y = lerp_angle(rotation.y, target_yaw, smooth_factor)
	camera.rotation.x = lerp_angle(camera.rotation.x, target_pitch, smooth_factor)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_velocity

	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	var current_speed := speed * (sprint_multiplier if Input.is_action_pressed("speed") else 1.0)
	var target_velocity := direction * current_speed

	var rate: float
	if is_on_floor():
		rate = acceleration if direction else deceleration
	else:
		rate = air_control

	var move_blend = 1.0 - exp(-rate * delta)
	velocity.x = lerp(velocity.x, target_velocity.x, move_blend)
	velocity.z = lerp(velocity.z, target_velocity.z, move_blend)

	move_and_slide()
