extends SceneTree
## Checks the camera: free look, held with the right mouse button or the right
## stick pressed in, keeps the way the boar walks while the camera swings round
## to face it, and lets go on release; the tilt stops at its bounds; the mouse
## wheel and the D-pad zoom between their bounds, and the camera glides there.
## The test sends the input events a mouse and a pad send.
##
##   godot --headless --path . --fixed-fps 60 --script res://tools/test_camera.gd
##
## Without --headless it also drags the mouse through the tilt bounds, and
## `-- --shots=<dir>` saves the boar walking towards the camera and away from
## it, the lowest and highest tilt, and the nearest and widest zoom.

const MAIN_SCENE := "res://scenes/main.tscn"
## The fox and the sow wander by their own draws: seeded, so every run is the
## same (review 011, finding 1).
const SEED := 1902
## In the clearing, with room to walk 7 m either way along z.
const START := Vector3(0.0, 0.03, 4.0)
## Where the camera looks: a little above the boar's feet.
const LOOK_HEIGHT := 0.62
## How far the boar's way may wander while free look holds it.
const HELD_SLACK := 3.0
## The slowest the boar may go while free look holds its way, as a share of
## its walk: it walks on at full speed.
const HELD_PACE := 0.8
## How far the boar's way and face may be from where they should point once it
## has turned: it turns quickly but eases in.
const AIM_SLACK := 10.0
## The tilt and zoom bounds a player should see: about 3° to 70°, 3 m to 12 m.
const TILT_LOW := 3.0
const TILT_HIGH := 70.0
const TILT_SLACK := 1.5
const ZOOM_NEAR := 3.0
const ZOOM_FAR := 12.0
const ZOOM_SLACK := 0.1
## The right stick below full tilt turns and tilts the camera at the stick's
## own share of full speed; inside the 0.16 deadzone the owner has played it
## does not move it. The samples bracket the deadzone closely, 0.15 and 0.2
## (review 006, round 02, finding 1: 0.1 and 0.3 let a deadzone of 0.28 by).
const DEADZONE := 0.16
const STICK_TILTS := [0.1, 0.15, 0.2, 0.3, 0.5]
const STICK_SLACK := 0.02

var world: Node3D
var boar: CharacterBody3D
var camera: Camera3D
var failures := 0
var shots_dir := ""

## While set, each physics frame records how far the boar's way strays from it.
var held_heading := Vector3.ZERO
var held_stray := 0.0
var held_slowest := INF
var zoom_low := INF
var zoom_high := -INF


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots_dir = arg.trim_prefix("--shots=")
	world = load(MAIN_SCENE).instantiate()
	world.get_node("Fox").rng_seed = SEED
	world.get_node("Sow").rng_seed = SEED
	root.add_child(world)
	boar = world.get_node("Boar")
	camera = world.get_node("Camera3D")
	physics_frame.connect(_watch)
	_run.call_deferred()


func _run() -> void:
	await _physics_frames(30)
	boar.global_position = START
	boar.velocity = Vector3.ZERO
	world.orbit_yaw = 0.0
	await _physics_frames(90)
	await _free_look("the right mouse button", func(pressed: bool) -> void: _mouse_button(MOUSE_BUTTON_RIGHT, pressed), PI, false)
	await _free_look("the right stick pressed in", func(pressed: bool) -> void: _pad_button(JOY_BUTTON_RIGHT_STICK, pressed), PI * 0.5, true)
	await _stick_response()
	await _tilt()
	await _mouse_tilt()
	await _zoom_with_wheel()
	await _zoom_with_pad()
	_check(zoom_low >= ZOOM_NEAR and zoom_high <= ZOOM_FAR,
		"the zoom never leaves %.0f–%.0f m (%.2f to %.2f m over the whole test)" % [ZOOM_NEAR, ZOOM_FAR, zoom_low, zoom_high])

	if failures == 0:
		print("test_camera: PASS")
		quit(0)
	else:
		print("test_camera: %d failure(s)" % failures)
		quit(1)


## Holds forward, and right too if `sideways`, then free look with `hold`,
## swings the camera `swing` radians round with the right stick, and lets go.
## While held the boar must walk on at its pace and keep its way; a half turn
## brings the camera round to its face. On release, the keys walk relative to
## the camera again.
func _free_look(label: String, hold: Callable, swing: float, sideways: bool) -> void:
	var keys := "forward and right" if sideways else "forward"
	Input.action_press("move_forward")
	if sideways:
		Input.action_press("move_right")
	await _physics_frames(45)
	var heading := _flat(boar.velocity).normalized()
	hold.call(true)
	await _physics_frames(2)
	held_heading = heading
	held_stray = 0.0
	held_slowest = INF
	var held_from := boar.global_position
	var held_frames := 0
	var yaw_before: float = world.orbit_yaw
	_stick(JOY_AXIS_RIGHT_X, 1.0)
	for frame in range(300):
		await physics_frame
		held_frames += 1
		if absf(world.orbit_yaw - yaw_before) >= swing:
			break
	_stick(JOY_AXIS_RIGHT_X, 0.0)
	var swung := rad_to_deg(absf(world.orbit_yaw - yaw_before))
	# The camera glides after the swing; the boar walks on meanwhile.
	await _physics_frames(60)
	held_frames += 60
	var stray := held_stray
	var slowest := held_slowest
	var covered := _flat(boar.global_position - held_from).length()
	held_heading = Vector3.ZERO
	_check(swung >= rad_to_deg(swing) and stray < HELD_SLACK,
		"with %s and %s held, the camera swings %.0f° and the boar keeps its way (strays %.1f°)" % [label, keys, swung, stray])
	var walk_speed: float = boar.walk_speed
	_check(slowest >= walk_speed * HELD_PACE and covered >= walk_speed * HELD_PACE * held_frames / 60.0,
		"with %s held, the boar walks on: %.2f m in %.1f s, never slower than %.2f m/s (its walk is %.1f m/s)"
			% [label, covered, held_frames / 60.0, slowest, walk_speed])
	if swing >= PI:
		var to_camera := camera.global_position - boar.global_position
		_check(_angle(boar.velocity, to_camera) < AIM_SLACK and _angle(_facing(), to_camera) < AIM_SLACK,
			"with the camera swung round to its face, the boar walks towards the camera (%.1f° off) and faces it (%.1f° off)"
				% [_angle(boar.velocity, to_camera), _angle(_facing(), to_camera)])
		await _shot("free_look_towards")

	hold.call(false)
	await _physics_frames(60)
	var way := _camera_forward().normalized()
	if sideways:
		way = (way + _flat(camera.global_basis.x).normalized()).normalized()
	_check(_angle(boar.velocity, way) < AIM_SLACK and _angle(_facing(), way) < AIM_SLACK,
		"with %s let go, holding %s walks relative to the camera again (%.1f° off, facing %.1f° off)"
			% [label, keys, _angle(boar.velocity, way), _angle(_facing(), way)])
	if swing >= PI:
		await _shot("released_away")
	Input.action_release("move_forward")
	Input.action_release("move_right")
	await _physics_frames(30)


## Holds the right stick part way to the right, then part way down: the camera
## turns, and tilts, at the stick's own share of full speed, and not at all
## inside the deadzone. Each tilt sample starts from the middle of the tilt
## range, so the bounds never cut it short (review 006, round 02, finding 1:
## the vertical axis was not sampled).
func _stick_response() -> void:
	var look_speed: float = world.controller_look_speed
	for axis: JoyAxis in [JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y]:
		var shares: Array[String] = []
		var wrong := false
		for tilt: float in STICK_TILTS:
			if axis == JOY_AXIS_RIGHT_Y:
				world.orbit_pitch = deg_to_rad((TILT_LOW + TILT_HIGH) * 0.5)
			_stick(axis, tilt)
			await _process_frames(1)
			var before: float = world.orbit_yaw if axis == JOY_AXIS_RIGHT_X else world.orbit_pitch
			await _process_frames(30)
			var after: float = world.orbit_yaw if axis == JOY_AXIS_RIGHT_X else world.orbit_pitch
			var share := absf(after - before) / (look_speed * 0.5)
			var expected := tilt if tilt >= DEADZONE else 0.0
			wrong = wrong or absf(share - expected) > STICK_SLACK
			shares.append("%.2f → %.2f" % [tilt, share])
		_stick(axis, 0.0)
		await _process_frames(30)
		_check(not wrong, "the right stick part way %s the camera at its own tilt's share of full speed, and not inside the %.2f deadzone (%s)"
			% ["right turns" if axis == JOY_AXIS_RIGHT_X else "down tilts", DEADZONE, ", ".join(shares)])


## Holds the right stick up, then down, well past the bounds.
func _tilt() -> void:
	for bound in [[-1.0, TILT_HIGH, "highest"], [1.0, TILT_LOW, "lowest"]]:
		_stick(JOY_AXIS_RIGHT_Y, bound[0])
		await _process_frames(60)
		var pitch_at_bound: float = world.orbit_pitch
		await _process_frames(60)
		var pitch_later: float = world.orbit_pitch
		_stick(JOY_AXIS_RIGHT_Y, 0.0)
		await _process_frames(90)
		var tilt := _tilt_seen()
		_check(absf(tilt - bound[1]) <= TILT_SLACK and is_equal_approx(pitch_at_bound, pitch_later),
			"holding the right stick %s, the camera tilts to %.1f° above the boar and holding 1 s more takes it no further (%.1f° then %.1f°)"
				% ["up" if bound[0] < 0.0 else "down", tilt, rad_to_deg(pitch_at_bound), rad_to_deg(pitch_later)])
		if bound[1] == TILT_LOW:
			var height := camera.global_position.y - boar.global_position.y
			_check(height > 0.5, "at the lowest tilt the camera stays above the ground (%.2f m above the boar's feet)" % height)
		await _shot("tilt_" + bound[2])
	world.orbit_pitch = 0.46
	await _process_frames(90)


## Drags the mouse up, then down, well past the bounds. Headless the mouse
## cannot be captured, so this runs only with a window: the frames run.
func _mouse_tilt() -> void:
	if DisplayServer.get_name() == "headless":
		print("  -- the mouse's tilt is checked only with a window (the frames run); headless the mouse cannot be captured")
		return
	_check(Input.mouse_mode == Input.MOUSE_MODE_CAPTURED, "with a window, the mouse is captured")
	for bound in [[-40.0, TILT_HIGH, "up"], [40.0, TILT_LOW, "down"]]:
		for frame in range(60):
			_mouse_motion(Vector2(0.0, bound[0]))
			await process_frame
		var pitch_at_bound: float = world.orbit_pitch
		for frame in range(60):
			_mouse_motion(Vector2(0.0, bound[0]))
			await process_frame
		var pitch_later: float = world.orbit_pitch
		await _process_frames(90)
		var tilt := _tilt_seen()
		_check(absf(tilt - bound[1]) <= TILT_SLACK and is_equal_approx(pitch_at_bound, pitch_later),
			"dragging the mouse %s, the camera tilts to %.1f° above the boar and 1 s more takes it no further (%.1f° then %.1f°)"
				% [bound[2], tilt, rad_to_deg(pitch_at_bound), rad_to_deg(pitch_later)])
	world.orbit_pitch = 0.46
	await _process_frames(90)


## One notch out, which the camera glides to; then far past each bound.
func _zoom_with_wheel() -> void:
	var before := _distance_seen()
	_wheel(MOUSE_BUTTON_WHEEL_DOWN, 1)
	var biggest_step := 0.0
	var last := before
	for frame in range(90):
		await process_frame
		biggest_step = maxf(biggest_step, absf(_distance_seen() - last))
		last = _distance_seen()
	var moved := last - before
	_check(moved > 0.3 and biggest_step < moved * 0.25,
		"one notch of the wheel down moves the camera out %.2f m, gliding (at most %.2f m in a frame)" % [moved, biggest_step])

	for bound in [[MOUSE_BUTTON_WHEEL_DOWN, ZOOM_FAR, "widest"], [MOUSE_BUTTON_WHEEL_UP, ZOOM_NEAR, "nearest"]]:
		_wheel(bound[0], 30)
		await _process_frames(150)
		var setting: float = world.camera_distance
		_wheel(bound[0], 10)
		await _process_frames(30)
		var seen := _distance_seen()
		_check(absf(seen - bound[1]) <= ZOOM_SLACK and is_equal_approx(setting, world.camera_distance),
			"thirty notches %s, the camera is %.2f m from the boar and ten more take it no further"
				% ["out" if bound[1] == ZOOM_FAR else "in", seen])
		await _shot("zoom_" + bound[2])


## Holds the D-pad down, then up; D-pad left stays the boar's Death1.
func _zoom_with_pad() -> void:
	var start: float = world.camera_distance
	_pad_button(JOY_BUTTON_DPAD_DOWN, true)
	await _process_frames(30)
	var after_half_second: float = world.camera_distance
	await _process_frames(150)
	var held_long: float = world.camera_distance
	_pad_button(JOY_BUTTON_DPAD_DOWN, false)
	await _process_frames(30)
	_check(after_half_second > start + 0.5 and held_long == ZOOM_FAR and world.camera_distance == ZOOM_FAR,
		"holding the D-pad down zooms out (%.1f m to %.1f m in 0.5 s) and stops at %.1f m" % [start, after_half_second, held_long])
	_pad_button(JOY_BUTTON_DPAD_UP, true)
	await _process_frames(180)
	_pad_button(JOY_BUTTON_DPAD_UP, false)
	await _process_frames(90)
	_check(world.camera_distance == ZOOM_NEAR and absf(_distance_seen() - ZOOM_NEAR) <= ZOOM_SLACK,
		"holding the D-pad up zooms in and stops at %.2f m" % _distance_seen())
	_pad_button(JOY_BUTTON_DPAD_LEFT, true)
	await _process_frames(30)
	_check(world.camera_distance == ZOOM_NEAR and boar.current_animation == &"Death1",
		"the D-pad left, held 0.5 s, still plays Death1 (plays '%s') and does not zoom (%.2f m)"
			% [boar.current_animation, world.camera_distance])
	_pad_button(JOY_BUTTON_DPAD_LEFT, false)
	boar._set_locomotion(&"Idle")


## Runs before every physics frame.
func _watch() -> void:
	if world == null or not world.is_inside_tree():
		return
	var distance: float = world.camera_distance
	zoom_low = minf(zoom_low, distance)
	zoom_high = maxf(zoom_high, distance)
	if held_heading != Vector3.ZERO:
		held_stray = maxf(held_stray, _angle(boar.velocity, held_heading))
		held_slowest = minf(held_slowest, _flat(boar.velocity).length())


# --- Input ---------------------------------------------------------------------

func _mouse_button(button: MouseButton, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.pressed = pressed
	Input.parse_input_event(event)


func _wheel(button: MouseButton, notches: int) -> void:
	for notch in range(notches):
		_mouse_button(button, true)
		_mouse_button(button, false)


func _pad_button(button: JoyButton, pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = pressed
	Input.parse_input_event(event)


func _mouse_motion(relative: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.relative = relative
	Input.parse_input_event(event)


func _stick(axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	Input.parse_input_event(event)


# --- Measures ------------------------------------------------------------------

## The camera's elevation above the point it looks at, in degrees.
func _tilt_seen() -> float:
	var offset := camera.global_position - _look_target()
	return rad_to_deg(asin(offset.y / offset.length()))


func _distance_seen() -> float:
	return camera.global_position.distance_to(_look_target())


func _look_target() -> Vector3:
	return boar.global_position + Vector3.UP * LOOK_HEIGHT


func _camera_forward() -> Vector3:
	return _flat(-camera.global_basis.z)


## Where the boar's snout points; it turns so that rotation.y is
## atan2(-way.x, -way.z).
func _facing() -> Vector3:
	return Vector3(-sin(boar.rotation.y), 0.0, -cos(boar.rotation.y))


## The angle between two directions on the ground, in degrees. A boar that
## stands still has no direction, so it counts as 180° off, never as on course.
func _angle(a: Vector3, b: Vector3) -> float:
	if _flat(a).length() < 0.01 or _flat(b).length() < 0.01:
		return 180.0
	return rad_to_deg(_flat(a).angle_to(_flat(b)))


func _flat(vector: Vector3) -> Vector3:
	return Vector3(vector.x, 0.0, vector.z)


func _physics_frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _process_frames(count: int) -> void:
	for frame in range(count):
		await process_frame


func _check(condition: bool, message: String) -> void:
	if condition:
		print("  ok — ", message)
	else:
		failures += 1
		push_error("test_camera: FAIL — " + message)


# --- Frames --------------------------------------------------------------------

func _taking_shots() -> bool:
	return shots_dir != "" and DisplayServer.get_name() != "headless"


func _shot(shot_name: String) -> void:
	if not _taking_shots():
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots_dir.path_join(shot_name + ".png"))
