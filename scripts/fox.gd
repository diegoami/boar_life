class_name Fox
extends CharacterBody3D
## A fox that goes about its business in the wood and keeps its distance from
## the boar. It is on its own physics layer (3) and collides only with layer 1,
## the ground, trees, stones and bank; the places see only layer 2, the boar's.

enum State { CALM, WARY }

## It moves off when the boar comes this close.
@export var comfort_distance := 8.0
## Closer than this, or with the boar running, it gallops instead of walking.
@export var bolt_distance := 5.5
## It goes back to its business once the boar is this far away.
@export var settle_distance := 13.0
@export var walk_speed := 0.8
@export var gallop_speed := 5.6
## A boar moving faster than this is running: faster than its walk (2.2 m/s),
## slower than its run (4.4 m/s).
@export var quick_boar_speed := 3.0
@export var turn_speed := 8.0
## Calm spots stay this far from the wood's centre, inside the trees.
@export var roam_radius := 43.0
## Moving off, it steers away from ground farther out than this.
@export var edge_radius := 45.0
## 0 picks a new seed each run; the test sets one.
@export var rng_seed := 0
@export var boar: CharacterBody3D
@export var places_root: Node3D

## How fast the feet travel along the ground in the pack's clips at a playback
## speed of 1, in model units per second, measured from the IK foot targets in
## Fox.gltf. The fox moves faster than its clips, so they play faster, up to
## MAX_PLAYBACK; past that the feet slide. At a 5.6 m/s gallop they travel
## about 3.0 m/s, so nearly half the motion is slide.
const WALK_FOOT_SPEED := 2.3
const GALLOP_FOOT_SPEED := 7.1
const MAX_PLAYBACK := 2.5
const CALM_ANIMATIONS: Array[StringName] = [&"Idle", &"Idle_2_HeadLow", &"Eating", &"Walk"]
const LOOPING_ANIMATIONS: Array[StringName] = [&"Idle", &"Idle_2_HeadLow", &"Eating", &"Walk", &"Gallop"]
const STEER_DIRECTIONS := 16
## Moving off, it holds a heading this long before choosing again, so it does not dither.
const STEER_INTERVAL := 0.1
## The sphere swept ahead to see whether the fox's body fits through a gap.
const BODY_RADIUS := 0.2

@onready var visual: Node3D = $FoxVisual
@onready var animation_player: AnimationPlayer = $FoxVisual/AnimationPlayer

var state := State.CALM
var galloping := false
var activity: StringName = &"Idle"
var activity_time_left := 0.0
var stationary_in_a_row := 0
var target := Vector3.ZERO
var stuck_time := 0.0
var steer := Vector3.ZERO
var steer_time := 0.0
var rng := RandomNumberGenerator.new()
var places: Array[Place] = []
var body_probe := SphereShape3D.new()


func _ready() -> void:
	body_probe.radius = BODY_RADIUS
	if rng_seed == 0:
		rng.randomize()
	else:
		rng.seed = rng_seed
	if places_root != null:
		for child in places_root.get_children():
			if child is Place:
				places.append(child)
	for animation_name in LOOPING_ANIMATIONS:
		animation_player.get_animation(animation_name).loop_mode = Animation.LOOP_LINEAR
	_start_stationary(&"Idle")


func _physics_process(delta: float) -> void:
	var from_boar := Vector3.ZERO
	var boar_speed := 0.0
	if boar != null:
		from_boar = _flat(global_position - boar.global_position)
		boar_speed = _flat(boar.velocity).length()
	var boar_distance := from_boar.length() if boar != null else INF

	if state == State.CALM and boar_distance < comfort_distance:
		state = State.WARY
	elif state == State.WARY and boar_distance > settle_distance:
		state = State.CALM
		galloping = false
		steer = Vector3.ZERO
		_start_stationary(&"Idle")

	var direction := Vector3.ZERO
	var speed := 0.0
	if state == State.WARY:
		if boar_distance < bolt_distance or boar_speed > quick_boar_speed:
			galloping = true
		steer_time -= delta
		if steer_time <= 0.0 or steer == Vector3.ZERO:
			steer = _away_direction(from_boar)
			steer_time = STEER_INTERVAL
		direction = steer
		speed = gallop_speed if galloping else walk_speed
		_play(&"Gallop" if galloping else &"Walk", speed)
	else:
		direction = _calm_direction(delta)
		speed = walk_speed if activity == &"Walk" else 0.0
		_play(activity, speed)

	if direction.length_squared() > 0.01 and speed > 0.0:
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), 1.0 - exp(-turn_speed * delta))
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, gallop_speed * 6.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, gallop_speed * 6.0 * delta)
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = -0.1
	var before := global_position
	move_and_slide()
	if state == State.CALM and activity == &"Walk":
		stuck_time = stuck_time + delta if _flat(global_position - before).length() < speed * delta * 0.3 else 0.0


# --- Calm ----------------------------------------------------------------------

func _calm_direction(delta: float) -> Vector3:
	activity_time_left -= delta
	if activity != &"Walk":
		if activity_time_left <= 0.0:
			_next_activity()
		return Vector3.ZERO
	var offset := _flat(target - global_position)
	if offset.length() < 0.4 or activity_time_left <= 0.0 or stuck_time > 0.6:
		_next_activity()
		return Vector3.ZERO
	return offset.normalized()


## Sniffs, eats or stands a while, and after one or two of those walks somewhere new.
func _next_activity() -> void:
	if activity != &"Walk" and (stationary_in_a_row >= 2 or rng.randf() < 0.5) and _start_walk():
		return
	var choices: Array[StringName] = [&"Idle", &"Idle_2_HeadLow", &"Eating"]
	_start_stationary(choices[rng.randi_range(0, choices.size() - 1)])


func _start_stationary(animation_name: StringName) -> void:
	activity = animation_name
	stationary_in_a_row += 1
	var clip := animation_player.get_animation(animation_name).length
	activity_time_left = clip * rng.randi_range(1, 2)


## Picks a spot on open ground a few metres off, with nothing in the way; false
## if none is found, and the fox stays put this time. A fox in a place's clear
## ground that finds no way out leading away from the middle, as on the bank
## side of the Fern Bank, then takes any way out that ends outside it.
func _start_walk() -> bool:
	for any_way_out in [false, true]:
		for attempt in range(12):
			var angle := rng.randf_range(0.0, TAU)
			var spot := global_position + Vector3(cos(angle), 0.0, sin(angle)) * rng.randf_range(4.0, 12.0)
			spot.y = 0.0
			if _flat(spot).length() > roam_radius or _crosses_place(global_position, spot, any_way_out):
				continue
			if boar != null and _flat(spot - boar.global_position).length() < comfort_distance + 3.0:
				continue
			if _blocked(_flat(spot - global_position)):
				continue
			activity = &"Walk"
			target = spot
			activity_time_left = _flat(spot - global_position).length() / walk_speed + 3.0
			stationary_in_a_row = 0
			stuck_time = 0.0
			return true
	return false


## True if the straight way from one spot to another passes through a place
## or ends in one. A fox already in a place's clear ground, after moving off
## from the boar, walks out, ending outside it and never nearer the middle;
## with `any_way_out`, it only has to end outside.
func _crosses_place(from: Vector3, to: Vector3, any_way_out := false) -> bool:
	for place in places:
		var centre := _flat(place.global_position)
		var closest := Geometry3D.get_closest_point_to_segment(centre, _flat(from), _flat(to)).distance_to(centre)
		var start := _flat(from).distance_to(centre)
		if start < place.clear_radius:
			if _flat(to).distance_to(centre) < place.clear_radius:
				return true
			if not any_way_out and closest < start - 0.01:
				return true
		elif closest < place.clear_radius:
			return true
	return false


# --- Wary ----------------------------------------------------------------------

## The way that best leads away from the boar, turned from the bank, from gaps
## too narrow for the fox, and from the places.
func _away_direction(from_boar: Vector3) -> Vector3:
	var away := from_boar.normalized() if from_boar.length_squared() > 0.0001 else -global_basis.z
	var heading := steer
	var best := away
	var best_score := -INF
	for index in range(STEER_DIRECTIONS):
		var angle := TAU * float(index) / float(STEER_DIRECTIONS)
		var direction := Vector3(cos(angle), 0.0, sin(angle))
		var score := direction.dot(away) + 0.25 * direction.dot(heading)
		var ahead := global_position + direction * 3.0
		var ahead_radius := _flat(ahead).length()
		if ahead_radius > edge_radius:
			score -= (ahead_radius - edge_radius) * 0.8
		score -= (1.0 - _clearance(direction * 2.5)) * 1.5
		for place in places:
			if _flat(place.global_position - ahead).length() < place.clear_radius:
				score -= 0.3
		if score > best_score:
			best_score = score
			best = direction
	return best


# --- Helpers -------------------------------------------------------------------

## True if a tree, stone or the bank stands along the way.
func _blocked(way: Vector3) -> bool:
	return _clearance(way) < 1.0


## How much of the way, from 0 to 1, the fox's body can travel before it meets
## a tree, a stone or the bank.
func _clearance(way: Vector3) -> float:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = body_probe
	query.transform = Transform3D(Basis(), global_position + Vector3.UP * 0.3)
	query.motion = way
	query.collision_mask = 1
	query.exclude = [get_rid()]
	return get_world_3d().direct_space_state.cast_motion(query)[0]


func _play(animation_name: StringName, speed: float) -> void:
	var playback := 1.0
	var model_scale := visual.scale.x
	if animation_name == &"Walk":
		playback = clampf(speed / (WALK_FOOT_SPEED * model_scale), 0.5, MAX_PLAYBACK)
	elif animation_name == &"Gallop":
		playback = clampf(speed / (GALLOP_FOOT_SPEED * model_scale), 0.5, MAX_PLAYBACK)
	animation_player.speed_scale = playback
	if animation_player.current_animation != animation_name:
		animation_player.play(animation_name, 0.25)


func _flat(vector: Vector3) -> Vector3:
	return Vector3(vector.x, 0.0, vector.z)
