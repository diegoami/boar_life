extends SceneTree
## Checks the fox in the wood: where it starts, what it does while calm, that
## places never see it, that it keeps its distance when the boar walks and runs
## straight at it, that it settles again, and that it never reaches the bank.
##
##   godot --headless --path . --fixed-fps 60 --script res://tools/test_fox.gd
##
## Without --headless, `-- --shots=<dir>` saves the fox beside the boar, calm,
## bolting and settled.

const MAIN_SCENE := "res://scenes/main.tscn"
const SEED := 2409
## Centre to centre; the boar's nose is about 0.9 m from its centre, the fox's
## about 0.5 m, so 3 m leaves more than a boar's length between them.
const DISTANCE_FLOOR := 3.0
const WOOD_RADIUS := 47.0
## The bank's inner foot is at about 50.4 m; a fox that stays inside this never
## touches it.
const BANK_CLEAR := 50.0
## The ground is flat at 0 inside the wood; only the bank rises.
const GROUND_HIGH := 0.5
const GROUND_LOW := -0.2
const CALM_FRAMES := 1800
const CHASE_FRAMES := 900
const SETTLE_FRAMES := 900
## Each chase after the first: where the fox starts, and whether the boar runs.
## The boar starts 10 m nearer the centre, so it drives the fox towards the bank.
const CHASES := [
	[Vector3(-38.0, 0.0, -18.0), false],
	[Vector3(42.0, 0.0, 6.0), true],
	[Vector3(-8.0, 0.0, -40.0), true],
	[Vector3(-30.0, 0.0, 30.0), true],
]

var world: Node3D
var boar: CharacterBody3D
var fox: Fox
var counter: Label
var card: Label
var failures := 0
var shots_dir := ""

var chasing := false
var chase_speed := 0.0
var chase_frame := 0
var check_position := Vector3.ZERO
var sidestep_frames := 0
var sidestep_sign := 1.0
var min_distance := INF
var galloped := false
var turned_wary := false
var max_radius := 0.0
var max_height := -INF
var min_height := INF


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots_dir = arg.trim_prefix("--shots=")
	world = load(MAIN_SCENE).instantiate()
	fox = world.get_node("Fox")
	fox.rng_seed = SEED
	root.add_child(world)
	boar = world.get_node("Boar")
	counter = world.get_node("Interface/PlaceCounter")
	card = world.get_node("Interface/PlaceCard")
	physics_frame.connect(_watch)
	_run.call_deferred()


func _run() -> void:
	await _physics_frames(30)
	var places: Array[Node] = world.get_node("Places").get_children()
	_check_spawn(places)
	await _calm()
	await _places_never_see_it(places)
	await _chase(fox.global_position, false, "walking from where it grazed")
	for chase in CHASES:
		var start: Vector3 = chase[0]
		await _chase(start, chase[1], "%s from (%d, %d)" % ["running" if chase[1] else "walking", start.x, start.z])
	_check(max_radius < BANK_CLEAR and max_height < GROUND_HIGH and min_height > GROUND_LOW,
		"the fox stays on the wood's floor and never reaches the bank (farthest %.1f m from the centre, heights %.2f to %.2f m)"
			% [max_radius, min_height, max_height])
	await _shot_beside_boar()

	if failures == 0:
		print("test_fox: PASS")
		quit(0)
	else:
		print("test_fox: %d failure(s)" % failures)
		quit(1)


func _check_spawn(places: Array[Node]) -> void:
	var spot := fox.global_position
	var radius := _flat(spot).length()
	_check(radius < WOOD_RADIUS, "the fox starts inside the wood (%.1f m from the centre)" % radius)
	for place: Place in places:
		var area_radius: float = place.get_node("CollisionShape3D").shape.radius
		var from_place := _flat(spot - place.global_position).length()
		_check(from_place > area_radius, "the fox starts outside %s (%.1f m from its centre)" % [place.place_name, from_place])


## The boar stands still in the clearing; the fox goes about its business.
func _calm() -> void:
	var start := fox.global_position
	var farthest := 0.0
	var seen: Array[StringName] = []
	var stray := ""
	for frame in range(CALM_FRAMES):
		await physics_frame
		var playing := StringName(fox.animation_player.current_animation)
		if not seen.has(playing):
			seen.append(playing)
		if stray == "" and (fox.state != Fox.State.CALM or not Fox.CALM_ANIMATIONS.has(playing)):
			stray = "at frame %d it is %s playing '%s'" % [frame, Fox.State.keys()[fox.state], playing]
		farthest = maxf(farthest, _flat(fox.global_position - start).length())
	_check(stray == "", "with the boar still, the fox stays calm and plays only Idle, Idle_2_HeadLow, Eating or Walk (saw %s%s)"
		% [seen, "; " + stray if stray != "" else ""])
	_check(farthest > 2.0, "the calm fox moves about (farthest %.1f m from where it started in %d s)" % [farthest, CALM_FRAMES / 60])
	await _shot_towards_fox("fox_calm")


## The places see only the boar's layer: the fox standing in each counts nothing.
func _places_never_see_it(places: Array[Node]) -> void:
	for place: Place in places:
		_teleport_fox(place.global_position)
		await _physics_frames(10)
	var found := places.filter(func(place: Place) -> bool: return place.found)
	_check(counter.text == "Places found 0 / 5" and found.is_empty() and card.modulate.a == 0.0,
		"the fox in every place finds none (counter '%s', %d found)" % [counter.text, found.size()])


## The boar goes straight at the fox, re-aimed every physics frame, then stops.
func _chase(fox_start: Vector3, running: bool, label: String) -> void:
	_teleport_fox(fox_start)
	var inward := -_flat(fox_start).normalized()
	boar.global_position = fox_start + inward * 10.0 + Vector3.UP * 0.05
	boar.velocity = Vector3.ZERO
	await _physics_frames(4)
	boar._set_locomotion(&"Run" if running else &"Idle")
	chase_speed = boar.run_speed if running else boar.walk_speed
	chase_frame = 0
	check_position = boar.global_position
	sidestep_frames = 0
	min_distance = INF
	galloped = false
	turned_wary = false
	chasing = true
	Input.action_press("move_forward")
	for frame in range(CHASE_FRAMES):
		await physics_frame
		if frame == 90 and running and label.ends_with("(42, 6)"):
			await _shot("fox_bolting")
	Input.action_release("move_forward")
	chasing = false
	boar._set_locomotion(&"Idle")
	_check(turned_wary, "%s, the fox moves off from the boar" % label)
	_check(min_distance >= DISTANCE_FLOOR, "%s, the boar never gets within %.1f m of the fox (closest %.1f m)" % [label, DISTANCE_FLOOR, min_distance])
	if running:
		_check(galloped, "%s, the fox gallops away" % label)

	var settled_at := -1
	for frame in range(SETTLE_FRAMES):
		await physics_frame
		if fox.state == Fox.State.CALM:
			settled_at = frame
			break
	var steady := settled_at >= 0
	for frame in range(180):
		await physics_frame
		if fox.state != Fox.State.CALM or not Fox.CALM_ANIMATIONS.has(StringName(fox.animation_player.current_animation)):
			steady = false
	var settled := "calm after %.1f s" % (settled_at / 60.0) if settled_at >= 0 else "not calm after %d s" % (SETTLE_FRAMES / 60)
	_check(steady, "%s, once the boar stops the fox goes back to its business (%s, playing '%s')"
		% [label, settled, fox.animation_player.current_animation])
	if running and label.ends_with("(42, 6)"):
		await _shot_of_fox("fox_settled")


## Runs before every physics frame: steers the chasing boar and keeps the
## tallies. Like a player, the boar sidesteps for half a second when a tree
## holds it up, the other way each time.
func _watch() -> void:
	if fox == null or not fox.is_inside_tree():
		return
	max_radius = maxf(max_radius, _flat(fox.global_position).length())
	max_height = maxf(max_height, fox.global_position.y)
	min_height = minf(min_height, fox.global_position.y)
	if not chasing:
		return
	min_distance = minf(min_distance, _flat(fox.global_position - boar.global_position).length())
	galloped = galloped or fox.galloping
	turned_wary = turned_wary or fox.state == Fox.State.WARY
	var way := fox.global_position - boar.global_position
	chase_frame += 1
	if sidestep_frames > 0:
		sidestep_frames -= 1
		way = _flat(way).rotated(Vector3.UP, sidestep_sign * PI * 0.5)
	elif chase_frame % 20 == 0:
		if _flat(boar.global_position - check_position).length() < chase_speed * 20.0 / 60.0 * 0.3:
			sidestep_frames = 30
			sidestep_sign = -sidestep_sign
		check_position = boar.global_position
	_aim_camera(way)


## Puts the camera straight behind the boar, facing `way`; the boar walks
## relative to the camera, so forward is then `way`.
func _aim_camera(way: Vector3) -> void:
	way = _flat(way)
	if way.length_squared() < 0.0001:
		return
	way = way.normalized()
	world.orbit_yaw = atan2(-way.x, -way.z)
	var look := boar.global_position + Vector3.UP * 0.62
	var across: float = cos(world.orbit_pitch) * world.camera_distance
	world.camera.global_position = look + Vector3(sin(world.orbit_yaw) * across,
		sin(world.orbit_pitch) * world.camera_distance, cos(world.orbit_yaw) * across)
	world.camera.look_at(look, Vector3.UP)


func _teleport_fox(spot: Vector3) -> void:
	fox.global_position = spot + Vector3.UP * 0.05
	fox.velocity = Vector3.ZERO
	fox.state = Fox.State.CALM
	fox.galloping = false
	fox.steer = Vector3.ZERO


func _physics_frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _flat(vector: Vector3) -> Vector3:
	return Vector3(vector.x, 0.0, vector.z)


func _check(condition: bool, message: String) -> void:
	if condition:
		print("  ok — ", message)
	else:
		failures += 1
		push_error("test_fox: FAIL — " + message)


# --- Frames --------------------------------------------------------------------

func _taking_shots() -> bool:
	return shots_dir != "" and DisplayServer.get_name() != "headless"


func _shot_towards_fox(shot_name: String) -> void:
	if not _taking_shots():
		return
	world.orbit_pitch = 0.3
	for frame in range(45):
		# A little off the line between them, so the boar does not hide the fox.
		_aim_camera(_flat(fox.global_position - boar.global_position).rotated(Vector3.UP, 0.3))
		await process_frame
	await _shot(shot_name)
	world.orbit_pitch = 0.46


## A close look at the fox from the boar's side, with the orbit camera paused.
func _shot_of_fox(shot_name: String) -> void:
	if not _taking_shots():
		return
	world.set_process(false)
	var towards_boar := _flat(boar.global_position - fox.global_position).normalized()
	world.camera.global_position = fox.global_position + towards_boar * 4.0 + Vector3.UP * 1.4
	world.camera.look_at(fox.global_position + Vector3.UP * 0.3, Vector3.UP)
	await _physics_frames(3)
	await _shot(shot_name)
	world.set_process(true)


## The fox held still beside the boar in the clearing, both facing the camera.
func _shot_beside_boar() -> void:
	if not _taking_shots():
		return
	fox.set_physics_process(false)
	boar.global_position = Vector3(0.0, 0.03, 2.0)
	boar.rotation.y = 0.0
	await _physics_frames(10)
	fox.global_position = Vector3(1.8, 0.0, 1.6)
	fox.rotation.y = 0.0
	fox.animation_player.speed_scale = 1.0
	fox.animation_player.play(&"Idle")
	world.orbit_pitch = 0.22
	world.camera_distance = 5.0
	for frame in range(45):
		_aim_camera(Vector3(-0.5, 0.0, 1.0))
		await process_frame
	await _shot("fox_beside_boar")
	fox.set_physics_process(true)


func _shot(shot_name: String) -> void:
	if not _taking_shots():
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots_dir.path_join(shot_name + ".png"))
