extends SceneTree
## Walks the boar through every place in the wood and checks what a player sees:
## the title card, the counter, the closing card, and the wood's edge.
##
##   godot --headless --path . --fixed-fps 60 --script res://tools/test_discovery.gd
##
## Without --headless, `-- --shots=<dir>` saves a screenshot at each step.

const MAIN_SCENE := "res://scenes/main.tscn"
## The fox and the sow wander by their own draws: seeded, so every run is the
## same (review 011, finding 1).
const SEED := 1901
const CLOSING_CARD := "The wood knows you now."
const PLACE_COUNT := 5
## The bank's inner foot is at about 50.4 m; the boar's capsule stops short of it.
const EDGE_REACHED := 48.5
const EDGE_HELD := 51.0

var world: Node3D
var boar: CharacterBody3D
var card: Label
var counter: Label
var failures := 0
var shots_dir := ""


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots_dir = arg.trim_prefix("--shots=")
	world = load(MAIN_SCENE).instantiate()
	world.get_node("Fox").rng_seed = SEED
	world.get_node("Sow").rng_seed = SEED
	root.add_child(world)
	boar = world.get_node("Boar")
	card = world.get_node("Interface/PlaceCard")
	counter = world.get_node("Interface/PlaceCounter")
	_run.call_deferred()


func _run() -> void:
	await _frames(30)
	var places: Array[Node] = world.get_node("Places").get_children()
	_check(places.size() == PLACE_COUNT, "%d places in the wood, found %d" % [PLACE_COUNT, places.size()])
	_check(counter.text == "Places found 0 / 5", "the counter starts at zero (reads '%s')" % counter.text)
	_check(card.modulate.a == 0.0, "no card shows at the start")
	await _shots_from_clearing(places)

	for index in places.size():
		var place: Place = places[index]
		await _teleport(place.global_position)
		_check(await _wait_for_card(place.place_name), "the card shows '%s'" % place.place_name)
		var expected := "Places found %d / 5" % (index + 1)
		_check(counter.text == expected, "after %s the counter reads '%s' (reads '%s')" % [place.place_name, expected, counter.text])
		await _shot_card("place_%d_%s" % [index + 1, place.landmark])

	_check(await _wait_for_card(CLOSING_CARD), "the closing card shows after the fifth place")
	await _shot_card("closing_card")
	await _revisit(places)
	await _walk_into_edge(places)
	await _walk_out_at_bearings()

	if failures == 0:
		print("test_discovery: PASS")
		quit(0)
	else:
		print("test_discovery: %d failure(s)" % failures)
		quit(1)


func _walk_into_edge(places: Array[Node]) -> void:
	var start := Vector3(0.0, 0.0, -42.0)
	for place: Place in places:
		if place.landmark == "ferns":
			start = place.global_position
	await _teleport(start)
	world.orbit_yaw = 0.0
	await _frames(120)
	# The camera sits behind the boar at yaw 0, so forward is -z: straight at the bank.
	Input.action_press("move_forward")
	await _physics_frames(600)
	Input.action_release("move_forward")
	await _shot("edge")
	var radius := Vector2(boar.global_position.x, boar.global_position.z).length()
	_check(radius > EDGE_REACHED, "walking north from the Fern Bank reaches the edge (radius %.1f m)" % radius)
	_check(radius < EDGE_HELD and boar.global_position.y < 1.0,
		"the bank stops the boar (radius %.1f m, height %.2f m)" % [radius, boar.global_position.y])


## Walks back into every place once all are found: no count, no card.
func _revisit(places: Array[Node]) -> void:
	for frame in range(600):
		if card.modulate.a == 0.0:
			break
		await process_frame
	for place: Place in places:
		await _teleport(Vector3(0.0, 0.0, 2.0))
		await _teleport(place.global_position)
	await _frames(60)
	_check(counter.text == "Places found 5 / 5", "walking into every place again does not count (reads '%s')" % counter.text)
	_check(card.modulate.a == 0.0, "walking into every place again shows no card (shows '%s')" % card.text)


## Walks straight out from just inside the wood on eight bearings, none of them
## the trail's: the bank must stop the boar on every side, not only the north.
func _walk_out_at_bearings() -> void:
	for index in range(8):
		var bearing := TAU * float(index) / 8.0 + 0.3
		var outward := Vector3(cos(bearing), 0.0, sin(bearing))
		await _teleport(outward * 48.2)
		# The camera sits opposite the way the boar should walk.
		world.orbit_yaw = atan2(-outward.x, -outward.z)
		await _frames(90)
		Input.action_press("move_forward")
		await _physics_frames(180)
		Input.action_release("move_forward")
		var radius := Vector2(boar.global_position.x, boar.global_position.z).length()
		_check(radius > EDGE_REACHED and radius < EDGE_HELD and boar.global_position.y < 1.0,
			"the bank stops the boar at bearing %d° (radius %.1f m, height %.2f m)"
				% [roundi(rad_to_deg(bearing)), radius, boar.global_position.y])


func _shots_from_clearing(places: Array[Node]) -> void:
	if not _taking_shots():
		return
	world.orbit_pitch = 0.18
	for place: Place in places:
		var away := boar.global_position - place.global_position
		world.orbit_yaw = atan2(away.x, away.z)
		await _frames(90)
		await _shot("from_clearing_%s" % place.landmark)
	world.orbit_pitch = 0.46


func _teleport(spot: Vector3) -> void:
	boar.global_position = spot + Vector3.UP * 0.05
	boar.velocity = Vector3.ZERO
	await _physics_frames(4)


func _wait_for_card(text: String) -> bool:
	for frame in range(600):
		if card.text == text and card.modulate.a > 0.5:
			return true
		await process_frame
	return false


func _frames(count: int) -> void:
	for frame in range(count):
		await process_frame


func _physics_frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _check(condition: bool, message: String) -> void:
	if condition:
		print("  ok — ", message)
	else:
		failures += 1
		push_error("test_discovery: FAIL — " + message)


func _taking_shots() -> bool:
	return shots_dir != "" and DisplayServer.get_name() != "headless"


## Waits for the card to finish fading in, so the shot shows what a player reads.
func _shot_card(shot_name: String) -> void:
	if not _taking_shots():
		return
	for frame in range(60):
		if card.modulate.a >= 0.99:
			break
		await process_frame
	await _shot(shot_name)


func _shot(shot_name: String) -> void:
	if not _taking_shots():
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots_dir.path_join(shot_name + ".png"))
