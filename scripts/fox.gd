class_name Fox
extends WaryAnimal
## A fox that goes about its business in the wood and keeps its distance from
## the boar. It is on its own physics layer (3) and collides only with layer 1,
## the ground, trees, stones and bank; the places see only layer 2, the boar's.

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
## The sphere swept ahead to see whether the fox's body fits through a gap,
## and the height of its middle.
const BODY_RADIUS := 0.2
const PROBE_HEIGHT := 0.3
## How strongly its steering turns from a way it cannot travel far.
const BLOCKED_WEIGHT := 1.5

var galloping := false


func _ready() -> void:
	visual = $FoxVisual
	animation_player = $FoxVisual/AnimationPlayer
	body_probe.radius = BODY_RADIUS
	probe_height = PROBE_HEIGHT
	blocked_weight = BLOCKED_WEIGHT
	super()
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
		galloping = false
		_settle()

	var direction := Vector3.ZERO
	var speed := 0.0
	if state == State.WARY:
		if boar_distance < bolt_distance or boar_speed > quick_boar_speed:
			galloping = true
		direction = _steer_away(from_boar, delta)
		speed = gallop_speed if galloping else walk_speed
		_play(&"Gallop" if galloping else &"Walk", speed)
	else:
		direction = _calm_direction(delta)
		speed = walk_speed if activity == &"Walk" else 0.0
		_play(activity, speed)
	_move(direction, speed, gallop_speed * 6.0, delta)


# --- Calm ----------------------------------------------------------------------

## Sniffs, eats or stands a while, and after one or two of those walks somewhere new.
func _next_activity() -> void:
	if activity != &"Walk" and (stationary_in_a_row >= 2 or rng.randf() < 0.5) and _start_walk():
		return
	var choices: Array[StringName] = [&"Idle", &"Idle_2_HeadLow", &"Eating"]
	_start_stationary(choices[rng.randi_range(0, choices.size() - 1)])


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
			_walk_to(spot, walk_speed)
			return true
	return false


func _play(animation_name: StringName, speed: float) -> void:
	var playback := 1.0
	var model_scale := visual.scale.x
	if animation_name == &"Walk":
		playback = clampf(speed / (WALK_FOOT_SPEED * model_scale), 0.5, MAX_PLAYBACK)
	elif animation_name == &"Gallop":
		playback = clampf(speed / (GALLOP_FOOT_SPEED * model_scale), 0.5, MAX_PLAYBACK)
	_play_clip(animation_name, playback)
