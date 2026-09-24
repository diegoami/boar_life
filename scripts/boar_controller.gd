extends CharacterBody3D

@export var walk_speed := 2.2
@export var run_speed := 4.4
@export var turn_speed := 7.0
@export var controller_deadzone := 0.18

@onready var animation_player: AnimationPlayer = $BoarVisual/AnimationPlayer

const LOOPING_ANIMATIONS := [&"Idle", &"Walk", &"Run"]

var current_animation: StringName = &""
var locomotion_mode: StringName = &"Idle"
var one_shot_active := false
var animation_queue: Array[StringName] = []
var left_trigger_was_pressed := false
## While free look is held, the boar steers by the camera as it was when free
## look was pressed, so the camera can swing round without turning its way.
var view_held := false
var held_view := Basis.IDENTITY


func _ready() -> void:
	_configure_animation_loops()
	animation_player.animation_finished.connect(_on_animation_finished)
	_play_animation(&"Idle", 1.0)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.pressed:
		_handle_joypad_button(event.button_index)
		return
	if not (event is InputEventKey and event.pressed and not event.echo):
		return

	match event.physical_keycode:
		KEY_1:
			_set_locomotion(&"Idle")
		KEY_2:
			_set_locomotion(&"Walk")
		KEY_3:
			_set_locomotion(&"Run")
		KEY_4:
			_play_one_shot(&"Attack2" if event.shift_pressed else &"Attack1")
		KEY_5:
			_play_one_shot(&"Hit1")
		KEY_6:
			_play_one_shot(&"Hit2")
		KEY_7:
			_play_one_shot(&"Death1")
		KEY_8:
			_play_one_shot(&"Death2")
		KEY_9:
			_play_sequence([&"StunGet", &"Stun", &"StunOut"])
		KEY_SPACE:
			_set_locomotion(&"Idle")


func _handle_joypad_button(button: JoyButton) -> void:
	match button:
		JOY_BUTTON_A:
			_set_locomotion(&"Idle")
		JOY_BUTTON_X:
			_play_one_shot(&"Hit1")
		JOY_BUTTON_Y:
			_play_one_shot(&"Hit2")
		JOY_BUTTON_LEFT_SHOULDER:
			_play_sequence([&"StunGet", &"Stun", &"StunOut"])
		JOY_BUTTON_RIGHT_SHOULDER:
			_play_one_shot(&"Attack2")
		JOY_BUTTON_DPAD_LEFT:
			_play_one_shot(&"Death1")
		JOY_BUTTON_DPAD_RIGHT:
			_play_one_shot(&"Death2")


func _physics_process(delta: float) -> void:
	var controller_running := _update_controller_triggers()
	var movement_input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var controller_input := _get_controller_movement()
	if controller_input.length() > movement_input.length():
		movement_input = controller_input

	var camera := get_viewport().get_camera_3d()
	if not Input.is_action_pressed("free_look"):
		view_held = false
	elif not view_held and camera != null:
		held_view = camera.global_basis
		view_held = true
	var direction := Vector3(movement_input.x, 0.0, movement_input.y)
	if view_held or camera != null:
		var view := held_view if view_held else camera.global_basis
		var camera_right := view.x
		camera_right.y = 0.0
		camera_right = camera_right.normalized()
		var camera_forward := -view.z
		camera_forward.y = 0.0
		camera_forward = camera_forward.normalized()
		direction = camera_right * movement_input.x + camera_forward * -movement_input.y

	if direction.length_squared() > 0.01:
		direction = direction.normalized()
		var target_angle := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, target_angle, 1.0 - exp(-turn_speed * delta))
		var should_run := locomotion_mode == &"Run" or controller_running
		var movement_speed := run_speed if should_run else walk_speed
		velocity.x = direction.x * movement_speed
		velocity.z = direction.z * movement_speed
		if not one_shot_active:
			_play_animation(&"Run" if should_run else &"Walk", 1.0)
	else:
		velocity.x = move_toward(velocity.x, 0.0, run_speed * 8.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, run_speed * 8.0 * delta)
		if not one_shot_active:
			_play_animation(locomotion_mode, 1.0)

	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = -0.1

	move_and_slide()


## True while the boar plays one of its attacks; the sow runs from it.
func is_attacking() -> bool:
	return one_shot_active and current_animation in [&"Attack1", &"Attack2"]


func _update_controller_triggers() -> bool:
	var controllers := Input.get_connected_joypads()
	if controllers.is_empty():
		left_trigger_was_pressed = false
		return false

	var device_id: int = controllers[0]
	var left_trigger_pressed := Input.get_joy_axis(device_id, JOY_AXIS_TRIGGER_LEFT) > 0.5
	var right_trigger_pressed := Input.get_joy_axis(device_id, JOY_AXIS_TRIGGER_RIGHT) > 0.5
	if left_trigger_pressed and not left_trigger_was_pressed:
		_play_one_shot(&"Attack1")
	left_trigger_was_pressed = left_trigger_pressed
	return right_trigger_pressed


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


func _configure_animation_loops() -> void:
	for animation_name in animation_player.get_animation_list():
		var animation := animation_player.get_animation(animation_name)
		if animation != null:
			animation.loop_mode = (
				Animation.LOOP_LINEAR if animation_name in LOOPING_ANIMATIONS else Animation.LOOP_NONE
			)


func _set_locomotion(animation_name: StringName) -> void:
	one_shot_active = false
	animation_queue.clear()
	locomotion_mode = animation_name
	_play_animation(animation_name, 1.0, true)


func _play_one_shot(animation_name: StringName) -> void:
	animation_queue.clear()
	one_shot_active = true
	_play_animation(animation_name, 1.0, true)


func _play_sequence(sequence: Array[StringName]) -> void:
	animation_queue = sequence.duplicate()
	one_shot_active = true
	_play_next_queued_animation()


func _play_next_queued_animation() -> void:
	if animation_queue.is_empty():
		one_shot_active = false
		current_animation = &""
		return
	var next_animation: StringName = animation_queue.pop_front()
	_play_animation(next_animation, 1.0, true)


func _on_animation_finished(_animation_name: StringName) -> void:
	if not one_shot_active:
		return
	if not animation_queue.is_empty():
		_play_next_queued_animation()
	else:
		one_shot_active = false
		current_animation = &""


func _play_animation(animation_name: StringName, playback_speed: float, restart := false) -> void:
	animation_player.speed_scale = playback_speed
	if not restart and current_animation == animation_name and animation_player.is_playing():
		return
	current_animation = animation_name
	animation_player.play(animation_name, 0.18)
