class_name Piglet
extends WaryAnimal
## One of the sow's piglets: the boar's model at about 0.3 of his size, in a
## striped coat (the litter sets both). It keeps to its place in a loose line
## behind the sow, trotting when the family walks and running when the boar
## runs, keeps inside the wood, and steps out of the boar's way as she does.
## It is on its own physics layer (5) and collides only with layer 1: the
## places see only the boar's layer, and the fox, which looks only at the
## boar, ignores it.

## Its top speed: faster than the sow's run (5.2 m/s), so it keeps up.
@export var run_speed := 6.0
## Faster than this it plays `Run`, a trot at the family's walk and a run at
## the boar's; slower, `Walk`.
@export var trot_from := 1.6

## The boar moves at 2.2 m/s playing `Walk` and 4.4 m/s playing `Run`, both at
## a playback speed of 1; at a piglet's size the clips play faster in
## proportion, up to MAX_PLAYBACK, so its little steps look like his.
const WALK_CLIP_SPEED := 2.2
const RUN_CLIP_SPEED := 4.4
const MAX_PLAYBACK := 4.5
const LOOPING_ANIMATIONS: Array[StringName] = [&"Idle", &"Walk", &"Run"]
## The sphere swept ahead to see whether its body fits through a gap: wider
## than its capsule (0.15 m), and held clear of the ground.
const BODY_RADIUS := 0.17
const PROBE_HEIGHT := 0.25
const BLOCKED_WEIGHT := 3.0
## Ahead of the moving boar and within this of his way, it steps out to this
## much and a little more to one side, as the sow does at 2.2 m.
const AWAY_FROM_HIS_WAY := 1.6
## It counts as ahead of him this far along his way.
const WAY_AHEAD := 6.0
## It moves as its place does, and closes the gap to it at this rate (m/s
## for each metre); slower than STAND_SPEED it stands. Nearer than
## STEER_FROM it goes straight, without the steering's sixteen ways.
const CLOSE_RATE := 2.0
const STAND_SPEED := 0.15
const STEER_FROM := 1.0
## Farther than this from its place, it runs to catch up.
const CATCH_UP := 4.0
## Held up this long, it tries a way to one side for UNSTICK_TIME; sooner
## while stepping out of the boar's way.
const STUCK_AFTER := 0.5
const STUCK_WHILE_GIVING_WAY := 0.15
const UNSTICK_TIME := 0.4

@export var sow: Sow
var litter: Litter
## Its place in the line: 0 is nearest the sow.
var index := 0
## Whether it is stepping out of the boar's way.
var giving_way := false
var held_up := 0.0
var unstick_left := 0.0
var unstick_way := Vector3.ZERO
## Its place last frame.
var last_place := Vector3.ZERO
var has_last_place := false


func _ready() -> void:
	visual = $PigletVisual
	animation_player = $PigletVisual/AnimationPlayer
	body_probe.radius = BODY_RADIUS
	probe_height = PROBE_HEIGHT
	blocked_weight = BLOCKED_WEIGHT
	super()
	for animation_name in LOOPING_ANIMATIONS:
		animation_player.get_animation(animation_name).loop_mode = Animation.LOOP_LINEAR
	_play_clip(&"Idle", 1.0)


func _physics_process(delta: float) -> void:
	if litter == null or sow == null:
		return
	var place := litter.place_for(index)
	var to_place := _flat(place - global_position)
	var was_giving_way := giving_way
	giving_way = false
	if boar != null:
		var boar_speed := _flat(boar.velocity).length()
		if boar_speed > 0.3:
			var forward := _flat(boar.velocity).normalized()
			var right := forward.cross(Vector3.UP)
			var from_boar := _flat(global_position - boar.global_position)
			var ahead := from_boar.dot(forward)
			var aside := from_boar.dot(right)
			var side := signf(aside) if absf(aside) > 0.15 else _family_side(right)
			if ahead > -0.5 and ahead < WAY_AHEAD and absf(aside) < AWAY_FROM_HIS_WAY:
				# In his way: straight out to its side, at a run.
				giving_way = true
				to_place = right * side * (AWAY_FROM_HIS_WAY + 0.3 - absf(aside))
			else:
				# Its place is in his way: it waits beside his way until he has passed.
				var place_from := _flat(place - boar.global_position)
				var place_ahead := place_from.dot(forward)
				if place_ahead > -0.5 and place_ahead < WAY_AHEAD and absf(place_from.dot(right)) < AWAY_FROM_HIS_WAY:
					var beside := _flat(boar.global_position) + forward * place_ahead + right * side * (AWAY_FROM_HIS_WAY + 0.3)
					to_place = beside - _flat(global_position)
	# How its place moves along her way, so it keeps pace without stopping
	# and starting.
	var place_motion := Vector3.ZERO
	if has_last_place and delta > 0.0:
		place_motion = _flat(place - last_place) / delta
		if place_motion.length() > run_speed:
			place_motion = place_motion.normalized() * run_speed
	last_place = place
	has_last_place = true
	var gap := to_place.length()
	var direction := Vector3.ZERO
	var speed := 0.0
	if giving_way:
		# Out of his way at a run, turning at once, and round a trunk that
		# stands on that side.
		if not was_giving_way:
			steer_time = 0.0
		speed = run_speed
		direction = _steer_towards(to_place, delta) if gap > 0.01 else Vector3.ZERO
	elif gap > CATCH_UP:
		speed = run_speed
		direction = _steer_towards(to_place, delta)
	else:
		var wanted := place_motion + to_place * CLOSE_RATE
		speed = minf(wanted.length(), run_speed)
		if speed < STAND_SPEED:
			speed = 0.0
		elif gap > STEER_FROM:
			direction = _steer_towards(wanted, delta)
		else:
			direction = wanted.normalized()
	direction = _unstick(direction, speed, delta)
	var before := global_position
	_move(direction, speed, run_speed * 6.0, delta)
	var moved := _flat(global_position - before).length() / delta if delta > 0.0 else 0.0
	_play_steps(moved if speed > 0.0 else 0.0)


## The side of the boar's way the sow is on, where the family keeps.
func _family_side(right: Vector3) -> float:
	var aside := _flat(sow.global_position - boar.global_position).dot(right)
	return 1.0 if aside >= 0.0 else -1.0


## Held up against a trunk while going somewhere, it tries a way to one side
## for a moment, the other side each time.
func _unstick(direction: Vector3, speed: float, delta: float) -> Vector3:
	if unstick_left > 0.0:
		unstick_left -= delta
		return unstick_way
	if speed > 0.5 and direction != Vector3.ZERO and _flat(get_real_velocity()).length() < speed * 0.3:
		held_up += delta
	else:
		held_up = 0.0
	if held_up >= (STUCK_WHILE_GIVING_WAY if giving_way else STUCK_AFTER):
		held_up = 0.0
		unstick_left = UNSTICK_TIME
		var turn := PI * 0.5 if rng.randf() < 0.5 else -PI * 0.5
		unstick_way = direction.rotated(Vector3.UP, turn)
		if _blocked(unstick_way * 1.0):
			unstick_way = -unstick_way
		steer = Vector3.ZERO
		return unstick_way
	return direction


## `Idle` standing, `Walk` slowly, `Run` faster: a trot at the family's walk,
## a run at the boar's.
func _play_steps(speed: float) -> void:
	var size := visual.scale.y
	if speed < 0.2:
		_play_clip(&"Idle", 1.0)
	elif speed < trot_from:
		_play_clip(&"Walk", clampf(speed / (WALK_CLIP_SPEED * size), 0.5, MAX_PLAYBACK))
	else:
		_play_clip(&"Run", clampf(speed / (RUN_CLIP_SPEED * size), 0.5, MAX_PLAYBACK))
