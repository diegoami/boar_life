extends CharacterBody3D

@export var walk_speed := 2.2
@export var turn_speed := 7.0
@export var controller_deadzone := 0.18

@onready var animation_player: AnimationPlayer = $BoarVisual/AnimationPlayer

var current_animation := ""

func _ready() -> void:
	_make_animations_loop()
	_play_animation("Boar|Boar_Idle", 1.0)

func _physics_process(delta: float) -> void:
	var movement_input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var controller_input := _get_controller_movement()
	if controller_input.length() > movement_input.length():
		movement_input = controller_input

	var camera := get_viewport().get_camera_3d()
	var direction := Vector3(movement_input.x, 0.0, movement_input.y)
	if camera != null:
		var camera_right := camera.global_basis.x
		camera_right.y = 0.0
		camera_right = camera_right.normalized()
		var camera_forward := -camera.global_basis.z
		camera_forward.y = 0.0
		camera_forward = camera_forward.normalized()
		direction = camera_right * movement_input.x + camera_forward * -movement_input.y

	if direction.length_squared() > 0.01:
		direction = direction.normalized()
		var target_angle := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, target_angle, 1.0 - exp(-turn_speed * delta))
		velocity.x = direction.x * walk_speed
		velocity.z = direction.z * walk_speed
		_play_animation("Boar|Boar_WalkFast_F", 0.82)
	else:
		velocity.x = move_toward(velocity.x, 0.0, walk_speed * 8.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, walk_speed * 8.0 * delta)
		_play_animation("Boar|Boar_Idle", 1.0)

	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = -0.1

	move_and_slide()
	var flat_position := Vector2(global_position.x, global_position.z)
	if flat_position.length() > 23.0:
		flat_position = flat_position.normalized() * 23.0
		global_position.x = flat_position.x
		global_position.z = flat_position.y

func _get_controller_movement() -> Vector2:
	var controllers := Input.get_connected_joypads()
	if controllers.is_empty():
		return Vector2.ZERO
	var device_id: int = controllers[0]
	var value := Vector2(
		Input.get_joy_axis(device_id, JOY_AXIS_LEFT_X),
		Input.get_joy_axis(device_id, JOY_AXIS_LEFT_Y)
	)
	if value.length() < controller_deadzone:
		return Vector2.ZERO
	return value.limit_length(1.0)

func _make_animations_loop() -> void:
	if animation_player == null:
		return
	for animation_name in animation_player.get_animation_list():
		var animation := animation_player.get_animation(animation_name)
		if animation != null:
			animation.loop_mode = Animation.LOOP_LINEAR

func _play_animation(name: String, playback_speed: float) -> void:
	if animation_player == null:
		return
	animation_player.speed_scale = playback_speed
	if current_animation == name and animation_player.is_playing():
		return
	current_animation = name
	animation_player.play(name, 0.25)
