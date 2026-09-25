extends SceneTree
## Checks the fox in the wood: where it starts, what it does while calm, where
## its calm walks lead, that places never see it, that it keeps its distance
## when the boar walks and runs straight at it, that it settles again, and that
## it never reaches the bank.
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
## The fox may react or bolt this much off its settings: the boar
## closes up to 0.07 m a frame.
const REACTION_SLACK := 0.5
## Where the scattered trees stop; the bank's inner foot is at about 50.4 m.
## Steering away from the bank, the fox gets no farther than about 45.5 m.
const BANK_CLEAR := WOOD_RADIUS
## Calm walks picked from beside each place and from near the bank.
const WALK_SAMPLES := 40
## A calm walk ends at least 2 m inside where the trees stop.
const CALM_REACH := WOOD_RADIUS - 2.0
## As far out as the fox gets, moving off from the boar towards the bank.
const FOX_REACH := 45.5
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
## The boar's distance when the fox first moved off and first galloped; -1 if
## it never did, which fails the checks.
var wary_at := -1.0
var galloped_at := -1.0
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
	# The sow too: unseeded, she wandered near a running chase in some runs and
	# her scare switched the boar's run mode off, so the fox saw a walking boar
	# (review 011, finding 1).
	world.get_node("Sow").rng_seed = SEED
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
	await _calm_walks(places)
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


## Stands the fox beside each place, in its middle, just inside its clear
## ground on the inward side and on the bank side (where the wood leaves room),
## and near the bank on four sides, and has it choose calm walks there. Every
## spot must give it somewhere to walk; no walk may end in or cross a place, or
## lead towards the bank, and from inside a place it walks out.
func _calm_walks(places: Array[Node]) -> void:
	var starts: Array[Vector3] = []
	for place: Place in places:
		var inward := -_flat(place.global_position).normalized()
		for offset in [place.clear_radius + 1.0, 0.0, place.clear_radius - 1.5]:
			starts.append(place.global_position + inward * offset)
		# The bank side: the Fern Bank's middle is 8 m from the bank, so there
		# a fox in the place has nowhere to go that leads away from the middle.
		for offset in [2.0, place.clear_radius - 0.2]:
			var spot: Vector3 = place.global_position - inward * offset
			if _flat(spot).length() <= FOX_REACH:
				starts.append(spot)
	for index in range(4):
		var bearing := TAU * float(index) / 4.0 + 0.3
		starts.append(Vector3(cos(bearing), 0.0, sin(bearing)) * 42.0)
	var walks := 0
	var stuck: Array[String] = []
	var strays: Array[String] = []
	for start in starts:
		_teleport_fox(start)
		await _physics_frames(2)
		var from := fox.global_position
		var from_here := 0
		for sample in range(WALK_SAMPLES):
			if not fox._start_walk():
				continue
			from_here += 1
			var stray := _stray_walk(from, fox.target, places)
			if stray != "" and strays.size() < 3:
				strays.append(stray)
		walks += from_here
		if from_here < WALK_SAMPLES / 4:
			stuck.append("%d walks from (%.1f, %.1f)" % [from_here, from.x, from.z])
	fox._start_stationary(&"Idle")
	_check(stuck.is_empty() and strays.is_empty(),
		"the calm fox finds walks everywhere, out of the places and off the bank (%d walks from %d spots%s)"
			% [walks, starts.size(), "; " + "; ".join(stuck + strays) if not (stuck + strays).is_empty() else ""])


## Why a walk strays, or "" if it does not. A walk that starts inside a place
## must end outside it.
func _stray_walk(from: Vector3, to: Vector3, places: Array[Node]) -> String:
	if _flat(to).length() > CALM_REACH:
		return "(%.1f, %.1f) is %.1f m from the centre" % [to.x, to.z, _flat(to).length()]
	for place: Place in places:
		var area_radius: float = place.get_node("CollisionShape3D").shape.radius
		var centre := _flat(place.global_position)
		var closest := Geometry3D.get_closest_point_to_segment(centre, _flat(from), _flat(to))
		if _flat(from).distance_to(centre) < area_radius:
			closest = _flat(to)
		if closest.distance_to(centre) < area_radius:
			return "(%.1f, %.1f) to (%.1f, %.1f) goes through %s" % [from.x, from.z, to.x, to.z, place.place_name]
	return ""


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
	wary_at = -1.0
	galloped_at = -1.0
	chasing = true
	Input.action_press("move_forward")
	for frame in range(CHASE_FRAMES):
		await physics_frame
		if frame == 90 and running and label.ends_with("(42, 6)"):
			await _shot("fox_bolting")
	Input.action_release("move_forward")
	chasing = false
	boar._set_locomotion(&"Idle")
	_check(absf(wary_at - fox.comfort_distance) <= REACTION_SLACK,
		"%s, the fox moves off when the boar comes within its comfort distance of %.1f m (%s)"
			% [label, fox.comfort_distance, _at(wary_at)])
	_check(min_distance >= DISTANCE_FLOOR, "%s, the boar never gets within %.1f m of the fox (closest %.1f m)" % [label, DISTANCE_FLOOR, min_distance])
	# A running boar is quick, so the fox bolts as soon as it moves off; a
	# walking boar gains on the walking fox until it is within bolt distance.
	var bolt_at: float = fox.comfort_distance if running else fox.bolt_distance
	_check(absf(galloped_at - bolt_at) <= REACTION_SLACK,
		"%s, the fox gallops away when the boar comes within %.1f m (%s)" % [label, bolt_at, _at(galloped_at)])

	# The boar coasts a few frames after the key is let go, and may still come
	# within the fox's comfort distance; settling is timed from when it stops.
	for frame in range(30):
		if _flat(boar.velocity).length() < 0.05:
			break
		await physics_frame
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
	var distance := _flat(fox.global_position - boar.global_position).length()
	if fox.galloping and not galloped:
		galloped_at = distance
	if fox.state == Fox.State.WARY and not turned_wary:
		wary_at = distance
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


func _at(distance: float) -> String:
	return "at %.1f m" % distance if distance >= 0.0 else "never"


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


## The fox held still in front of the boar in the clearing, both side-on to the
## camera and at the same depth, so their lengths compare truly.
func _shot_beside_boar() -> void:
	if not _taking_shots():
		return
	fox.set_physics_process(false)
	boar.global_position = Vector3(0.0, 0.03, 2.0)
	boar.rotation.y = PI * 0.5
	await _physics_frames(10)
	fox.global_position = Vector3(-2.2, 0.0, 2.0)
	fox.rotation.y = PI * 0.5
	fox.animation_player.speed_scale = 1.0
	fox.animation_player.play(&"Idle")
	world.orbit_pitch = 0.12
	world.camera_distance = 5.5
	for frame in range(45):
		_aim_camera(Vector3(0.0, 0.0, -1.0))
		await process_frame
	await _shot("fox_beside_boar")
	fox.set_physics_process(true)


func _shot(shot_name: String) -> void:
	if not _taking_shots():
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots_dir.path_join(shot_name + ".png"))
