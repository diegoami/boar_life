extends SceneTree
## The demo plays the whole game by itself: started by P, it finds the five
## places, courts the sow without frightening her once, brings her home, gets
## the piglets and starts over; another key gives the boar back.
## Run: godot --headless --path . --fixed-fps 60 --script res://tools/test_demo.gd
## `-- --seed=N` runs it on another seed.

const SEED := 6106
## From the start to the piglets, in seconds of play: about twice the slowest
## seen.
const LIMIT := 330.0

var world: Node3D
var boar: CharacterBody3D
var sow: Sow
var demo: Autoplay
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var run_seed := SEED
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--seed="):
			run_seed = int(argument.trim_prefix("--seed="))
	seed(run_seed)
	_load()
	await _frames(10)
	_check(not demo.playing and not demo.banner.visible, "the game starts with the player in charge")
	_key(KEY_P)
	await _frames(2)
	_check(demo.playing and demo.banner.visible, "P starts the demo, and the banner says so")

	var seen := {}
	var born_at := -1.0
	var was_wary := false
	var frights := 0
	for frame in range(int(LIMIT * 60)):
		await physics_frame
		if sow.courtship_step > 0:
			seen[sow.courtship_step] = true
		var wary := sow.state == WaryAnimal.State.WARY
		if wary and not was_wary:
			frights += 1
		was_wary = wary
		if sow.family_stage == Sow.Family.FAMILY:
			born_at = frame / 60.0
			break
	var found: int = world.places_found
	_check(born_at >= 0.0, "the piglets are born within %.0f s (%s)" % [LIMIT, "at %.0f s" % born_at if born_at >= 0.0 else "not: step %d, stage %d, boar at %s, sow at %s" % [sow.courtship_step, sow.family_stage, boar.global_position, sow.global_position]])
	_check(seen.size() == 4, "the courtship goes through its four steps (%s)" % [seen.keys()])
	_check(found == 5, "the five places are found (%d)" % found)
	_check(frights == 0, "the sow is never frightened (%d times)" % frights)

	# It starts over by itself, still playing.
	var old := world
	for frame in range(int((Autoplay.FAMILY_TIME + 10.0) * 60)):
		await physics_frame
		if not is_instance_valid(old):
			break
	_check(not is_instance_valid(old), "after the family's walk the game starts over")
	await _frames(10)
	_find(current_scene)
	_check(demo.playing and world.places_found == 0, "and the demo plays on")

	_key(KEY_W)
	await _frames(2)
	_check_given_back("another key")
	_key(KEY_P)
	await _frames(2)
	_stick(0.2)
	await _frames(2)
	_check(demo.playing, "a stick drifting a little leaves the demo playing")
	_stick(0.9)
	await _frames(2)
	_check_given_back("a stick pushed")
	_stick(0.0)

	if failures == 0:
		print("test_demo: PASS")
	quit(1 if failures > 0 else 0)


func _check_given_back(by: String) -> void:
	_check(not demo.playing and not demo.banner.visible and boar.auto_direction == Vector3.ZERO
			and not boar.auto_run and not boar.auto_rest
			and world.orbit_pitch == demo.own_pitch and world.camera_distance == demo.own_distance,
		"%s gives the boar and the view back" % by)


func _stick(value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = JOY_AXIS_LEFT_X
	event.axis_value = value
	Input.parse_input_event(event)


func _load() -> void:
	change_scene_to_file("res://scenes/main.tscn")


func _find(scene: Node) -> void:
	world = scene as Node3D
	boar = world.get_node("Boar")
	sow = world.get_node("Sow")
	demo = world.get_node("Autoplay")


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame
		if current_scene != null:
			_find(current_scene)


func _key(keycode: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = keycode
		event.keycode = keycode
		event.pressed = pressed
		Input.parse_input_event(event)


func _check(condition: bool, message: String) -> void:
	if condition:
		print("  ok — ", message)
	else:
		failures += 1
		push_error("test_demo: FAIL — " + message)
