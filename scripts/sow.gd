class_name Sow
extends WaryAnimal
## The sow at the Wallow: the boar's model, smaller and a little narrower, with
## a lighter, greyer coat. She idles and walks about her home, the Wallow, and
## is gently wary: a walking boar may come closer to her than to the fox before
## she walks off, and she runs from a boar that runs at her or attacks near
## her. She is on her own physics layer (4) and collides only with layer 1;
## the places see only layer 2, the boar's, and the fox and she ignore each
## other.

## She walks off when the boar comes this close; the fox moves off at 8 m.
@export var comfort_distance := 5.0
## A boar that comes this close anyway, as when she is cornered, makes her run.
@export var run_distance := 3.2
## A boar running at her, or attacking, this close makes her run.
@export var alarm_distance := 9.0
## She settles once the boar is this far away and no longer coming towards her…
@export var settle_distance := 8.0
## …or once it is this far away, even if it still comes on.
@export var far_distance := 16.0
## Either must hold this long: a boar that pauses to go round a tree has not
## given up.
@export var settle_time := 1.0
## Her pace about the Wallow.
@export var calm_walk_speed := 1.2
## Her pace walking off: a little faster than the boar's walk (2.2 m/s), so a
## walking boar only makes her run when it corners her.
@export var walk_speed := 2.4
## Faster than the boar's run (4.4 m/s), so she keeps her distance.
@export var run_speed := 5.2
## A boar coming towards her faster than this is running at her: faster than
## its walk (2.2 m/s), slower than its run (4.4 m/s).
@export var quick_boar_speed := 3.0
## A boar coming towards her slower than this has stopped following her.
@export var following_speed := 0.5
## Her calm walks stay this near her home's middle; away from it, as after
## running from the boar, they lead her back.
@export var home_range := 15.0
@export var home: Place
## Her coat, laid over the boar's material on the model's one surface.
@export var coat: Material

## The boar moves at 2.2 m/s playing `Walk` and 4.4 m/s playing `Run`, both at
## a playback speed of 1. At her size her clips play faster in proportion to
## her speed, up to MAX_PLAYBACK, so her steps look like his.
const WALK_CLIP_SPEED := 2.2
const RUN_CLIP_SPEED := 4.4
const MAX_PLAYBACK := 1.6
const CALM_ANIMATIONS: Array[StringName] = [&"Idle", &"Walk"]
## The clips are the boar's, shared with his model; he sets these to loop and
## the rest not to, and she sets the same, so neither changes the other.
const LOOPING_ANIMATIONS: Array[StringName] = [&"Idle", &"Walk", &"Run"]
## The sphere swept ahead to see whether her body fits through a gap: wider
## than her capsule (0.425 m), and held a little above the capsule's middle
## (0.58 m) so that it clears the ground.
const BODY_RADIUS := 0.45
const PROBE_HEIGHT := 0.62
## She is wider than the fox and fits through fewer gaps; cornered in a pocket
## of trunks by the bank, she turns out of it past the boar rather than press
## on into the trees.
const BLOCKED_WEIGHT := 3.0
## Going round something on the way home: she keeps to one side until she is
## this much nearer home than where she began, and goes no more than
## DETOUR_REACH farther.
const DETOUR_PROGRESS := 3.0
const DETOUR_REACH := 6.0

var running := false
## How long the boar has kept its distance while she is wary.
var kept_distance_for := 0.0
## While she goes round something on the way home: the side she keeps to (1 or
## -1; 0 when she is not), and how far from home she was when she began.
var detour_side := 0.0
var detour_from := 0.0


func _ready() -> void:
	visual = $SowVisual
	animation_player = $SowVisual/AnimationPlayer
	body_probe.radius = BODY_RADIUS
	probe_height = PROBE_HEIGHT
	blocked_weight = BLOCKED_WEIGHT
	super()
	var mesh := visual.find_child("Mesh", true, false) as MeshInstance3D
	if mesh != null and coat != null:
		mesh.set_surface_override_material(0, coat)
	for animation_name in LOOPING_ANIMATIONS:
		animation_player.get_animation(animation_name).loop_mode = Animation.LOOP_LINEAR
	_start_stationary(&"Idle")


## Her walks and her steering keep out of every place but her home.
func _avoids(place: Place) -> bool:
	return place != home


func _physics_process(delta: float) -> void:
	var from_boar := Vector3.ZERO
	var boar_distance := INF
	# How fast the boar comes towards her; negative when it goes away.
	var approach := 0.0
	var attacking := false
	if boar != null:
		from_boar = _flat(global_position - boar.global_position)
		boar_distance = from_boar.length()
		if boar_distance > 0.001:
			approach = _flat(boar.velocity).dot(from_boar / boar_distance)
		attacking = boar.has_method(&"is_attacking") and boar.is_attacking()
	var alarmed := boar_distance < alarm_distance and (approach > quick_boar_speed or attacking)

	var keeps_distance := not alarmed and (boar_distance > far_distance
			or (boar_distance > settle_distance and approach < following_speed))
	if state == State.CALM and (boar_distance < comfort_distance or alarmed):
		state = State.WARY
		kept_distance_for = 0.0
	elif state == State.WARY:
		kept_distance_for = kept_distance_for + delta if keeps_distance else 0.0
		if kept_distance_for >= settle_time:
			running = false
			_settle()

	var direction := Vector3.ZERO
	var speed := 0.0
	if state == State.WARY:
		if alarmed or boar_distance < run_distance:
			running = true
		elif running and boar_distance > settle_distance and approach < quick_boar_speed and not attacking:
			running = false
		direction = _steer_away(from_boar, delta)
		speed = run_speed if running else walk_speed
		_play(&"Run" if running else &"Walk", speed)
	else:
		direction = _calm_direction(delta)
		speed = calm_walk_speed if activity == &"Walk" else 0.0
		_play(activity, speed)
	_move(direction, speed, run_speed * 6.0, delta)


# --- Calm ----------------------------------------------------------------------

## Stands a while, and after one or two of those walks somewhere new; away from
## home she sets off back after one.
func _next_activity() -> void:
	if activity != &"Walk" and (not _at_home() or stationary_in_a_row >= 2 or rng.randf() < 0.5) and _start_walk():
		return
	_start_stationary(&"Idle")


func _at_home() -> bool:
	return home == null or _flat(global_position - home.global_position).length() <= home_range


## Picks a spot with nothing in the way: at home, a few metres off and still
## within her home range; away from it, one that brings her at least 3 m
## nearer. When a place or a trunk stands across every way home, she goes
## round it instead (_start_detour). Either way the spot stays inside the
## wood, out of the other places and away from the boar. False if none is
## found, and she stays put this time.
func _start_walk() -> bool:
	var centre := _flat(home.global_position) if home != null else _flat(global_position)
	var from := _flat(global_position)
	var from_home := from.distance_to(centre)
	if _at_home():
		detour_side = 0.0
	elif detour_side != 0.0 and from_home < detour_from - DETOUR_PROGRESS:
		detour_side = 0.0
	for any_way_out in [false, true]:
		for attempt in range(12):
			var spot: Vector3
			if _at_home():
				var angle := rng.randf_range(0.0, TAU)
				spot = from + Vector3(cos(angle), 0.0, sin(angle)) * rng.randf_range(3.0, 10.0)
				if spot.distance_to(centre) > home_range:
					continue
			else:
				var way := (centre - from).normalized().rotated(Vector3.UP, rng.randf_range(-0.7, 0.7))
				spot = from + way * rng.randf_range(5.0, 12.0)
				if spot.distance_to(centre) > from_home - 3.0:
					continue
			if _open_way(from, spot, any_way_out):
				_walk_to(spot, calm_walk_speed)
				return true
	return not _at_home() and _start_detour(from, centre, from_home)


## Away from home with no way home open: a short step to one side of the way
## home, turned 0.7–2.4 rad from it, as when walking round a place's clear
## ground or stepping back from a trunk. She keeps to one side until she is
## DETOUR_PROGRESS nearer home than where the detour began, so she goes round
## rather than back and forth, and never goes more than DETOUR_REACH farther
## than that. If that side is shut too, she tries the other.
func _start_detour(from: Vector3, centre: Vector3, from_home: float) -> bool:
	# A chase may have carried her off during a detour, beyond its reach: then
	# she begins again from where she stands.
	if detour_side == 0.0 or from_home > detour_from + DETOUR_REACH:
		detour_side = 1.0 if rng.randf() < 0.5 else -1.0
		detour_from = from_home
	var home_way := (centre - from).normalized()
	for side in range(2):
		for any_way_out in [false, true]:
			for attempt in range(16):
				var way := home_way.rotated(Vector3.UP, detour_side * rng.randf_range(0.7, 2.4))
				var spot := from + way * rng.randf_range(3.0, 8.0)
				if spot.distance_to(centre) > detour_from + DETOUR_REACH:
					continue
				if _open_way(from, spot, any_way_out):
					_walk_to(spot, calm_walk_speed)
					return true
		detour_side = -detour_side
	return false


## True if she can walk straight from one spot to the other: inside the wood,
## out of the other places, away from the boar, and with nothing in the way.
func _open_way(from: Vector3, spot: Vector3, any_way_out: bool) -> bool:
	if spot.length() > roam_radius or _crosses_place(from, spot, any_way_out):
		return false
	if boar != null and _nears_boar(from, spot):
		return false
	return not _blocked(spot - from)


## True if a walk ends within 3 m beyond her comfort distance of the boar, or
## passes within 1 m beyond it, nearer than she is now.
func _nears_boar(from: Vector3, to: Vector3) -> bool:
	var at := _flat(boar.global_position)
	if to.distance_to(at) < comfort_distance + 3.0:
		return true
	var closest := Geometry3D.get_closest_point_to_segment(at, from, to).distance_to(at)
	return closest < minf(comfort_distance + 1.0, from.distance_to(at) - 0.01)


func _play(animation_name: StringName, speed: float) -> void:
	var playback := 1.0
	var size := visual.scale.y
	if animation_name == &"Walk":
		playback = clampf(speed / (WALK_CLIP_SPEED * size), 0.5, MAX_PLAYBACK)
	elif animation_name == &"Run":
		playback = clampf(speed / (RUN_CLIP_SPEED * size), 0.5, MAX_PLAYBACK)
	_play_clip(animation_name, playback)
