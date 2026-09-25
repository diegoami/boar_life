class_name WaryAnimal
extends CharacterBody3D
## What the wary animals of the wood share, the fox and the sow: calm
## activities (standing a while, walking to a new spot), moving off from the
## boar with body-wide steering that turns from the bank, the trees and the
## places, and the physics of moving. Each animal decides when it moves off,
## how fast, and where its calm walks lead. Each is on its own physics layer
## and collides only with layer 1, the ground, trees, stones and bank; the
## places see only layer 2, the boar's, and the animals never see each other.
## The piglets (scripts/piglet.gd) share the physics, the calm clips and the
## steering towards a spot, though they are never wary.

enum State { CALM, WARY }

@export var turn_speed := 8.0
## Calm spots stay this far from the wood's centre, inside the trees.
@export var roam_radius := 43.0
## Moving off, it steers away from ground farther out than this.
@export var edge_radius := 45.0
## 0 picks a new seed each run; the tests set one.
@export var rng_seed := 0
@export var boar: CharacterBody3D
@export var places_root: Node3D

const STEER_DIRECTIONS := 16
## Moving off, it holds a heading this long before choosing again, so it does not dither.
const STEER_INTERVAL := 0.1

## Set by each animal in its _ready, before calling this one's.
var visual: Node3D
var animation_player: AnimationPlayer
var state := State.CALM
var activity: StringName = &"Idle"
var activity_time_left := 0.0
var stationary_in_a_row := 0
var target := Vector3.ZERO
var stuck_time := 0.0
var steer := Vector3.ZERO
var steer_time := 0.0
var rng := RandomNumberGenerator.new()
## The places its walks and its steering keep out of.
var places: Array[Place] = []
## The sphere swept ahead to see whether the body fits through a gap; each
## animal sets its radius, and the height of its middle, in its _ready.
var body_probe := SphereShape3D.new()
var probe_height := 0.0
## How much the steering shuns a way the body cannot travel far: a fully
## blocked way loses this much against the best way away, which scores 1.
## Each animal sets its own in its _ready.
var blocked_weight := 0.0


func _ready() -> void:
	if rng_seed == 0:
		rng.randomize()
	else:
		rng.seed = rng_seed
	if places_root != null:
		for child in places_root.get_children():
			if child is Place and _avoids(child):
				places.append(child)


## True for a place its walks and steering keep out of: every place, unless
## an animal says otherwise.
func _avoids(_place: Place) -> bool:
	return true


## Turns towards `direction` and moves at `speed`, or slows to a stop at
## `stop_rate` m/s²; falls, slides along what it meets, and notes when a calm
## walk is held up.
func _move(direction: Vector3, speed: float, stop_rate: float, delta: float) -> void:
	if direction.length_squared() > 0.01 and speed > 0.0:
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), 1.0 - exp(-turn_speed * delta))
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, stop_rate * delta)
		velocity.z = move_toward(velocity.z, 0.0, stop_rate * delta)
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = -0.1
	var before := global_position
	move_and_slide()
	if state == State.CALM and activity == &"Walk":
		stuck_time = stuck_time + delta if _flat(global_position - before).length() < speed * delta * 0.3 else 0.0


# --- Calm ----------------------------------------------------------------------

## The way to walk this frame while calm, or zero while standing; moves on to
## the next activity when this one is over, the spot is reached, or the walk is
## held up.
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


## Chooses what to do next; each animal has its own.
func _next_activity() -> void:
	_start_stationary(&"Idle")


func _start_stationary(animation_name: StringName) -> void:
	activity = animation_name
	stationary_in_a_row += 1
	var clip := animation_player.get_animation(animation_name).length
	activity_time_left = clip * rng.randi_range(1, 2)


## Walks to `spot`, allowing the time it takes at `speed` and 3 s more.
func _walk_to(spot: Vector3, speed: float) -> void:
	activity = &"Walk"
	target = spot
	activity_time_left = _flat(spot - global_position).length() / speed + 3.0
	stationary_in_a_row = 0
	stuck_time = 0.0


## Back to its business, standing a while first.
func _settle() -> void:
	state = State.CALM
	steer = Vector3.ZERO
	_start_stationary(&"Idle")


## True if the straight way from one spot to another passes through a place
## or ends in one. An animal already in a place's clear ground, after moving
## off from the boar, walks out, ending outside it and never nearer the middle;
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

## The heading while moving off, chosen again every STEER_INTERVAL.
func _steer_away(from_boar: Vector3, delta: float) -> Vector3:
	steer_time -= delta
	if steer_time <= 0.0 or steer == Vector3.ZERO:
		steer = _away_direction(from_boar)
		steer_time = STEER_INTERVAL
	return steer


## The way that best leads away from the boar, turned from the bank, from gaps
## too narrow for the body, and from the places.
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
		score -= (1.0 - _clearance(direction * 2.5)) * blocked_weight
		for place in places:
			if _flat(place.global_position - ahead).length() < place.clear_radius:
				score -= 0.3
		if score > best_score:
			best_score = score
			best = direction
	return best


## Towards `way`, chosen again every STEER_INTERVAL, turned from the bank and
## from ways too narrow for the body.
func _steer_towards(way: Vector3, delta: float) -> Vector3:
	steer_time -= delta
	if steer_time <= 0.0 or steer == Vector3.ZERO:
		var want := way.normalized()
		var best := want
		var best_score := -INF
		for index in range(STEER_DIRECTIONS):
			var angle := TAU * float(index) / float(STEER_DIRECTIONS)
			var direction := Vector3(cos(angle), 0.0, sin(angle))
			var score := direction.dot(want) + 0.25 * direction.dot(steer)
			var ahead_radius := _flat(global_position + direction * 3.0).length()
			if ahead_radius > edge_radius:
				score -= (ahead_radius - edge_radius) * 0.8
			score -= (1.0 - _clearance(direction * 1.5)) * blocked_weight
			if score > best_score:
				best_score = score
				best = direction
		steer = best
		steer_time = STEER_INTERVAL
	return steer


# --- Helpers -------------------------------------------------------------------

## True if a tree, stone or the bank stands along the way.
func _blocked(way: Vector3) -> bool:
	return _clearance(way) < 1.0


## How much of the way, from 0 to 1, the body can travel before it meets a
## tree, a stone or the bank.
func _clearance(way: Vector3) -> float:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = body_probe
	query.transform = Transform3D(Basis(), global_position + Vector3.UP * probe_height)
	query.motion = way
	query.collision_mask = 1
	query.exclude = [get_rid()]
	return get_world_3d().direct_space_state.cast_motion(query)[0]


## Plays a clip at `playback`, blending from the last one when it changes.
func _play_clip(animation_name: StringName, playback: float) -> void:
	animation_player.speed_scale = playback
	if animation_player.current_animation != animation_name:
		animation_player.play(animation_name, 0.25)


func _flat(vector: Vector3) -> Vector3:
	return Vector3(vector.x, 0.0, vector.z)
