class_name Autoplay
extends Node
## The game playing itself: the boar tours the five places, courts the sow,
## takes her home, waits for the piglets, walks the wood with them, and starts
## over. It steers the boar and presses its keys under the same rules as a
## player. P or pad Start starts and stops it; while it runs, any other key, pad
## button, stick or trigger gives the boar back. It starts by itself with `-- --demo` on the
## command line, or with `?demo` in the web page's address.

const START_KEY := KEY_P
const PUSHED := 0.5
## How long the family walks the wood before the demo starts over.
const FAMILY_TIME := 60.0
## Within this of the sow the boar only walks, so as not to frighten her.
const WALK_NEAR_SOW := 25.0
const ARRIVED := 2.0
## The demo's view: from higher up and farther off than play's, to look over
## the canopies that would hide the boar.
const VIEW_PITCH := 0.85
const VIEW_DISTANCE := 8.5
## Kept clear ahead of the boar, and how far ahead.
const PROBE_RADIUS := 0.55
const PROBE_AHEAD := 2.2
const TURNS: Array[float] = [0.0, 25.0, -25.0, 50.0, -50.0, 80.0, -80.0, 115.0, -115.0, 150.0, -150.0]
const TOUR: Array[String] = ["StoneCircle", "OldOak", "FernBank", "BeechHollow"]

## Kept over the scene's reload, so the demo goes on when it starts over.
static var restarting := false

@export var world: Node3D
@export var boar: CharacterBody3D
@export var sow: Sow
@export var banner: Label

var playing := false
var family_time := 0.0
var last_beat := 0
var stuck_time := 0.0
var sidestep_time := 0.0
var sidestep_side := 1.0
var progress_from := Vector3.ZERO
## The view to give back when the demo stops.
var own_pitch := 0.0
var own_distance := 0.0


func _ready() -> void:
	# Before the boar's physics step, so it moves by this frame's choice.
	process_physics_priority = -1
	banner.visible = false
	if restarting or _asked_for():
		restarting = false
		start.call_deferred()


func _asked_for() -> bool:
	if "--demo" in OS.get_cmdline_user_args():
		return true
	if OS.has_feature("web"):
		var query := str(JavaScriptBridge.eval("window.location.search", true))
		return query.trim_prefix("?").split("&").has("demo")
	return false


func start() -> void:
	playing = true
	family_time = 0.0
	banner.visible = true
	boar.stop_running()
	progress_from = boar.global_position
	own_pitch = world.orbit_pitch
	own_distance = world.camera_distance


func stop() -> void:
	playing = false
	banner.visible = false
	boar.auto_direction = Vector3.ZERO
	boar.auto_run = false
	boar.auto_rest = false
	world.orbit_pitch = own_pitch
	world.camera_distance = own_distance


func _input(event: InputEvent) -> void:
	var key := event as InputEventKey
	var button := event as InputEventJoypadButton
	var motion := event as InputEventJoypadMotion
	# A stick or trigger pushed well over takes the boar back too; a stick
	# that drifts a little does not.
	var pushed := motion != null and absf(motion.axis_value) > PUSHED
	if not pushed and not (key != null and key.pressed and not key.echo) and not (button != null and button.pressed):
		return
	var toggle := (key != null and key.physical_keycode == START_KEY) \
		or (button != null and button.button_index == JOY_BUTTON_START)
	if playing:
		# The press still does what it does in play.
		stop()
	elif toggle:
		start()


func _physics_process(delta: float) -> void:
	if not playing:
		return
	boar.auto_run = false
	boar.auto_rest = false
	var goal := Vector3.ZERO
	if sow.bonded:
		goal = _live_as_a_family(delta)
	elif sow.courtship_step > 0:
		goal = _court()
	else:
		goal = _tour_or_approach()
	boar.auto_direction = _steer(goal, delta)
	_film(delta)


## Before the courtship: the places not yet found, then up to the sow; away
## from her while she is wary.
func _tour_or_approach() -> Vector3:
	var to_sow := _flat(sow.global_position - boar.global_position)
	if sow.state == WaryAnimal.State.WARY:
		return -to_sow if to_sow.length() < sow.settle_distance + 2.0 else Vector3.ZERO
	for place_name in TOUR:
		var place: Place = world.get_node("Places/" + place_name)
		if not place.found:
			boar.auto_run = to_sow.length() > WALK_NEAR_SOW
			return _towards(place.global_position)
	boar.auto_run = to_sow.length() > WALK_NEAR_SOW
	return to_sow


## The courtship's four steps. Returns the way to walk, or zero to stand.
func _court() -> Vector3:
	var to_sow := _flat(sow.global_position - boar.global_position)
	var distance := to_sow.length()
	match sow.courtship_step:
		1:
			last_beat = 0
			return to_sow
		2:
			# One grunt a beat, on the beat.
			var offset := sow.beat_offset()
			if offset != INF and offset >= 0.0 and offset < 0.1 and sow.beats != last_beat:
				last_beat = sow.beats
				boar.grunt()
			if distance > sow.follow_far_distance - 3.0:
				return to_sow
			return -to_sow if distance < sow.step_ahead_distance + 1.0 else Vector3.ZERO
		3:
			if sow.nudge_fault() == &"":
				if _flat(boar.velocity).length() < 0.1:
					boar.nudge()
				return Vector3.ZERO
			return _to_flank()
		_:
			if sow.nudge_fault() == &"":
				boar.auto_rest = true
				return Vector3.ZERO
			return _to_flank()


## The way onto the ring beside her, from straight out, and on it, at her.
func _to_flank() -> Vector3:
	var ring: Node3D = sow.get_node("NudgeRing")
	var at := _flat(ring.global_position)
	var here := _flat(boar.global_position)
	if not ring.visible or here.distance_to(at) < 0.25:
		return _flat(sow.global_position) - here
	var out := (at - _flat(sow.global_position)).normalized()
	var approach := at + out * 1.5
	if (here - at).dot(out) < 0.5 and here.distance_to(approach) > 0.4:
		return approach - here
	return at - here


## Home to the Wallow with her, still there while she builds, near while she
## rests, and then a walk round the wood with the piglets before starting over.
func _live_as_a_family(delta: float) -> Vector3:
	var home := _flat(sow.home.global_position)
	match sow.family_stage:
		Sow.Family.COUPLE:
			return _towards(home) if _flat(boar.global_position).distance_to(home) > 5.0 else Vector3.ZERO
		Sow.Family.NESTING, Sow.Family.WAITING:
			var near := sow.wait_near - 6.0
			return _towards(home) if _flat(boar.global_position).distance_to(home) > near else Vector3.ZERO
	family_time += delta
	if family_time >= FAMILY_TIME:
		stop()
		restarting = true
		get_tree().reload_current_scene.call_deferred()
		return Vector3.ZERO
	# A loop between the clearing and the trail, at a walk.
	var spots: Array[Vector3] = [Vector3(-12, 0, 6), Vector3(0, 0, -6), Vector3(4, 0, 14), Vector3(-14, 0, 18)]
	return _towards(spots[int(family_time / 15.0) % spots.size()])


func _towards(spot: Vector3) -> Vector3:
	var way := _flat(spot - boar.global_position)
	return way if way.length() > ARRIVED else Vector3.ZERO


## Turns the way the boar wants to go round trunks and stones, and sidesteps
## when it is held up all the same.
func _steer(goal: Vector3, delta: float) -> Vector3:
	if goal.length() < 0.05:
		stuck_time = 0.0
		progress_from = boar.global_position
		return Vector3.ZERO
	var way := goal.normalized()
	stuck_time += delta
	if stuck_time >= 1.0:
		if _flat(boar.global_position - progress_from).length() < 0.6:
			sidestep_time = 0.8
			sidestep_side = -sidestep_side
		stuck_time = 0.0
		progress_from = boar.global_position
	if sidestep_time > 0.0:
		sidestep_time -= delta
		return way.rotated(Vector3.UP, sidestep_side * PI * 0.6)
	var ahead := minf(PROBE_AHEAD, goal.length())
	for turn in TURNS:
		var tried := way.rotated(Vector3.UP, deg_to_rad(turn))
		if _clear(tried * ahead):
			return tried
	return way


## True if nothing of the world stands on the boar's way along `motion`.
func _clear(motion: Vector3) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	var probe := SphereShape3D.new()
	probe.radius = PROBE_RADIUS
	query.shape = probe
	query.collision_mask = 1
	query.transform = Transform3D(Basis(), boar.global_position + Vector3.UP * 0.8)
	query.motion = motion
	return boar.get_world_3d().direct_space_state.cast_motion(query)[0] >= 1.0


## Swings the camera gently behind the boar, or to the side of the pair while
## they are close in the courtship.
func _film(delta: float) -> void:
	var yaw: float = boar.rotation.y
	if sow.courtship_step >= 2:
		var line := _flat(sow.global_position - boar.global_position)
		var side := atan2(line.z, -line.x)
		if absf(angle_difference(world.orbit_yaw, side)) > PI * 0.5:
			side += PI
		yaw = side
	var ease := 1.0 - exp(-1.2 * delta)
	world.orbit_yaw = lerp_angle(world.orbit_yaw, yaw, ease)
	world.orbit_pitch = lerpf(world.orbit_pitch, VIEW_PITCH, ease)
	world.camera_distance = lerpf(world.camera_distance, VIEW_DISTANCE, ease)


func _flat(vector: Vector3) -> Vector3:
	return Vector3(vector.x, 0.0, vector.z)
