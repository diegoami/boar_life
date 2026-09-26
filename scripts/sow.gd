class_name Sow
extends WaryAnimal
## The sow at the Wallow: the boar's model, smaller and a little narrower, with
## a lighter, greyer coat. She idles and walks about her home, the Wallow, and
## is gently wary: a walking boar may come closer to her than to the fox before
## she walks off, and she runs from a boar that runs at her or attacks near
## her; such a scare switches the boar's run mode (key 3) off, so he walks
## again. She is on her own physics layer (4) and collides only with layer 1;
## the places see only layer 2, the boar's, and the fox and she ignore each
## other.
##
## A boar that walks up to her while she is calm begins the courtship, four
## steps after the real ritual: he follows her as she leads him through her
## home, grunts on the beat of her ear flicks, nudges her flank, and rests his
## head on her back. Rushing her, by running or attacking near her, frightens
## her and she runs; the courtship keeps the step it had reached, and once she
## is calm again, walking up to her goes on from that step. Once they are a
## couple she walks with him through the wood instead of keeping away.
##
## Once they are a couple, the boar takes her home: when both are at the
## Wallow and he stands there a moment, she makes a nest, gathering in short
## loops about it while it grows in stages; then she rests on it, and the
## wait, the real 115 days shortened, counts only while he stays near. Then
## her piglets are born (scripts/litter.gd), and she walks with him again,
## the piglets following her.
##
## Outside the courtship she keeps every distance rule above. In its first two
## steps she keeps the first slice's floor too, without taking fright: a
## walking boar nearer than step_ahead_distance makes her step on ahead, at a
## run only when he corners her. Only in steps 3 and 4 does she let him touch
## her.

## Sent at each beat of her ears in the courtship's second step, and when
## they become a couple.
signal ears_flicked
signal bonded_with_boar
## Sent when she begins her nest, and when her piglets are born.
signal nest_begun
signal piglets_born(count: int)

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

@export_group("Courtship")
## Step 1: she leads him on through her home at this pace while he walks after
## her, from follow_near_distance out to follow_far_distance; while he stands
## she waits for him. The bar fills while he walks in that band…
@export var follow_near_distance := 3.0
@export var follow_far_distance := 12.0
@export var lead_walk_speed := 1.4
## …for this long in all. Beyond the band it drains at this rate (seconds
## lost a second); it does not reset at once.
@export var follow_time := 15.0
@export var follow_drain_rate := 1.0
## Once the boar has stood still this long she waits for him, standing.
@export var wait_after := 0.3
## In steps 1 and 2, a walking boar nearer than this makes her step on ahead,
## at a brisk walk, faster than his, until he is STEP_AHEAD_MARGIN farther
## off; within her run distance, cornered, she runs ahead. It is no fright:
## the courtship goes on.
@export var step_ahead_distance := 3.5
@export var step_ahead_speed := 3.0
## With no progress left and the boar beyond the band this long, or in steps
## 2–4 beyond it this long, she loses interest: the courtship waits at the
## step it had reached until he walks up to her again.
@export var lose_interest_time := 5.0
## Step 2: her ears flick this often; a grunt this early or this late counts
## as on the beat. The boar must be within the band's far edge to be heard.
@export var beat_interval := 1.2
@export var beat_early := 0.25
@export var beat_late := 0.25
## Good grunts that finish the step. One miss is forgiven: this many misses
## in a row start the good grunts again from none, still in step 2, and a
## good grunt clears the misses (owner decisions 4 and 6 of the follow-up,
## 2026-09-26: with two forgiven, tapping every 0.8-0.9 s, never watching the
## beat, got a hit and two misses every two beats, and finished the step). A
## beat that passes with no grunt is a miss too, and so is a beat with two
## grunts, which loses its good grunt (owner decision 5).
@export var grunts_needed := 4
@export var misses_allowed := 2
## Step 3: the boar's snout within this of her flank, beside her middle and
## facing her, and he nudges.
@export var nudge_reach := 1.5
## Step 4: he holds the nudge key this long, beside her and standing still.
@export var rest_time := 3.0
## As a couple: she keeps this far behind him and this far to one side while
## he moves, and when he has stood still this long she wanders within
## wander_range of him.
@export var companion_behind := 2.6
@export var companion_aside := 1.8
@export var wander_after := 1.2
@export var wander_range := 6.0

@export_group("The family")
## Her nest, at the Wallow.
@export var nest: Nest
## After the bond she begins the nest when both are this near the Wallow's
## middle and the boar has stood still there this long.
@export var home_reach := 8.0
@export var home_stand_time := 2.0
## She gathers this long, near the nest, walking short loops about it this
## far out and pausing at each stop to gather.
@export var gather_time := 20.0
@export var gather_loop := 1.4
@export var gather_pause := 0.6
## The wait on the nest: the real 115 days shortened. It counts only while
## the boar is within wait_near of the nest.
@export var wait_time := 60.0
@export var wait_near := 20.0
## Her litter: this many piglets at the least and at the most, from her seed.
@export var litter_min := 4
@export var litter_max := 6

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
## Stepping on ahead, she goes on until the boar is this much farther off
## than step_ahead_distance.
const STEP_AHEAD_MARGIN := 1.0
## From the boar's centre to its snout, and from her centre to her flank and
## along her flank to either end of "beside her middle".
const SNOUT_REACH := 0.8
const FLANK_WIDTH := 0.4
const FLANK_LENGTH := 0.6
## The boar faces her within about 60° to nudge.
const NUDGE_FACING := 0.5
## Standing still, for the rest: slower than this.
const STILL_SPEED := 0.2
## Her ear flick: how long it shows, and how far her head twitches.
const FLICK_TIME := 0.25
## The ring on the ground where the boar stands to nudge her, in steps 3 and
## 4: this far out from her middle, square to her flank, so that his snout,
## SNOUT_REACH ahead of him, is half a metre from her flank as he faces her;
## yellow, and green once a nudge would reach her.
const RING_OUT := FLANK_WIDTH + SNOUT_REACH + 0.5
const RING_HEIGHT := 0.2
const RING_BODY := 0.9
const RING_WAITING := Color(1.0, 0.84, 0.3)
const RING_READY := Color(0.55, 1.0, 0.45)
## How often the ring checks which side of her is open.
const RING_SIDE_CHECK := 0.5
const FLICK_ROLL := 0.18
## As a couple, ahead of the walking boar she keeps at least this far to one
## side of his way.
const AWAY_FROM_HIS_WAY := 2.2
## Walking along the edge or back past the boar in step 1, her walk ends at
## least this far beyond her comfort distance of him, or beyond where he is
## now when he is nearer.
const EDGE_CLEAR := 1.0
## Cornered at edge_radius, the last sweep's way may end this much farther
## out; never beyond edge_radius plus this, where the trees still stand (they
## stop at 47 m), unless she already stands beyond it.
const EDGE_SLACK := 1.0
## The last sweep's walks, longest first.
const SWEEP_LENGTHS: Array[float] = [8.0, 6.0, 4.0, 3.0, 2.0, 1.0]
## Her short pause in step 1 when no way on is open.
const LEAD_PAUSE := 0.5
## The boar stands still, for coming home, slower than this; as her companion.
const STANDING_SPEED := 0.3
## Before the nest, her walks near him at the Wallow end this far inside its
## home_reach.
const HOME_MARGIN := 1.0
## Gathering, each stop is this much farther round the nest (about a fifth
## of a loop); she gathers only this near its middle.
const GATHER_STEP := 1.25
const GATHER_NEAR := 2.6
## On the nest she stands within this of its middle.
const ON_NEST := 0.3

## After the bond: a couple on the way home, then her nest, the wait on it,
## and the family.
enum Family { COUPLE, NESTING, WAITING, FAMILY }

var running := false
## How long the boar has kept its distance while she is wary.
var kept_distance_for := 0.0
## While she goes round something on the way home: the side she keeps to (1 or
## -1; 0 when she is not), and how far from home she was when she began.
var detour_side := 0.0
var detour_from := 0.0

## The courtship: 0 when none is under way, else the step, 1–4.
var courtship_step := 0
## The step it had reached when a scare or a lapse stopped it, 0 if none:
## walking up to her again goes on from there. Whether the courtship under
## way went on so, rather than began.
var resume_step := 0
var courtship_resumed := false
var bonded := false
## Step 1: seconds of good following, and how long she has had none with the
## boar beyond the band; whether the bar fills this frame.
var follow_progress := 0.0
var lapse_time := 0.0
var following_well := false
## Steps 1 and 2: whether she steps on ahead of a boar that came too near.
var stepping_ahead := false
## How long the boar has stood still.
var boar_still_time := 0.0
## How many step-1 walks the last pass's sweep has picked (the courtship test
## checks that its pockets reach it).
var swept_walks := 0
## Step 2: seconds since it began, beats so far, the last beat a grunt was
## counted on, the last beat checked for a grunt, and the tallies.
var beat_clock := 0.0
var beats := 0
var grunted_beat := 0
var checked_beat := 0
## The last beat a grunt was nearest to, counted or not: a beat no grunt came
## near is a miss once half a beat has passed, and a second grunt near one
## makes it a miss.
var touched_beat := -1
var good_grunts := 0
var misses_in_a_row := 0
## The whole courtship: how long the boar has been beyond the band.
var away_time := 0.0
## How long the step under way has lasted.
var step_time := 0.0
## Step 4: seconds of rest held.
var rest_progress := 0.0
## Since a rush, until she settles again.
var frightened := false
## Whether a scare switched the boar's run mode off, since she was last calm.
var stopped_his_run := false
## Counting down: her ear flick, and the last grunt's verdict ("hit" or
## "miss") and a nudge out of reach.
var flick_time_left := 0.0
var grunt_verdict: StringName = &""
var grunt_verdict_time_left := 0.0
var nudge_missed_time_left := 0.0
## As a couple: how long the boar has stood still, and the side of him she keeps to.
var boar_still_for := 0.0
var companion_side := 1.0
## As a couple: whether she is stepping out of his way.
var giving_way := false
var head_gesture := HeadGesture.new()
var family_stage := Family.COUPLE
## How long the boar has stood at home with her; seconds of gathering and of
## the wait; where she is round the nest while gathering; and her litter.
var home_stand := 0.0
var gather_progress := 0.0
var wait_progress := 0.0
var gather_angle := 0.0
var litter_size := 0
## The flick shown over her head, for players who cannot see her ears move.
var ear_marker := Label3D.new()
## Where the boar stands to nudge her; the side of her it is on (1 her right,
## -1 her left), and the time until that side is checked again.
var nudge_ring := MeshInstance3D.new()
var ring_side := 1.0
var ring_check_left := 0.0
var ring_material := StandardMaterial3D.new()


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
	var skeletons := visual.find_children("*", "Skeleton3D", true, false)
	if not skeletons.is_empty():
		head_gesture.bone_name = &"Head"
		skeletons[0].add_child(head_gesture)
	ear_marker.name = "EarFlick"
	ear_marker.text = "^  ^"
	ear_marker.font_size = 72
	ear_marker.outline_size = 16
	ear_marker.modulate = Color(1.0, 0.86, 0.45)
	ear_marker.outline_modulate = Color(0.05, 0.04, 0.02, 0.85)
	ear_marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	ear_marker.no_depth_test = true
	ear_marker.pixel_size = 0.004
	ear_marker.position = Vector3(0.0, 1.35, -0.45)
	ear_marker.visible = false
	add_child(ear_marker)
	var ring := TorusMesh.new()
	ring.inner_radius = 0.34
	ring.outer_radius = 0.5
	ring_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring_material.albedo_color = RING_WAITING
	ring_material.no_depth_test = true
	ring.material = ring_material
	nudge_ring.name = "NudgeRing"
	nudge_ring.mesh = ring
	nudge_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	nudge_ring.visible = false
	add_child(nudge_ring)
	if boar != null and boar.has_signal(&"grunted"):
		boar.connect(&"grunted", _on_boar_grunted)
		boar.connect(&"nudged", _on_boar_nudged)
	# Her litter's size comes from her seed, apart from her other choices.
	var litter_rng := RandomNumberGenerator.new()
	litter_rng.seed = rng.seed
	litter_size = litter_rng.randi_range(litter_min, litter_max)


## Her walks and her steering keep out of every place but her home.
func _avoids(place: Place) -> bool:
	return place != home


func _physics_process(delta: float) -> void:
	var from_boar := Vector3.ZERO
	var boar_distance := INF
	# How fast the boar comes towards her; negative when it goes away.
	var approach := 0.0
	var boar_speed := 0.0
	var attacking := false
	if boar != null:
		from_boar = _flat(global_position - boar.global_position)
		boar_distance = from_boar.length()
		boar_speed = _flat(boar.velocity).length()
		if boar_distance > 0.001:
			approach = _flat(boar.velocity).dot(from_boar / boar_distance)
		attacking = boar.has_method(&"is_attacking") and boar.is_attacking()
	boar_still_time = boar_still_time + delta if boar_speed < STILL_SPEED else 0.0
	_count_down(delta)
	if bonded:
		_raise_family(boar_speed, delta)
		match family_stage:
			Family.NESTING:
				_gather(delta)
			Family.WAITING:
				_rest_on_nest(delta)
			_:
				_walk_with_boar(from_boar, boar_distance, boar_speed, delta)
		_show_flick()
		_show_ring(delta)
		return
	var alarmed := boar_distance < alarm_distance and (approach > quick_boar_speed or attacking)
	# Rushing her in the courtship: running, or attacking, anywhere near her.
	if courtship_step > 0 and boar_distance < alarm_distance and (boar_speed > quick_boar_speed or attacking):
		_rush()
		alarmed = true
	# Any scare, before or during a courtship, switches the boar's run mode off,
	# so he walks again (owner decision, 2026-09-25: left on unawares, every
	# approach frightened her). A held RT still runs.
	if alarmed:
		_stop_his_run()
	# A boar that walks up to her, not one that runs or attacks, begins it, or
	# goes on with it from the step it had reached.
	if courtship_step == 0 and state == State.CALM and boar_distance < comfort_distance and not alarmed \
			and boar_speed <= quick_boar_speed and not attacking:
		_begin_courtship()

	# In the courtship she never takes fright from a walking boar: a scare
	# stops it first.
	var keeps_distance := not alarmed and (boar_distance > far_distance
			or (boar_distance > settle_distance and approach < following_speed))
	if state == State.CALM and courtship_step == 0 and (boar_distance < comfort_distance or alarmed):
		state = State.WARY
		kept_distance_for = 0.0
	elif state == State.WARY:
		kept_distance_for = kept_distance_for + delta if keeps_distance else 0.0
		if kept_distance_for >= settle_time:
			running = false
			_settle()
	if courtship_step > 0:
		_court(boar_distance, boar_speed, delta)

	var direction := Vector3.ZERO
	var speed := 0.0
	if courtship_step == 1 or courtship_step == 2:
		# Too near: she steps on ahead, at a run only when cornered, until he is
		# a little farther off than that.
		var near := step_ahead_distance + (STEP_AHEAD_MARGIN if stepping_ahead else 0.0)
		if boar_distance < near and not stepping_ahead:
			steer = Vector3.ZERO
		stepping_ahead = boar_distance < near
		running = stepping_ahead and boar_distance < run_distance
	if state == State.WARY:
		if alarmed or boar_distance < run_distance:
			running = true
		elif running and boar_distance > settle_distance and approach < quick_boar_speed and not attacking:
			running = false
		direction = _steer_away(from_boar, delta)
		speed = run_speed if running else walk_speed
		_play(&"Run" if running else &"Walk", speed)
	elif stepping_ahead and courtship_step == 1:
		# In step 1 she hurries on along her way on, at a run when he corners
		# her. A way on never leads nearer him when it is picked
		# (_start_lead_walk), but he may since have come round onto it: then
		# she picks a new one (review 015, finding 2: with him set on her
		# way, she ran straight at him). Only with none open does she turn
		# from him as she does when wary (at the edge, turning from him took
		# her back past him within 2.2 m in the courtship test's pocket, and
		# a cornered run from him within 2.5 m in the floor probe).
		direction = _calm_direction(delta)
		if direction != Vector3.ZERO and boar_distance > 0.001 and direction.dot(-from_boar / boar_distance) > 0.0:
			activity_time_left = 0.0
			direction = _calm_direction(delta)
			if direction.dot(-from_boar / boar_distance) > 0.0:
				direction = Vector3.ZERO
		if direction == Vector3.ZERO:
			direction = _steer_away(from_boar, delta)
		speed = run_speed if running else step_ahead_speed
		_play(&"Run" if running else &"Walk", speed)
	elif stepping_ahead:
		direction = _steer_away(from_boar, delta)
		speed = run_speed if running else step_ahead_speed
		_play(&"Run" if running else &"Walk", speed)
		# Once he is far enough off she leads on, on a new walk.
		activity_time_left = 0.0
	elif courtship_step >= 2:
		_play(&"Idle", 0.0)
	elif courtship_step == 1 and boar_still_time > wait_after:
		# He has stopped: she waits for him, where she is.
		_play(&"Idle", 0.0)
	else:
		direction = _calm_direction(delta)
		if activity == &"Walk":
			speed = lead_walk_speed if courtship_step == 1 else calm_walk_speed
		_play(activity, speed)
	_move(direction, speed, run_speed * 6.0, delta)
	_show_flick()
	_show_ring(delta)


## Back to her business after a scare.
func _settle() -> void:
	super()
	frightened = false
	stopped_his_run = false


# --- The courtship -------------------------------------------------------------

## Begins the courtship, or goes on with it from the step a scare or a lapse
## stopped it at, with that step's progress begun again.
func _begin_courtship() -> void:
	_set_step(maxi(resume_step, 1))
	courtship_resumed = resume_step > 0
	frightened = false
	stopped_his_run = false
	stepping_ahead = false
	activity_time_left = 0.0


## Each step's progress, and what stops it, once a physics frame.
func _court(boar_distance: float, boar_speed: float, delta: float) -> void:
	var beyond_band := boar_distance > follow_far_distance
	away_time = away_time + delta if beyond_band else 0.0
	step_time += delta
	following_well = false
	match courtship_step:
		1:
			# Following: he walks, not runs, within the band, while she leads
			# him on. Beyond it the progress drains; while he stands, or is
			# nearer than the band as she steps on ahead, it holds.
			if boar_distance >= follow_near_distance and not beyond_band \
					and boar_speed >= STILL_SPEED and boar_speed <= quick_boar_speed:
				following_well = true
				follow_progress += delta
			elif beyond_band:
				follow_progress = maxf(follow_progress - follow_drain_rate * delta, 0.0)
			lapse_time = lapse_time + delta if follow_progress <= 0.0 and beyond_band else 0.0
			if follow_progress >= follow_time:
				_set_step(2)
			elif lapse_time >= lose_interest_time:
				_stop_courtship()
		2:
			beat_clock += delta
			if beat_clock >= float(beats + 1) * beat_interval:
				beats += 1
				flick_time_left = FLICK_TIME
				ears_flicked.emit()
			# A beat that passed with no grunt near it, judged half a beat
			# after it, when no later grunt can be nearest to it, is a miss.
			if checked_beat < beats and beat_clock >= (float(beats) + 0.5) * beat_interval:
				checked_beat = beats
				if touched_beat != beats and grunted_beat != beats:
					_count_miss(&"silent")
			if away_time >= lose_interest_time:
				_stop_courtship()
		3:
			if away_time >= lose_interest_time:
				_stop_courtship()
		4:
			var holding: bool = boar.has_method(&"is_resting") and boar.is_resting()
			if holding and boar_speed < STILL_SPEED and nudge_fault() == &"":
				rest_progress += delta
			else:
				rest_progress = 0.0
			if rest_progress >= rest_time:
				_bond()
			elif away_time >= lose_interest_time:
				_stop_courtship()


## Where the rhythm is in step 2: seconds from the nearest beat, negative
## before it; INF before the first beat is half a beat off. The grunt is
## judged by it, and the panel's rhythm bar is drawn from it.
func beat_offset() -> float:
	var nearest := roundi(beat_clock / beat_interval)
	if nearest < 1:
		return INF
	return beat_clock - float(nearest) * beat_interval


func _on_boar_grunted() -> void:
	if bonded or courtship_step != 2 or _boar_distance() > follow_far_distance:
		return
	var nearest := roundi(beat_clock / beat_interval)
	var offset := beat_offset()
	# One grunt a beat counts: a second grunt nearest the same beat makes
	# that beat a miss, taking back its good grunt if it had one (owner
	# decision 5 of the follow-up, 2026-09-26: with misses forgiven, tapping
	# steadily two or three times a beat, never watching it, finished step
	# 2 from any phase).
	var second := nearest == touched_beat
	touched_beat = nearest
	if second:
		if grunted_beat == nearest:
			grunted_beat = -1
			good_grunts = maxi(good_grunts - 1, 0)
		_count_miss(&"twice")
	elif offset != INF and offset >= -beat_early and offset <= beat_late:
		grunted_beat = nearest
		good_grunts += 1
		misses_in_a_row = 0
		grunt_verdict = &"hit"
		grunt_verdict_time_left = 0.6
	else:
		_count_miss(&"miss")
	if good_grunts >= grunts_needed:
		_set_step(3)


## A miss, `how` it came (&"miss", off the beat; &"twice", a second grunt
## on one beat; &"silent", a beat with no grunt): forgiven, unless it is the third
## in a row, which starts the good grunts again from none, still in step 2.
func _count_miss(how: StringName) -> void:
	misses_in_a_row += 1
	grunt_verdict = how
	grunt_verdict_time_left = 0.9
	if misses_in_a_row >= misses_allowed:
		good_grunts = 0
		misses_in_a_row = 0
		grunt_verdict = &"again"
		grunt_verdict_time_left = 1.5


func _on_boar_nudged() -> void:
	if bonded or courtship_step != 3:
		return
	if nudge_fault() == &"":
		_set_step(4)
	else:
		nudge_missed_time_left = 1.5


## Why a nudge would not reach her flank now: &"" if it would; &"far" if his
## snout is out of reach of her flank; &"side" if he is at her head or her
## rump rather than beside her middle; &"facing" if he does not face her.
func nudge_fault() -> StringName:
	if boar == null:
		return &"far"
	var geometry := flank_geometry()
	if geometry.y > nudge_reach:
		return &"far"
	if absf(geometry.x) > FLANK_LENGTH:
		return &"side"
	if geometry.z < NUDGE_FACING:
		return &"facing"
	return &""


## Where the boar's snout is against her flank: x, how far along her body from
## her middle; y, how far from her flank; z, how straight he faces her (1
## straight at her).
func flank_geometry() -> Vector3:
	var her_forward := _flat(-global_basis.z).normalized()
	var her_side := _flat(global_basis.x).normalized()
	var boar_forward := _flat(-boar.global_basis.z).normalized()
	var middle := _flat(global_position)
	var snout := _flat(boar.global_position) + boar_forward * SNOUT_REACH
	var along := (snout - middle).dot(her_forward)
	var across := (snout - middle).dot(her_side)
	var flank := middle + her_side * (FLANK_WIDTH if across >= 0.0 else -FLANK_WIDTH) \
		+ her_forward * clampf(along, -FLANK_LENGTH, FLANK_LENGTH)
	var reach := snout.distance_to(flank) if absf(across) > FLANK_WIDTH else 0.0
	var to_her := middle - _flat(boar.global_position)
	var facing := boar_forward.dot(to_her.normalized()) if to_her.length() > 0.01 else 1.0
	return Vector3(along, reach, facing)


## A scare, or a boar that has left her: the courtship stops, keeping the
## step it had reached, and she goes back to her business; walking up to her
## again goes on from that step (owner decision, 2026-09-25: losing the whole
## courtship to one mistake made it feel impossible).
func _stop_courtship() -> void:
	resume_step = courtship_step
	_set_step(0)


func _rush() -> void:
	_stop_courtship()
	frightened = true


## Switches the boar's run mode off, and notes that a scare did.
func _stop_his_run() -> void:
	if boar != null and boar.has_method(&"stop_running") and boar.stop_running():
		stopped_his_run = true


func _bond() -> void:
	_set_step(0)
	resume_step = 0
	bonded = true
	state = State.CALM
	running = false
	boar_still_for = 0.0
	family_stage = Family.COUPLE
	home_stand = 0.0
	bonded_with_boar.emit()


func _set_step(step: int) -> void:
	courtship_step = step
	follow_progress = 0.0
	lapse_time = 0.0
	beat_clock = 0.0
	beats = 0
	grunted_beat = 0
	checked_beat = 0
	touched_beat = -1
	good_grunts = 0
	misses_in_a_row = 0
	away_time = 0.0
	step_time = 0.0
	rest_progress = 0.0
	following_well = false
	stepping_ahead = false
	courtship_resumed = false
	grunt_verdict = &""
	grunt_verdict_time_left = 0.0
	nudge_missed_time_left = 0.0


## A walk on in the courtship's first step, 4–8 m (1–8 m in the last pass),
## out of the other places, inside the wood and with nothing in the way; the
## first of these passes that finds one. "Clear of him" is her comfort
## distance, or where he is now when he is nearer, as he may be in step 1:
## 0. ahead of her, away from the boar, ending farther from him than she is,
##    so she leads him on; within her home range, or nearer home away from it;
## 1. any way that ends no nearer him, with the same home rule;
## 2. the same, going no more than DETOUR_REACH farther from home (the
##    owner's play, 2026-09-25: far from home with the boar between her and
##    it, she stood still for good and the step's bar never filled);
## 3. along the edge of the wood, or back past him: any way that stays
##    clear of him and ends at least EDGE_CLEAR beyond that, going no more
##    than DETOUR_REACH farther from home (review 009, round 01: near the
##    edge with the boar on her inward side, every way that kept its
##    distance from him led out of the wood);
## 4. the same with no home rule, through the places' clear ground if need
##    be, as a sweep round her rather than a random pick, down to 1 m and
##    ending as far out as edge_radius, or a little beyond it when she
##    stands there (_sweep_lead_walk), so that she always walks on while any
##    way is open (review 012, finding 3: at the edge, just inside
##    roam_radius, with the boar 5.7 m off on one side and a trunk 1–2 m off
##    on the other, every way on ended beyond roam_radius, came within her
##    comfort distance of him or met the trunk, and she stood still for
##    good). A random pick with no home rule came before the sweep once; no
##    check saw it (review 009, round 02, finding 1), and with the sweep in
##    place the gate stayed green without it, so it is gone.
func _start_lead_walk() -> bool:
	var from := _flat(global_position)
	var at := _flat(boar.global_position) if boar != null else from + _flat(global_basis.z)
	var away := (from - at).normalized() if from.distance_to(at) > 0.01 else _flat(-global_basis.z).normalized()
	var centre := _flat(home.global_position) if home != null else from
	var at_home := _at_home()
	var clear := minf(comfort_distance, from.distance_to(at))
	for pass_index in range(4):
		for attempt in range(24 if pass_index >= 3 else 16):
			var spread := 1.2 if pass_index == 0 else PI
			var spot := from + away.rotated(Vector3.UP, rng.randf_range(-spread, spread)) * rng.randf_range(4.0, 8.0)
			if pass_index == 2 or pass_index == 3:
				if spot.distance_to(centre) > maxf(home_range, from.distance_to(centre) + DETOUR_REACH):
					continue
			elif pass_index <= 1 and at_home and spot.distance_to(centre) > home_range:
				continue
			elif pass_index <= 1 and not at_home and spot.distance_to(centre) > from.distance_to(centre):
				continue
			var closest := Geometry3D.get_closest_point_to_segment(at, from, spot).distance_to(at)
			if pass_index <= 2:
				var lead := 1.0 if pass_index == 0 else -0.5
				if spot.distance_to(at) < from.distance_to(at) + lead:
					continue
				# Nor does the way pass nearer him than she is, or than her comfort distance.
				if closest < minf(from.distance_to(at), comfort_distance + 1.0) - 0.01:
					continue
			elif closest < clear - 0.01 or spot.distance_to(at) < clear + EDGE_CLEAR:
				continue
			if spot.length() > roam_radius or _crosses_place(from, spot, true) or _blocked(spot - from):
				continue
			_walk_to(spot, lead_walk_speed)
			return true
	return _sweep_lead_walk(from, at, away, clear)


## The last pass of _start_lead_walk: every 1° round her, starting straight
## away from the boar and turning either way, long walks before short ones;
## the first way that stays clear of him, ends at least EDGE_CLEAR beyond
## that, no farther out than edge_radius (or than she stands,
## beyond it), with nothing in the way. Failing that, at the edge_radius
## itself, where every way along the edge ends a little farther out, the same
## again ending as far out as EDGE_SLACK beyond it (review 013, finding 1: at
## 45 m, with the boar 5.7 m off on her inward side and trunks on both sides,
## only the way along the edge was open, and it ended at 45.9 m). Round 02 of
## that review found ways 1–4° wide and 1 m long that a coarser sweep missed.
func _sweep_lead_walk(from: Vector3, at: Vector3, away: Vector3, clear: float) -> bool:
	# How far she can walk each way before she meets something, by bearing;
	# each bearing is cast once, the first time a length needs it.
	var free_by_turn := {}
	var standing_out := maxf(edge_radius, from.length())
	if _sweep_round(from, at, away, clear, standing_out, free_by_turn):
		return true
	var slack_out := maxf(edge_radius + EDGE_SLACK, from.length())
	return slack_out > standing_out and _sweep_round(from, at, away, clear, slack_out, free_by_turn)


func _sweep_round(from: Vector3, at: Vector3, away: Vector3, clear: float, farthest_out: float, free_by_turn: Dictionary) -> bool:
	for length in SWEEP_LENGTHS:
		for turn in range(181):
			for side in [1, -1]:
				if side < 0 and (turn == 0 or turn == 180):
					continue
				var way := away.rotated(Vector3.UP, deg_to_rad(float(side * turn)))
				var spot: Vector3 = from + way * length
				if spot.length() > farthest_out:
					continue
				var closest := Geometry3D.get_closest_point_to_segment(at, from, spot).distance_to(at)
				if closest < clear - 0.01 or spot.distance_to(at) < clear + EDGE_CLEAR:
					continue
				var key: int = side * turn
				if not free_by_turn.has(key):
					free_by_turn[key] = _clearance(way * SWEEP_LENGTHS[0]) * SWEEP_LENGTHS[0]
				if free_by_turn[key] < length:
					continue
				_walk_to(spot, lead_walk_speed)
				swept_walks += 1
				return true
	return false


func _pause(seconds: float) -> void:
	activity = &"Idle"
	activity_time_left = seconds


func _count_down(delta: float) -> void:
	flick_time_left = maxf(flick_time_left - delta, 0.0)
	grunt_verdict_time_left = maxf(grunt_verdict_time_left - delta, 0.0)
	nudge_missed_time_left = maxf(nudge_missed_time_left - delta, 0.0)


## Her ear flick: a twitch of her head and the mark over it.
func _show_flick() -> void:
	var flicking := flick_time_left > 0.0
	head_gesture.roll = FLICK_ROLL * sin(PI * (1.0 - flick_time_left / FLICK_TIME)) if flicking else 0.0
	ear_marker.visible = flicking


## In steps 3 and 4, the ring on the ground where the boar stands to nudge
## her: square to her flank on his side of her, or on the other side when a
## trunk or stone stands where it would be; green once a nudge would reach.
func _show_ring(delta: float) -> void:
	var showing := not bonded and (courtship_step == 3 or courtship_step == 4) and boar != null
	nudge_ring.visible = showing
	if not showing:
		ring_check_left = 0.0
		return
	ring_check_left -= delta
	if ring_check_left <= 0.0:
		ring_check_left = RING_SIDE_CHECK
		var his_side := signf(_flat(boar.global_position - global_position).dot(_flat(global_basis.x)))
		if his_side == 0.0:
			his_side = ring_side
		ring_side = his_side if _ring_open(his_side) or not _ring_open(-his_side) else -his_side
	nudge_ring.position = Vector3(ring_side * RING_OUT, RING_HEIGHT, 0.0)
	ring_material.albedo_color = RING_READY if nudge_fault() == &"" else RING_WAITING


## True if the boar fits on the ring's spot on that side of her, facing her,
## with nothing between it and her flank: his body reaches RING_BODY behind
## the ring.
func _ring_open(side: float) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	var probe := SphereShape3D.new()
	probe.radius = 0.55
	query.shape = probe
	query.collision_mask = 1
	query.exclude = [get_rid()]
	var out := _flat(global_basis.x).normalized() * side
	query.transform = Transform3D(Basis(), global_position + Vector3.UP * 0.8 + out * 0.6)
	query.motion = out * (RING_OUT + RING_BODY - 0.6)
	return get_world_3d().direct_space_state.cast_motion(query)[0] >= 1.0


func _boar_distance() -> float:
	return _flat(global_position - boar.global_position).length() if boar != null else INF


# --- The couple ----------------------------------------------------------------

## Beside and a little behind him while he moves, stepping out of his way when
## he comes towards her; once he has stood still a while, about him, within
## wander_range. She keeps up at a walk or, falling behind, at a run.
func _walk_with_boar(from_boar: Vector3, boar_distance: float, boar_speed: float, delta: float) -> void:
	state = State.CALM
	running = false
	var moving := boar_speed > 0.3
	boar_still_for = 0.0 if moving else boar_still_for + delta
	# His way is where he moves; turning, he may still face where he was.
	var boar_forward := _flat(boar.velocity).normalized() if moving else _flat(-boar.global_basis.z).normalized()
	var boar_right := boar_forward.cross(Vector3.UP)
	var ahead := from_boar.dot(boar_forward)
	var aside := from_boar.dot(boar_right)
	if absf(aside) > 0.3:
		companion_side = signf(aside)
	var direction := Vector3.ZERO
	var speed := 0.0
	if boar_still_for < wander_after or boar_distance > wander_range:
		var to_spot := _flat(boar.global_position) - boar_forward * companion_behind \
			+ boar_right * companion_side * companion_aside - _flat(global_position)
		var in_his_way := moving and ahead > -0.5 and ahead < 6.0 and absf(aside) < AWAY_FROM_HIS_WAY
		if in_his_way:
			# Ahead of him and near his way, as when he turns back towards her:
			# straight out to her side first, then round to behind him; at a
			# run when he is close, and turning at once.
			to_spot = boar_right * companion_side * (AWAY_FROM_HIS_WAY + 0.4 - absf(aside))
			if not giving_way:
				steer_time = 0.0
		giving_way = in_his_way
		var gap := to_spot.length()
		if gap > 0.3:
			speed = run_speed if gap > 6.0 or boar_speed > quick_boar_speed or (in_his_way and ahead < 3.5) else walk_speed
			if not in_his_way:
				speed = minf(speed, maxf(gap * 2.0, boar_speed))
			direction = _steer_towards(to_spot, delta)
		# When he stops she stands a moment before wandering.
		_pause(0.6)
	else:
		direction = _calm_direction(delta)
		speed = calm_walk_speed if activity == &"Walk" else 0.0
	if speed > walk_speed + 0.1:
		_play(&"Run", speed)
	elif speed > 0.2:
		_play(&"Walk", speed)
	else:
		_play(&"Idle", 0.0)
	_move(direction, speed, run_speed * 6.0, delta)


## A short walk to a spot near the standing boar, out of his way. Before the
## nest, with him home at the Wallow, the spot is inside it too, HOME_MARGIN
## within home_reach, so the nest does not wait on her wandering back in
## (review 011, finding 3: with him 6.4-7.2 m from its middle, her walks
## often ended beyond 8 m, and the nest took up to 30 s to begin). If no such
## spot is open from where she stands, any spot near him will do, as before.
func _start_wander_near_boar() -> bool:
	var at := _flat(boar.global_position)
	var middle := _flat(home.global_position) if home != null else at
	if family_stage == Family.COUPLE and home != null and at.distance_to(middle) <= home_reach \
			and _wander_near_boar(24, middle, home_reach - HOME_MARGIN):
		return true
	return _wander_near_boar(12, middle, INF)


## Before the nest: he is home at the Wallow and she is not yet well inside it.
func _coming_home() -> bool:
	if family_stage != Family.COUPLE or home == null or boar == null:
		return false
	var middle := _flat(home.global_position)
	return _flat(boar.global_position).distance_to(middle) <= home_reach \
		and _flat(global_position).distance_to(middle) > home_reach - HOME_MARGIN


## Up to `attempts` tries at a walk to a spot 2.5 m to wander_range - 1 m from
## the boar, with nothing in the way, not in front of him, and no farther than
## `within` from `middle`.
func _wander_near_boar(attempts: int, middle: Vector3, within: float) -> bool:
	var from := _flat(global_position)
	var at := _flat(boar.global_position)
	var boar_forward := _flat(-boar.global_basis.z).normalized()
	for attempt in range(attempts):
		var angle := rng.randf_range(0.0, TAU)
		var spot := at + Vector3(cos(angle), 0.0, sin(angle)) * rng.randf_range(2.5, wander_range - 1.0)
		if spot.distance_to(from) < 1.5 or spot.length() > roam_radius or spot.distance_to(middle) > within or _blocked(spot - from):
			continue
		# Not in front of him, where he would walk into her.
		var in_front := (spot - at).dot(boar_forward)
		if in_front > 0.0 and absf((spot - at).dot(boar_forward.cross(Vector3.UP))) < 1.5:
			continue
		_walk_to(spot, calm_walk_speed)
		return true
	return false


# --- The family --------------------------------------------------------------

## From one stage to the next: home to the Wallow, the nest built, the wait
## over.
func _raise_family(boar_speed: float, delta: float) -> void:
	match family_stage:
		Family.COUPLE:
			if at_home() and boar_speed < STANDING_SPEED:
				home_stand += delta
			else:
				home_stand = 0.0
			if home_stand >= home_stand_time:
				_begin_nest()
		Family.NESTING:
			if gather_progress >= gather_time:
				family_stage = Family.WAITING
				nest.set_progress(1.0)
				steer = Vector3.ZERO
		Family.WAITING:
			if boar_near_nest():
				wait_progress += delta
			if wait_progress >= wait_time:
				_give_birth()


## True while both are home: within home_reach of the Wallow's middle.
func at_home() -> bool:
	if nest == null or home == null or boar == null:
		return false
	var middle := _flat(home.global_position)
	return _flat(global_position).distance_to(middle) <= home_reach \
		and _flat(boar.global_position).distance_to(middle) <= home_reach


## True while the boar is near enough the nest for the wait to count.
func boar_near_nest() -> bool:
	return boar_from_nest() <= wait_near


## How far the boar is from the nest, or from the Wallow's middle before
## there is one.
func boar_from_nest() -> float:
	if boar == null or (nest == null and home == null):
		return INF
	var spot := nest.global_position if nest != null else home.global_position
	return _flat(boar.global_position - spot).length()


func _begin_nest() -> void:
	family_stage = Family.NESTING
	gather_progress = 0.0
	wait_progress = 0.0
	steer = Vector3.ZERO
	var from_nest := _flat(global_position - nest.global_position)
	gather_angle = atan2(from_nest.z, from_nest.x)
	_walk_to(_gather_spot(), calm_walk_speed)
	nest.set_progress(0.0)
	nest_begun.emit()


## Where she walks next round the nest.
func _gather_spot() -> Vector3:
	return _flat(nest.global_position) + Vector3(cos(gather_angle), 0.0, sin(gather_angle)) * gather_loop


## Short loops about the nest: she walks to the next stop round it, pauses to
## gather, and walks on; each second near it builds the nest. From farther
## off she first walks there briskly.
func _gather(delta: float) -> void:
	var near := _flat(global_position - nest.global_position).length() <= GATHER_NEAR
	if near:
		gather_progress += delta
		nest.set_progress(gather_progress / gather_time)
	activity_time_left -= delta
	var direction := Vector3.ZERO
	var speed := 0.0
	if activity == &"Walk":
		var offset := _flat(target - global_position)
		if offset.length() < 0.3 or activity_time_left <= 0.0 or stuck_time > 0.6:
			_pause(gather_pause)
		elif near:
			direction = offset.normalized()
			speed = calm_walk_speed
		else:
			direction = _steer_towards(offset, delta)
			speed = walk_speed
	elif activity_time_left <= 0.0:
		gather_angle += GATHER_STEP
		_walk_to(_gather_spot(), calm_walk_speed)
	_play(&"Walk" if speed > 0.0 else &"Idle", speed)
	_move(direction, speed, run_speed * 6.0, delta)


## On the nest, resting on `Idle`; she does not follow him.
func _rest_on_nest(delta: float) -> void:
	var offset := _flat(nest.global_position - global_position)
	var direction := Vector3.ZERO
	var speed := 0.0
	if offset.length() > ON_NEST:
		direction = offset.normalized()
		speed = minf(calm_walk_speed, offset.length() * 2.0)
	_play(&"Walk" if speed > 0.2 else &"Idle", speed)
	_move(direction, speed, run_speed * 6.0, delta)


func _give_birth() -> void:
	family_stage = Family.FAMILY
	boar_still_for = 0.0
	steer = Vector3.ZERO
	_pause(0.6)
	piglets_born.emit(litter_size)


# --- Calm ----------------------------------------------------------------------

## Stands a while, and after one or two of those walks somewhere new; away from
## home she sets off back after one.
func _next_activity() -> void:
	if bonded:
		# Before the nest, with him home and her not, she comes in at once
		# rather than standing a while first (review 011, finding 3). Having
		# stood once, she wanders next: five stands in a row, 21 s, left her
		# still beside a standing boar on the courtship test's seed 42.
		if activity != &"Walk" and (_coming_home() or stationary_in_a_row >= 1 or rng.randf() < 0.6) and _start_wander_near_boar():
			return
		_start_stationary(&"Idle")
		return
	if courtship_step == 1:
		if not _start_lead_walk():
			_pause(LEAD_PAUSE)
		return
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
