extends SceneTree
## Plays the courtship through real input: the boar walks and runs by the
## movement action with the camera behind it, as a player steers it, and
## grunts, nudges, rests, runs and attacks by key events. It checks that each
## step completes as described and the four make the couple, with the card;
## that each step's failure works, and that a scare keeps the step reached;
## that holding keys, mashing them, tapping without watching the beat — every
## 0.4–0.9 s, or at random 0.5–1.0 s apart — and standing still never finish
## it (tapping at about once a beat, steadily every 1.05–1.35 s or
## unsteadily 0.8–1.6 s apart, drifts through the window and can land four beats: the owner accepted that, as
## close to keeping the rhythm, and the test does not claim it); that the
## panel names the right step and keys at every stage, and in step 2 shows the
## beat on its rhythm bar; that the boar's gestures are head movements, never
## the attack clips; that as a couple she walks with the boar through the
## wood; and that a first-time player who knows only what the screen shows —
## the panel's text, its rhythm bar, the ring on the ground and where the sow
## is — courts her to the couple from several starts.
##
##   godot --headless --path . --fixed-fps 60 --script res://tools/test_courtship.gd
##
## `-- --seed=N` runs it on another seed. Without --headless, `-- --shots=<dir>`
## saves the panel at every stage: the wood, the debug keys, the sow in sight,
## while she is wary, each step with its instructions, the rhythm bar between
## beats and on the beat, after a rush, the card, and the couple walking.

const MAIN_SCENE := "res://scenes/main.tscn"
const SEED := 5105
## The contract's numbers ("F-3, second slice, follow-up — The courtship made
## playable" in ROADMAP.md, as built), and the first slice's: the test holds
## its own copies, so a sow that drifts from them fails.
const COMFORT := 5.0
## Step 1: the bar fills while he walks this near to this far from her, for
## FOLLOW_TIME in all; nearer than STEP_AHEAD she steps on ahead of him.
const FOLLOW_NEAR := 3.0
const FOLLOW_FAR := 12.0
const FOLLOW_TIME := 15.0
const STEP_AHEAD := 3.5
## With the bar empty and him beyond the band this long, she loses interest.
const LOSE_INTEREST := 5.0
## Step 2: the beat, and the window either side of it.
const BEAT := 1.2
const WINDOW := 0.25
const GRUNTS := 4
## Misses in a row that start the good grunts again (owner decision 6: one
## miss is forgiven).
const MISSES := 2
const NUDGE_REACH := 1.5
const REST_TIME := 3.0
const FLOOR := 2.5
const ALARM := 9.0
## His walk: after a rush has switched run mode off he is never faster.
const WALK := 2.2
const WOOD_RADIUS := 47.0
const BOND_CARD := "She walks with you now."
## How far off a timing may be: the boar's key reaches the game a frame or two
## after the test sends it.
const TIME_SLACK := 0.5
## How far off her reaction may be: the boar closes up to 0.07 m a frame.
const REACTION_SLACK := 0.5
## She leads at a walk; faster than this she steps on ahead.
const LEAD_FAST := 2.0
## The test's own measure of "beside her flank": the boar's snout is about
## 0.9 m ahead of its centre, her flank 0.4 m out from hers, and beside her
## middle is within 0.5 m either way along her body.
const SNOUT := 0.9
const FLANK := 0.4
const MIDDLE := 0.5
## Head movements, against where the Idle clip holds the head at the same
## moment of the clip (the clip alone lowers the snout to graze and raises it
## again, 26 cm to 53 cm up): a grunt must tip the head down by HEAD_TIP, a
## rest tip it up by HEAD_TIP, and a nudge push the snout forward HEAD_PUSH.
## The tilt is the way from the neck's joint to the snout.
const HEAD_TIP := 0.2
const HEAD_PUSH := 0.04
## The point watched: the snout, 20 cm ahead of the head's joint in the rest
## pose (the skeleton is in centimetres, and its forward is +Y), carried with
## the head bone as it turns.
const SNOUT_AHEAD := Vector3(0.0, 20.0, 0.0)
## The Idle clip is learnt in this many slices of its length.
const IDLE_SLICES := 140
## As a couple she stays within this of the walking boar, "a few metres"; and
## within WANDER_NEAR once he has stood still a few seconds.
const FEW_METRES := 7.0
const WANDER_NEAR := 7.0
const COUPLE_WALK := 60.0
## She may be in his way, within 1 m ahead of his snout the way he walks, for
## no longer than this at a time: when he walks straight at her, as from
## resting his head on her or turning back on himself, she steps aside.
const GIVE_WAY_FRAMES := 15
## After the walk about the wood he walks out and back on himself this many
## times, 3 s each way, so that each time he turns he walks at her.
const TURN_BACKS := 4
## His way about the wood as a couple: out of the Wallow, across the clearing,
## down the trail, back up it towards her, and round the clearing's edge.
const ROUTE: Array[Vector3] = [
	Vector3(-12.0, 0.0, 6.0), Vector3(0.0, 0.0, -6.0), Vector3(0.0, 0.0, -24.0),
	Vector3(0.0, 0.0, -8.0), Vector3(14.0, 0.0, 8.0), Vector3(4.0, 0.0, 18.0),
	Vector3(-14.0, 0.0, 16.0), Vector3(-6.0, 0.0, 0.0),
]
## Near the edge of the wood with the boar coming from inside it (review 009,
## round 01): 39 m from the centre, on bearings where she once stood still
## for good in step 1, the boar 12 m inward.
const EDGE_BEARINGS: Array[float] = [45.0, 247.5, 337.5, 90.0]
const EDGE_OUT := 39.0
## Pockets at the edge, where she once stood still for good on every seed,
## each with the boar 5.7 m off: her spot, his, and whether only the sweep's
## second round, which alone ends a walk farther out than she stands beyond
## 45 m, can take her on.
## - Review 012, finding 3: 42.9 m out, just inside her roam radius, a trunk
##   1–2 m off on one side and the boar almost due west on the other; every
##   random pick of a way on failed.
## - Review 013, finding 1: 45.0 m out, the boar on her inward side, trunks
##   on both sides; only the way along the edge was open.
const EDGE_POCKETS: Array[Array] = [
	[Vector3(31.4, 0.0, -29.2), Vector3(25.8, 0.0, -28.2), false],
	[Vector3(-39.0, 0.0, 22.5), Vector3(-35.0, 0.0, 18.5), true],
]
## Spots against a trunk at the edge where the only ways on are narrow or
## short (review 013, round 02, finding 1), as the census placed them: a
## bearing, a distance from the centre, the boar 5.7 m off at a bearing from
## her, and what only the sweep's grain opens there. Set there and left to
## the physics, she was pushed about by the trunk differently on each seed,
## so the test sets her there with no physics step and picks one walk, as
## the census did.
const SWEEP_SPOTS: Array[Array] = [
	[20.0, 45.5, 225.0, "a way 1 m long"],
	[180.0, 46.5, 45.0, "a way less than 5° wide"],
]
## How far out from her middle the trunk stands in the ring's check.
const TRUNK_OUT := 2.82
## Steady tapping in step 2: a tap every so many seconds, from so many
## seconds after a flick.
const TAP_RATES: Array[float] = [0.4, 0.5, 0.6, 0.7, 0.8, 0.9]
## Irregular tapping: this many trials of taps at random 0.5–1.0 s apart,
## each from its own fixed seed.
const IRREGULAR_TRIALS := 6
const TAP_PHASES: Array[float] = [0.0, 0.2, 0.4, 0.6, 0.8, 1.0]
## Where the boar is set on her way on in step 1.
const ON_HER_WAY_SPOTS: Array[Vector3] = [
	Vector3(-28.0, 0.0, 10.0), Vector3(-10.0, 0.0, 0.0), Vector3(10.0, 0.0, -15.0),
	Vector3(-20.0, 0.0, -25.0), Vector3(20.0, 0.0, 20.0), Vector3(0.0, 0.0, 30.0),
	Vector3(-35.0, 0.0, 5.0),
]
## The one spot of the census where no way on is open (review 013, round 04,
## finding 4): 46 m out, the boar 5.7 m off at 45° from her inward side.
const NO_WAY := Vector3(-46.0, 0.0, 0.0)
const NO_WAY_BOAR_BEARING := -45.0
## The first-time player's starts: where she is, and where the boar begins —
## beside the Wallow, 19 m off; near the east edge; at the census's one spot
## with no way on; and near the south edge.
const FIRST_STARTS: Array[Array] = [
	[Vector3.INF, Vector3(18.0, 0.0, 6.0)],
	[Vector3(38.0, 0.0, 0.0), Vector3(24.0, 0.0, 0.0)],
	[NO_WAY, Vector3.INF],
	[Vector3(0.0, 0.0, -38.0), Vector3(0.0, 0.0, -22.0)],
]
## A first-time player courts her to the couple within this, from each start:
## about twice the slowest seen, 47 s (review 015, round 02: at 300 s, a
## player that took 153 s to reach her flank on seed 17 passed).
const FIRST_LIMIT := 90.0
## The first-time player answers the GRUNT flash this many frames after it
## lights: 0.3 s and 0.4 s, as a person does, a simple reaction to a light
## taking about 0.2–0.25 s before a screen and a keyboard add theirs. It
## courts her from every start at each (review 015, finding 1: it answered
## in 0.117 s, and at 0.35 s it could not finish step 2 from any start).
const REACTIONS: Array[int] = [18, 24]

var world: Node3D
var boar: CharacterBody3D
var sow: Sow
var fox: Fox
var panel: InstructionPanel
var card: Label
var skeleton: Skeleton3D
var head_bone := -1
var neck_bone := -1
var snout_in_head := Vector3.ZERO
var failures := 0
var shots_dir := ""
var run_seed := SEED

## Driving: whether forward is held, and the sidestep round a tree.
var moving := false
var stuck_frame := 0
var stuck_check := Vector3.ZERO
var sidestep_frames := 0
var sidestep_sign := 1.0
## When the test's boar is held up again and again, it sidesteps farther out
## and for longer, and it tries the other way each time.
var stuck_count := 0
## Following: the time the boar walked within the band, by the test's own
## measure, since the follow began, and the time out of it.
var band_time := 0.0
var out_time := 0.0
## Each physics frame: how long the boar has stood still, and, from the frame
## before, the step, the bar, how long he had stood, and how far off he was.
var stood := 0.0
var last_step := 0
var last_bar := 0.0
var last_stood := 0.0
var last_distance := 0.0
## Frames in step 1 in which the bar rose with him stood still, outside the
## band, or running, and in which it fell with him inside the band.
var rose_standing := 0
var rose_outside := 0
var rose_running := 0
var fell_in_band := 0
## Frames she was wary in the courtship's first two steps: a walking boar
## never frightens her there; a scare stops the courtship first.
var wary_in_court := 0
## The longest she has stood still in step 1, calm, with the boar walking in
## the band, and where; she should always lead him on.
var still_leading := 0.0
var longest_still := 0.0
var still_at := Vector3.ZERO
## She may pause this long in step 1 when no way on is open.
const LEAD_STILL := 2.0
## Over the whole test: the nearest the boar came while she was in the
## courtship's first two steps, the nearest in steps 3 and 4, how far she
## went from the centre, and frames an attack clip played with no attack key
## pressed in the second before.
var nearest_early := INF
var nearest_early_at := ""
var nearest_late := INF
var farthest_out := 0.0
## The widest the panel has been, and the text it held then: it must fit
## the screen.
var widest_panel := 0.0
var widest_text := ""
var stray_attacks := 0
var attack_pressed_frame := -1000
var frame_count := 0
## The frame the flick lamp last lit, by the test's count, and the beat the
## test last aimed a grunt at.
var flick_frame := -1
var flick_was := false
var aimed_beat := -1000
## The boar's head after each skeleton update, in the boar's own frame: its
## tilt, in radians above level, and how far forward the snout is.
var head_tilt := 0.0
var head_forward := 0.0
## The head in the Idle clip, slice by slice, learnt with the boar standing and
## no gesture; and the head against it now: how much more tipped up, and how
## much farther forward (0 until the slice is learnt).
var learning_idle := false
var idle_tilt := PackedFloat32Array()
var idle_forward := PackedFloat32Array()
var idle_learnt := PackedByteArray()
var head_tip := 0.0
var head_push := 0.0
## The first-time player's keys held down, and its GRUNT flash watch.
var held_keys := {}
var first_flash_was := false
var first_press_in := -1
var first_reaction := 18


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots_dir = arg.trim_prefix("--shots=")
		# Another seed, to check the test does not hang on one run's paths.
		if arg.begins_with("--seed="):
			run_seed = int(arg.trim_prefix("--seed="))
	world = load(MAIN_SCENE).instantiate()
	sow = world.get_node("Sow")
	sow.rng_seed = run_seed
	fox = world.get_node("Fox")
	fox.rng_seed = run_seed
	root.add_child(world)
	boar = world.get_node("Boar")
	panel = world.get_node("Interface/HintPanel")
	card = world.get_node("Interface/PlaceCard")
	var skeletons := boar.get_node("BoarVisual").find_children("*", "Skeleton3D", true, false)
	skeleton = skeletons[0]
	head_bone = skeleton.find_bone("Head")
	neck_bone = skeleton.find_bone("Neck")
	snout_in_head = skeleton.get_bone_global_rest(head_bone).basis.inverse() * SNOUT_AHEAD
	skeleton.skeleton_updated.connect(_note_head)
	physics_frame.connect(_watch)
	_run.call_deferred()


func _run() -> void:
	await _physics_frames(30)
	await _exploring_and_sight()
	await _running_up_is_no_courtship()
	await _approaching_again()
	await _step_one()
	await _step_two()
	await _step_three()
	await _step_four()
	await _the_bond()
	await _as_a_couple()
	await _edge_courtships()
	for pocket in EDGE_POCKETS:
		await _edge_pocket(pocket[0], pocket[1], pocket[2])
	await _sweep_grain()
	await _ring_beside_a_trunk()
	await _no_way_on()
	await _boar_on_her_way()
	for reaction in REACTIONS:
		for index in range(FIRST_STARTS.size()):
			await _first_time_player(index, reaction)
	_check(longest_still <= LEAD_STILL,
		"in step 1 she always leads him on: with him walking in the band she never stands still longer than %.0f s (longest %.1f s, at (%.0f, %.0f), %.0f m from the Wallow)"
			% [LEAD_STILL, longest_still, still_at.x, still_at.z, _flat(still_at - sow.home.global_position).length()])
	_check(wary_in_court == 0,
		"in the courtship's first two steps a walking boar never frightens her: a scare stops the courtship first (%d frames wary in step 1 or 2)" % wary_in_court)
	_check(nearest_early >= FLOOR,
		"in the courtship's first two steps she keeps the first slice's floor: the boar never within %.1f m (nearest %.1f m, %s)" % [FLOOR, nearest_early, nearest_early_at])
	_check(nearest_late < FLOOR,
		"in steps 3 and 4 she lets him touch her: the boar within %.1f m (nearest %.1f m)" % [FLOOR, nearest_late])
	_check(rose_standing == 0 and rose_outside == 0 and rose_running == 0,
		"in step 1 the bar fills only while he walks within %.0f–%.0f m of her: it never rose with him stood still (%d frames), outside the band (%d) or running (%d)"
			% [FOLLOW_NEAR, FOLLOW_FAR, rose_standing, rose_outside, rose_running])
	_check(fell_in_band == 0,
		"in step 1 the bar drains only beyond %.0f m: standing, or near her as she steps on ahead, it holds (%d frames it fell within the band)" % [FOLLOW_FAR, fell_in_band])
	_check(stray_attacks == 0,
		"grunting, nudging and resting never play an attack clip (%d frames of one with no attack key pressed)" % stray_attacks)
	# Headless, no font is drawn and every line measures nothing: only a
	# windowed run (the frames run) measures the panel.
	var screen := root.get_visible_rect().size.x
	var designed := panel.offset_right - panel.offset_left
	if DisplayServer.get_name() == "headless":
		print("  (the panel's width is measured only in a windowed run)")
	else:
		_check(widest_panel <= designed + 0.5,
			"the panel keeps its width of %.0f px on the %.0f px screen, every line fitting: at its widest %.0f px (%s)"
				% [designed, screen, widest_panel, widest_text.replace("
", " / ")])
	_check(farthest_out < WOOD_RADIUS,
		"over the whole test she stays in the wood (farthest %.1f m from the centre)" % farthest_out)

	if failures == 0:
		print("test_courtship: PASS")
		quit(0)
	else:
		print("test_courtship: %d failure(s)" % failures)
		quit(1)


# --- The panel before the courtship -------------------------------------------

## Far from her the panel is about exploring; F1 held shows the debug keys;
## near her it is about her; away again, it is about exploring again.
func _exploring_and_sight() -> void:
	_teleport_boar(sow.global_position + Vector3(40.0, 0.0, -10.0))
	await _physics_frames(5)
	_says("far from the sow, the panel is about exploring", ["Explore the wood", "WASD / left stick", "camera", "free look", "zoom", "F1"])
	await _shot("panel_explore")
	_key(KEY_F1, true)
	await _physics_frames(3)
	_says("with F1 held, the panel lists the debug animation keys", ["Debug animation keys", "1 Idle", "3 Run", "4 / Shift+4", "9 stun", "Pad: RT run"])
	await _shot("panel_debug_keys")
	_key(KEY_F1, false)
	await _physics_frames(3)
	_says("with F1 let go, it is about exploring again", ["Explore the wood", "WASD / left stick"])
	_teleport_boar(sow.global_position + _flat(Vector3(18.0, 0.0, -6.0)))
	await _physics_frames(5)
	_says("with the sow in sight and not yet courted, the panel says to walk, not run, and get close", ["A sow", "Walk, don't run", "within about 5 m", "the courtship begins", "WASD / left stick", "Space / let go of RT"])
	await _shot("panel_sow_in_sight")
	_teleport_boar(sow.global_position + Vector3(40.0, 0.0, -10.0))
	await _physics_frames(5)
	_says("with the sow out of sight again, the panel is back to exploring", ["Explore the wood"])


## Running up to her, even from where a walk would begin the courtship, makes
## her run and courts nothing. It is the owner's play (2026-09-25): run mode
## on (key 3), at her from 12 m with no courtship under way. The scare
## switches run mode off (owner decision 3 of the slice: any scare), so,
## forward still held, he walks after her, and the panel says he walks again
## and no longer that he is running. Run mode is seen as it was the frame
## before she took fright.
func _running_up_is_no_courtship() -> void:
	await _stand_off(12.0)
	_key_tap(KEY_3)
	var began := -1
	var ran := false
	var was_running := false
	var scared_at := -1
	var walking_at := -1
	var walked := 0
	var fastest := 0.0
	var after_scare := ""
	for frame in range(300):
		_drive(_to_sow(), true)
		await physics_frame
		ran = ran or sow.running
		if sow.courtship_step != 0 and began < 0:
			began = frame
		if scared_at < 0 and sow.state == WaryAnimal.State.WARY:
			scared_at = frame
		elif scared_at < 0:
			was_running = boar.is_run_mode()
		if scared_at >= 0 and walking_at < 0 and not boar.is_run_mode():
			walking_at = frame
		# From the third frame after she took fright: he goes after her.
		if scared_at >= 0 and frame > scared_at + 2:
			walked += 1
			fastest = maxf(fastest, _flat(boar.velocity).length())
			if walked == 1:
				after_scare = panel.text()
		if ran and _distance() > ALARM + 2.0 and walked >= 60:
			break
	_drive(Vector3.ZERO, false)
	_key_tap(KEY_SPACE)
	_check(ran and began < 0 and panel.mode != &"follow",
		"a boar running up to her makes her run, and no courtship begins (%s, %s)" % ["she ran" if ran else "she never ran", "no step" if began < 0 else "a step began after %d frames" % began])
	_check(was_running and scared_at >= 0 and walking_at >= 0 and walking_at - scared_at <= 2,
		"running up to her in run mode (key 3) with no courtship under way, the scare switches run mode off within 2 frames (%s)"
			% ("she never took fright" if scared_at < 0 else "not in run mode when she took fright" if not was_running
				else "run mode still on" if walking_at < 0 else "off %d frame(s) after she took fright" % (walking_at - scared_at)))
	_check(walked >= 60 and fastest <= WALK + 0.05,
		"after that scare, with forward still held, he walks after her, not runs: never faster than his %.1f m/s walk over %.1f s (fastest %.2f m/s)"
			% [WALK, walked / 60.0, fastest])
	_check(not after_scare.contains("You are running") and after_scare.contains("She is wary") and after_scare.contains("You walk again")
			and after_scare.contains("Stop following her") and after_scare.contains("stay back"),
		"after that scare, the running warning is gone, and the panel says she is wary, he walks again, to stop following her and stay back (%s)"
			% after_scare.replace("\n", " / "))
	await _let_her_settle()


## The owner's play (2026-09-25): "after spooking the sow once, it was not
## possible for me to approach her again". Run mode (key 3) stays on, so
## every later approach was a run. Owner decision 3 of the slice: any scare
## switches run mode off, so he walks again, and the panel says so; the
## check above has the owner's scare, before any courtship, and this one a
## rush in step 1. Walking after her, she stays wary, as the first slice has
## her do, and the panel says he is following her and that the courtship
## waits at step 1; put back into run mode, he is warned again. Once he stops
## and she settles, the panel says she is calm, and walking up goes on with
## the courtship at step 1 (owner decision 3 of the follow-up: a scare keeps
## the step reached).
func _approaching_again() -> void:
	await _stand_off(12.0)
	var began_at := await _walk_up("before the rush")
	# In run mode, at her: a rush. Run mode is seen as it was the frame before
	# the rush was.
	_key_tap(KEY_3)
	var was_running := false
	var rushed_at := -1
	var walking_at := -1
	for frame in range(240):
		_drive(_to_sow(), true)
		await physics_frame
		if rushed_at < 0 and sow.frightened:
			rushed_at = frame
		elif rushed_at < 0:
			was_running = boar.is_run_mode()
		if rushed_at >= 0 and not boar.is_run_mode():
			walking_at = frame
			break
	_check(began_at >= 0.0 and was_running and rushed_at >= 0 and walking_at >= 0 and walking_at - rushed_at <= 2
			and boar.locomotion_mode != &"Run",
		"a rush from run mode (key 3) in step 1 switches run mode off within 2 frames (%s)"
			% ("never rushed" if rushed_at < 0 else "not in run mode at the rush" if not was_running
				else "run mode still on" if walking_at < 0 else "off %d frame(s) after the rush" % (walking_at - rushed_at)))
	# Forward still held at her, 10 s.
	var fastest := 0.0
	var warned := false
	var went_on := false
	var said_following := false
	var after_rush := ""
	for frame in range(600):
		_drive(_to_sow(), true)
		await physics_frame
		fastest = maxf(fastest, _flat(boar.velocity).length())
		warned = warned or panel.text().contains("You are running")
		went_on = went_on or sow.courtship_step != 0
		said_following = said_following or panel.text().contains("You are following her")
		if frame == 3:
			after_rush = panel.text()
	_check(fastest <= WALK + 0.05,
		"after the rush, with forward still held at her, he walks, not runs: never faster than his %.1f m/s walk (fastest %.2f m/s)" % [WALK, fastest])
	_check(not after_rush.contains("You are running") and after_rush.contains("You rushed her") and after_rush.contains("You walk again")
			and after_rush.contains("waits at step 1 of 4") and after_rush.contains("Stop following her") and after_rush.contains("stay back"),
		"after the rush, the running warning is gone, and the rush notice says he walks again, that the courtship waits at step 1, to stop following her and stay back (%s)"
			% after_rush.replace("\n", " / "))
	var text := panel.text()
	_check(not went_on and not warned and sow.state == WaryAnimal.State.WARY and said_following and text.contains("You walk again"),
		"walking after her for 10 s, she stays wary and the courtship does not go on; the panel says he is following her and walks again, and never that he is running (%s)"
			% text.replace("\n", " / "))
	await _shot("panel_wary_following")
	# He stops, and puts run mode back on: he is warned again.
	_drive(Vector3.ZERO, false)
	_key_tap(KEY_3)
	await _physics_frames(3)
	var rerun := panel.text()
	_check(boar.is_run_mode() and rerun.contains("You are running") and rerun.contains("Space") and rerun.contains("let go of RT")
			and not rerun.contains("You walk again"),
		"put back into run mode (key 3) after the rush, he is warned again that he is running and which keys walk, and the panel no longer says he walks (%s)"
			% rerun.replace("\n", " / "))
	await _shot("panel_wary_running")
	_key_tap(KEY_SPACE)
	# He stands: the panel says she is calm once she has settled.
	var calm_at := -1
	for frame in range(30 * 60):
		await physics_frame
		if panel.text().contains("She is calm"):
			calm_at = frame
			break
	_check(calm_at >= 0 and sow.state == WaryAnimal.State.CALM and panel.text().contains("goes on from step 1 of 4"),
		"once he stops, the panel says she is calm, to walk up, and that the courtship goes on from step 1 (%s; '%s')"
			% ["after %.1f s" % (calm_at / 60.0) if calm_at >= 0 else "not in 30 s", panel.text().replace("\n", " / ")])
	await _shot("panel_calm_again")
	var at := -1.0
	for frame in range(40 * 60):
		_drive(_to_sow(), true)
		await physics_frame
		if sow.courtship_step == 1:
			at = _distance()
			break
	_drive(Vector3.ZERO, false)
	await _physics_frames(2)
	_check(at >= 0.0 and absf(at - COMFORT) <= REACTION_SLACK and panel.text().contains("The courtship goes on from step 1"),
		"then walking up to her goes on with the courtship at step 1, at her comfort distance of %.0f m, and the panel says it goes on (%s; '%s')"
			% [COMFORT, "at %.1f m" % at if at >= 0.0 else "never", panel.status.text])
	await _fresh()


# --- Step 1 --------------------------------------------------------------------

## Begins it by walking up; forward held at her, she leads him on and steps on
## ahead when he comes near, never taking fright; standing, she waits and the
## bar holds; falling behind drains it, and left, she loses interest and the
## courtship waits at step 1; walking up goes on with it, and forward held at
## her finishes the step after FOLLOW_TIME of walking in the band.
func _step_one() -> void:
	var start := await _walk_up("the first courtship")
	await _physics_frames(2)
	_check(start >= 0.0 and absf(start - COMFORT) <= REACTION_SLACK and not sow.courtship_resumed,
		"the courtship begins when the walking boar comes within her comfort distance of %.0f m (at %.1f m)" % [COMFORT, start])
	_says("step 1: the panel says to walk after her, with its keys and the band, and opens by saying it has begun",
		["Courtship 1 of 4", "follow her", "Walk after her", "3–12 m", "WASD / left stick", "don't run", "The courtship has begun"])
	_check(not panel.text().contains("Too close"), "step 1 does not open with 'Too close' (%s)" % panel.status.text)
	# Forward held straight at her, 8 s: the owner's own play.
	var stepped_at := -1.0
	var nearest := INF
	var said_close := false
	var said_good := false
	for frame in range(8 * 60):
		_drive(_to_sow(), true)
		await physics_frame
		nearest = minf(nearest, _distance())
		if stepped_at < 0.0 and _flat(sow.velocity).length() >= LEAD_FAST and _distance() < COMFORT:
			stepped_at = _distance()
		said_close = said_close or panel.text().contains("she steps on ahead")
		said_good = said_good or panel.text().contains("Good")
		if frame == 150:
			await _shot("step1_follow")
	var bar := panel.progress.value
	_check(absf(stepped_at - STEP_AHEAD) <= REACTION_SLACK and nearest >= FLOOR and sow.courtship_step == 1 and bar >= 3.0,
		"forward held straight at her, she leads him on and steps on ahead of him at %.1f m, never taking fright, and the bar fills (stepped ahead %s, nearest %.1f m, step %d, the bar %.1f s)"
			% [STEP_AHEAD, "at %.1f m" % stepped_at if stepped_at >= 0.0 else "never", nearest, sow.courtship_step, bar])
	_check(said_close and said_good,
		"following, the panel says she steps on ahead when he is close, and 'Good' otherwise (%s, %s)" % ["said" if said_close else "never said", "said" if said_good else "never said"])
	# He stops: she waits for him, and the bar holds.
	_drive(Vector3.ZERO, false)
	var stopped_at := -1
	var still_from := -1
	var moved_after := false
	var said_waits := false
	var before := -1.0
	for frame in range(12 * 60):
		await physics_frame
		if stopped_at < 0 and _flat(boar.velocity).length() < 0.05:
			stopped_at = frame
			before = panel.progress.value
		var still := _flat(sow.velocity).length() < 0.1
		if still_from < 0 and still:
			still_from = frame
		elif still_from >= 0 and not still:
			moved_after = true
		said_waits = said_waits or panel.text().contains("She waits for you")
		if frame == 240:
			await _shot("step1_waits")
	var after := panel.progress.value
	_check(stopped_at >= 0 and still_from >= 0 and still_from - stopped_at <= 90 and not moved_after and sow.courtship_step == 1,
		"when he stops, she waits for him: she stands within 1.5 s and stays for 12 s, and the courtship goes on (%s, step %d)"
			% ["stood %.1f s after him" % ((still_from - stopped_at) / 60.0) if still_from >= 0 and stopped_at >= 0 else "never stood",
				sow.courtship_step] + (", but moved again" if moved_after else ""))
	_check(absf(after - before) < 0.05 and said_waits,
		"while he stands, the bar holds and the panel says she waits for him and to walk after her (%.2f s, then %.2f s; %s)"
			% [before, after, "said" if said_waits else "never said"])
	# Too far: he walks away from her until beyond the band, and stands.
	for frame in range(20 * 60):
		if _distance() > FOLLOW_FAR + 0.3:
			break
		_drive(-_to_sow(), true)
		await physics_frame
	_drive(Vector3.ZERO, false)
	var far_from := -1.0
	var said_far := false
	var lowest := INF
	var beyond := 0
	var empty_at := -1
	var lapsed_at := -1
	for frame in range(30 * 60):
		await physics_frame
		if _distance() > FOLLOW_FAR and sow.courtship_step == 1:
			if far_from < 0.0:
				far_from = panel.progress.value
			beyond += 1
			said_far = said_far or panel.text().contains("Too far")
			if beyond <= 120:
				lowest = minf(lowest, panel.progress.value)
			if beyond == 120:
				await _shot("step1_too_far")
			if empty_at < 0 and panel.progress.value <= 0.0:
				empty_at = frame
		if sow.courtship_step == 0:
			lapsed_at = frame
			break
	_check(beyond >= 120 and said_far and lowest < far_from - 1.0 and lowest > 0.0,
		"beyond %.0f m the bar drains without emptying at once: %.1f s to %.1f s in 2 s, the panel saying 'Too far' (%s)"
			% [FOLLOW_FAR, far_from, lowest, "said" if said_far else "never said"])
	var lapse := (lapsed_at - empty_at) / 60.0 if lapsed_at >= 0 and empty_at >= 0 else -1.0
	_check(lapse >= 0.0 and absf(lapse - LOSE_INTEREST) <= TIME_SLACK and sow.resume_step == 1 and panel.text().contains("goes on from step 1 of 4"),
		"left beyond the band with the bar empty, she loses interest after %.0f s, and the courtship waits at step 1: the panel says walking up goes on from it (%s; '%s')"
			% [LOSE_INTEREST, "after %.1f s" % lapse if lapse >= 0.0 else "never", panel.text().replace("\n", " / ")])
	var again := await _walk_up("after she lost interest")
	await _physics_frames(2)
	_check(again >= 0.0 and sow.courtship_step == 1 and panel.text().contains("The courtship goes on from step 1") and panel.progress.value < 0.2,
		"walking up to her again goes on with it at step 1, its bar begun again, and the panel says it goes on (%s)" % panel.status.text)
	band_time = 0.0
	out_time = 0.0
	var reached := await _follow_until(func() -> bool: return sow.courtship_step == 2, 60.0)
	_check(reached and band_time >= FOLLOW_TIME - TIME_SLACK and band_time <= FOLLOW_TIME + TIME_SLACK + out_time,
		"forward held at her, step 1 is done after %.0f s of him walking %.0f–%.0f m from her, plus any time out of the band (%.1f s by the test's count, %.1f s out of it)"
			% [FOLLOW_TIME, FOLLOW_NEAR, FOLLOW_FAR, band_time, out_time])


# --- Step 2 --------------------------------------------------------------------

## The rhythm bar and her ears keep one steady beat; standing still and
## holding the grunt key do not finish it; grunts from too far are not heard;
## the window is about a quarter of a second either side of the beat; one
## miss is forgiven and two start the row again within step 2; a second
## grunt on a beat is a miss; mashing and tapping without watching the beat
## do not finish it;
## walking at her, she steps away; an attack stops it, and walking up again
## goes on at step 2; four on the beat finish it.
func _step_two() -> void:
	_says("step 2: the panel says to grunt when the marker reaches the line and GRUNT flashes, with the keys and where to stand",
		["Courtship 2 of 4", "grunt", "marker reaches the line", "GRUNT lights as it enters the green", "E / pad B", "2 misses in a row start them again", "Misses", "stay 4–12 m from her"])
	_check(not panel.text().contains("goes on"),
		"reached from step 1, step 2's panel does not say the courtship goes on, as it does after a scare (%s)" % panel.status.text)
	var flicks: Array[int] = []
	var at_line: Array[float] = []
	var flashes: Array[int] = []
	var marker_shown := true
	var was := panel.flick_lit()
	var flashed := panel.grunt_flash_lit()
	var last_marker := -1.0
	var wraps := 0
	var backwards := 0
	for frame in range(6 * 60):
		await physics_frame
		var lit := panel.flick_lit()
		if lit and not was:
			flicks.append(frame)
			at_line.append(panel.rhythm_marker_at())
			marker_shown = marker_shown and sow.get_node("EarFlick").visible
		was = lit
		var flash := panel.grunt_flash_lit()
		if flash and not flashed:
			flashes.append(frame)
		flashed = flash
		var marker := panel.rhythm_marker_at()
		if marker >= 0.0 and last_marker >= 0.0:
			if marker < last_marker - 0.5:
				wraps += 1
			elif marker < last_marker - 0.001:
				backwards += 1
		last_marker = marker
	var steady := flicks.size() >= 4
	for index in range(1, flicks.size()):
		steady = steady and absf((flicks[index] - flicks[index - 1]) / 60.0 - BEAT) <= 0.05
	_check(steady and marker_shown,
		"her ears flick every %.1f s, lit on the panel and marked over her head (%d flicks, frames %s)" % [BEAT, flicks.size(), flicks])
	var on_line := at_line.all(func(marker: float) -> bool: return absf(marker - 0.5) <= 0.03)
	_check(on_line and backwards == 0 and absi(wraps - flicks.size()) <= 1,
		"the rhythm bar's marker slides left to right once a beat and is at the line on every flick (at %s; %d wraps for %d flicks, %d frames it went back)"
			% [at_line.map(func(marker: float) -> String: return "%.3f" % marker), wraps, flicks.size(), backwards])
	var flash_before := flicks.all(func(flick: int) -> bool:
		return flashes.any(func(flash: int) -> bool: return flash <= flick - 12 and flash >= flick - 18))
	_check(flash_before and absi(flashes.size() - flicks.size()) <= 1,
		"GRUNT lights on the panel with every beat, 0.2–0.3 s before it, as the marker enters the green window, so a player answering in 0.2–0.45 s is on the beat (flashes at %s, flicks at %s)" % [flashes, flicks])
	_check(sow.courtship_step == 2,
		"standing still, with no grunt, for 6 s does not finish step 2 (step %d)" % sow.courtship_step)
	# The rhythm bar between beats and on the beat, for the frames.
	for frame in range(120):
		await physics_frame
		var marker := panel.rhythm_marker_at()
		if marker >= 0.2 and marker <= 0.3:
			await _shot("step2_rhythm_mid")
			break
	for frame in range(120):
		await physics_frame
		if panel.grunt_flash_lit() and absf(panel.rhythm_marker_at() - 0.5) <= 0.02:
			await _shot("step2_rhythm_beat")
			break
	# The head in the Idle clip, standing, for the gestures below.
	await _learn_idle()
	# Holding the grunt key, as the keyboard repeats it.
	await _next_flick()
	_key(KEY_E, true)
	var dip := INF
	for frame in range(4 * 60):
		if frame % 2 == 1:
			_key(KEY_E, true, true)
		await process_frame
		if frame < 30:
			dip = minf(dip, head_tip)
	_key(KEY_E, false)
	await _physics_frames(2)
	_check(sow.courtship_step == 2 and _tally().x <= 1,
		"holding the grunt key for 4 s counts one grunt at most, and does not finish step 2 (step %d, %d on the beat)" % [sow.courtship_step, _tally().x])
	_check(dip <= -HEAD_TIP,
		"a grunt dips the boar's head: tipped %.0f° down from where the Idle clip holds it" % rad_to_deg(-dip))
	# Grunts from beyond the band: she does not hear them. He walks well
	# beyond it, round the trees if need be: on seed 16 a trunk held him at
	# 12.0 m, where she could hear him.
	for frame in range(15 * 60):
		if _distance() > FOLLOW_FAR + 1.5:
			break
		_drive(-_to_sow(), true)
		await physics_frame
	_drive(Vector3.ZERO, false)
	await _physics_frames(10)
	var far_from := _distance()
	var far_before := _tally()
	# What each far grunt made of the tally, judged by her verdict in the
	# frames after it: unheard, neither a hit nor a miss; the misses a beat
	# with no grunt near it makes are all that may count meanwhile
	# (review 015, round 02, finding 3).
	var far_verdicts: Array[StringName] = []
	for grunt in range(2):
		await _grunt_on_beat()
		sow.grunt_verdict = &""
		sow.grunt_verdict_time_left = 0.0
		await _physics_frames(3)
		far_verdicts.append(sow.grunt_verdict)
	var far_after := _tally()
	var unheard := panel.text().contains("cannot hear you")
	var judged := far_verdicts.filter(func(verdict: StringName) -> bool: return verdict != &"" and verdict != &"silent")
	_check(sow.courtship_step == 2 and far_from > FOLLOW_FAR + 0.5 and far_after.x <= far_before.x and judged.is_empty() and unheard,
		"two grunts on her flicks from %.1f m, beyond %.0f m, are not heard: neither counts on the beat nor as a miss, and the panel says she cannot hear him (%s, then %s; judged %s)"
			% [far_from, FOLLOW_FAR, far_before, far_after, judged])
	await _close_to(7.0, 8.0)
	# Owner decisions 4 and 6 of the follow-up: one miss is forgiven; two in
	# a row start the good grunts again from none, still in step 2. One on
	# the beat, then two 0.45 s off it: the first miss leaves the good grunt
	# counted, the second clears it.
	await _grunt_at(0.0)
	await _physics_frames(3)
	var one_hit := _tally()
	var misses: Array[Vector2i] = []
	var said_misses: Array[bool] = []
	var said_again := false
	for miss in range(MISSES):
		await _grunt_at(0.45)
		await _physics_frames(3)
		misses.append(_tally())
		said_misses.append(panel.text().contains("a miss (%d of %d)" % [miss + 1, MISSES]))
		said_again = said_again or panel.text().contains("start again from none")
	_check(sow.courtship_step == 2 and one_hit.x >= 1 and one_hit.y == 0 and misses[0] == Vector2i(one_hit.x, 1) and said_misses[0],
		"one miss is forgiven: one on the beat, then a grunt 0.45 s off it, and the good grunt still counts, the panel counting the miss (%s, then %s)" % [one_hit, misses[0]])
	_check(sow.courtship_step == 2 and misses[1] == Vector2i(0, 0) and said_again,
		"the second miss in a row starts the good grunts again from none, still in step 2, and the panel says so plainly (step %d; %s)" % [sow.courtship_step, misses[1]])
	# The window: 0.2 s either side counts, 0.35 s after and before misses
	# without undoing the good grunts, and one on the beat clears the miss.
	var tallies: Array[Vector2i] = []
	for offset in [0.2, -0.2, 0.35, 0.0, -0.35]:
		await _grunt_at(offset)
		await _physics_frames(3)
		tallies.append(_tally())
	_check(sow.courtship_step == 2 and tallies[0] == Vector2i(1, 0) and tallies[1] == Vector2i(2, 0),
		"a grunt 0.2 s after a beat and one 0.2 s before the next both count: the window is about %.2f s either side (%s, then %s)" % [WINDOW, tallies[0], tallies[1]])
	_check(sow.courtship_step == 2 and tallies[2] == Vector2i(2, 1) and tallies[3] == Vector2i(3, 0) and tallies[4] == Vector2i(3, 1),
		"grunts 0.35 s after and before a beat miss, and leave her in step 2 with the good grunts kept; one on the beat between clears the miss (%s, %s, then %s)" % [tallies[2], tallies[3], tallies[4]])
	await _shot("step2_grunt_miss")
	# A second miss to start again, then two grunts on one flick, 0.05 s
	# apart: the first is on the beat, and the second makes that beat a miss,
	# taking its good grunt back (owner decision 5).
	await _grunt_at(0.45)
	await _grunt_at(0.0)
	await _physics_frames(3)
	var first := _tally()
	_key_tap(KEY_E)
	await _physics_frames(3)
	var second := _tally()
	_check(first == Vector2i(1, 0) and second == Vector2i(0, 1) and panel.text().contains("Two grunts on one beat"),
		"a second grunt on the same flick makes that beat a miss, taking back its good grunt, and the panel says so (%s, then %s)" % [first, second])
	# A beat that passes with no grunt is a miss too: after one on the beat
	# to clear the miss, a silent beat is a miss, and a second starts again.
	await _grunt_at(0.0)
	await _physics_frames(3)
	var silent: Array[Vector2i] = []
	var said_silent := false
	for beat in range(2):
		var before := _tally()
		for frame in range(int(BEAT * 60 * 1.5)):
			await physics_frame
			said_silent = said_silent or panel.text().contains("No grunt on that beat")
			if _tally() != before:
				break
		silent.append(_tally())
	_check(sow.courtship_step == 2 and silent == [Vector2i(1, 1), Vector2i(0, 0)] and said_silent,
		"a beat that passes with no grunt is a miss too, and the panel says so: two such in a row start the good grunts again (%s)" % [silent])
	# Mashing from a flick on, so that the first grunts land on the beat.
	await _next_flick()
	var reached_three := false
	for frame in range(3 * 60):
		if frame % 3 == 0:
			_key_tap(KEY_E)
		await physics_frame
		reached_three = reached_three or sow.courtship_step >= 3
	await _physics_frames(3)
	_check(not reached_three and sow.courtship_step == 2,
		"mashing the grunt key twenty times a second, from a flick on, never finishes step 2 (step %d)" % sow.courtship_step)
	await _steady_tapping()
	# Walking straight at her while she stands: she steps away from him, never
	# nearer than the first slice's floor, and it is still step 2.
	var nearest := INF
	var stepped := false
	var said_close := false
	for frame in range(6 * 60):
		_drive(_to_sow(), true)
		await physics_frame
		nearest = minf(nearest, _distance())
		stepped = stepped or _flat(sow.velocity).length() >= LEAD_FAST
		said_close = said_close or panel.text().contains("she steps away")
	_drive(Vector3.ZERO, false)
	_check(stepped and nearest >= FLOOR and sow.courtship_step == 2 and sow.state == WaryAnimal.State.CALM and said_close,
		"walking straight at her in step 2, she steps away from him, never within %.1f m, and it is still step 2, the panel saying so (nearest %.1f m, step %d)"
			% [FLOOR, nearest, sow.courtship_step])
	await _physics_frames(60)
	await _close_to(7.0, 8.0)
	for hit in range(2):
		await _grunt_at(0.0)
	await _next_flick()
	await _shot("step2_grunt")
	await _rush_by_attacking("step 2")
	await _goes_on("step 2", 2)
	_check(_tally() == Vector2i(0, 0), "going on at step 2, the row is begun again (%s)" % _tally())
	await _grunt_to_step_three()


# --- Step 3 --------------------------------------------------------------------

## The ring shows where to stand; a nudge out of reach, a nudge at her head,
## and the nudge key held while walking up to her flank all do nothing; a run
## at her stops it, and walking up again goes on at step 3; a nudge from the
## ring, by the pad's Y, begins step 4.
func _step_three() -> void:
	var step_three := panel.text()
	_check(step_three.contains("Courtship 3 of 4") and step_three.contains("nudge her flank") and step_three.contains("F / pad Y")
			and step_three.contains("yellow ring") and step_three.contains("face her"),
		"step 3: the panel says to walk onto the yellow ring beside her, face her and nudge her flank, with the keys (reads '%s')" % step_three.replace("\n", " / "))
	var ring := _ring()
	_check(ring.z > 0.0 and absf(ring.x) <= 0.2 and ring.y >= 1.4 and ring.y <= 2.0,
		"in step 3 a ring on the ground shows where to stand: beside her middle, %.1f m along her, %.1f m out from her middle (%s)"
			% [ring.x, ring.y, "shown" if ring.z > 0.0 else "not shown"])
	# Beside her middle and facing her, but out of reach.
	await _to_her_flank(5.0, 2.6)
	var out_of_reach := _snout()
	_key_tap(KEY_F)
	await _physics_frames(3)
	_check(sow.courtship_step == 3 and out_of_reach.y > NUDGE_REACH and absf(out_of_reach.x) <= MIDDLE and out_of_reach.z > 0.8
			and panel.text().contains("Out of reach"),
		"a nudge beside her middle and facing her, but with his snout %.1f m from her flank, out of reach, does nothing, and the panel says so (step %d; %.1f m along her, facing %.2f; the panel: '%s')"
			% [out_of_reach.y, sow.courtship_step, out_of_reach.x, out_of_reach.z, panel.status.text])
	# At her head, facing her, or at her tail where a trunk stands before her.
	await _to_her_end()
	var at_head := _snout()
	_key_tap(KEY_F)
	await _physics_frames(3)
	_check(sow.courtship_step == 3 and absf(at_head.x) > MIDDLE + 0.2 and at_head.z > 0.8,
		"a nudge at her %s, facing her, %.1f m along her from her middle, does nothing (step %d)"
			% ["head" if at_head.x > 0.0 else "tail", at_head.x, sow.courtship_step])
	_key(KEY_F, true)
	var close := await _to_her_flank(3.2, 0.7)
	await _physics_frames(10)
	_key(KEY_F, false)
	await _physics_frames(3)
	_check(close and sow.courtship_step == 3,
		"the nudge key held down while walking up to her flank does nothing: a nudge is a press (step %d)" % sow.courtship_step)
	await _come_to(sow.global_position + _flat(boar.global_position - sow.global_position).normalized() * 6.0, 10.0)
	await _rush_by_running("step 3")
	await _goes_on("step 3", 3)
	var ring_again := _ring()
	_check(ring_again.z > 0.0, "going on at step 3, the ring shows again")
	# To the ring, and a step towards her to face her: in reach.
	var snout := await _to_the_ring()
	await _shot("step3_ring")
	var said_reach := panel.text().contains("In reach")
	_check(snout.y <= NUDGE_REACH and absf(snout.x) <= MIDDLE and snout.z > 0.8 and said_reach,
		"standing on the ring and facing her, his snout is in reach of her flank by the test's own measure, and the panel says so (%.1f m from her flank, %.1f m along her, facing %.2f; '%s')"
			% [snout.y, snout.x, snout.z, panel.status.text])
	_pad(JOY_BUTTON_Y, true)
	_pad(JOY_BUTTON_Y, false)
	var pushed := -INF
	for frame in range(30):
		await process_frame
		pushed = maxf(pushed, head_push)
	_check(sow.courtship_step == 4,
		"a nudge by the pad's Y with his snout %.1f m from her flank, %.1f m along from her middle, begins step 4 (step %d)" % [snout.y, snout.x, sow.courtship_step])
	_check(pushed >= HEAD_PUSH, "a nudge pushes the boar's head forward: %.2f m beyond where the Idle clip holds it" % pushed)


# --- Step 4 --------------------------------------------------------------------

## Tapping the key, holding it too short, holding it while inching in, and
## holding it out of reach do not finish it; an attack stops it, and walking
## up again goes on at step 4.
func _step_four() -> void:
	_says("step 4: the panel says to hold the nudge key and keep still on the ring, with the keys", ["Courtship 4 of 4", "rest your head", "hold F / hold pad Y", "don't move", "on the ring"])
	var mashed := false
	for frame in range(3 * 60):
		if frame % 4 == 0:
			_key(KEY_F, true)
		elif frame % 4 == 2:
			_key(KEY_F, false)
		await physics_frame
		mashed = mashed or sow.bonded
	_check(not mashed and sow.courtship_step == 4,
		"tapping the nudge key over and over for 3 s does not finish step 4 (step %d)" % sow.courtship_step)
	_key(KEY_F, true)
	await _physics_frames(int(REST_TIME * 0.5 * 60))
	var half := panel.progress.value
	_key(KEY_F, false)
	await _physics_frames(10)
	_check(not sow.bonded and half > 0.5 and panel.progress.value == 0.0,
		"holding the key for half the time fills the bar, and letting go empties it (%.1f s, then %.1f s)" % [half, panel.progress.value])
	# Holding the key while inching in towards her middle from 3.4 m out
	# beside her flank, on a side with no trunk between, a short step of 4
	# frames every third of a second: he is in reach for most of it, but
	# never stands still for long, so the rest never builds. The steps must
	# move him: on seed 13 a trunk stood between him and her, a one-frame
	# press only turned him, and he stood while the rest filled (review 015,
	# round 02, finding 2).
	await _come_to(_beside_flank(3.4), 20.0, 0.1)
	_key(KEY_F, true)
	var inching_bar := 0.0
	var inched := 0.0
	var last := boar.global_position
	for frame in range(int((REST_TIME + 0.5) * 60)):
		_drive(_to_sow(), frame % 20 < 4)
		await physics_frame
		inched += _flat(boar.global_position - last).length()
		last = boar.global_position
		inching_bar = maxf(inching_bar, panel.progress.value)
	_drive(Vector3.ZERO, false)
	_key(KEY_F, false)
	await _physics_frames(10)
	_check(not sow.bonded and sow.courtship_step == 4 and inched >= 1.0 and inching_bar < 1.0,
		"holding the key for %.1f s while inching in towards her from beside her flank, %.1f m in short steps, does not finish step 4: the bar never reaches 1 s (at most %.1f s)"
			% [REST_TIME + 0.5, inched, inching_bar])
	await _come_to(sow.global_position + (boar.global_position - sow.global_position).normalized() * 4.5, 10.0)
	_key(KEY_F, true)
	await _physics_frames(int((REST_TIME + 1.0) * 60))
	_key(KEY_F, false)
	_check(not sow.bonded and sow.courtship_step == 4,
		"holding the key for %.0f s, %.1f m from her, out of reach, does nothing (step %d)" % [REST_TIME + 1.0, _distance(), sow.courtship_step])
	await _rush_by_attacking("step 4")
	await _goes_on("step 4", 4)
	_check(panel.progress.value == 0.0 and _ring().z > 0.0,
		"going on at step 4, the rest is begun again and the ring shows (the bar %.1f s)" % panel.progress.value)


# --- The bond ------------------------------------------------------------------

## Back on the ring, the pad's Y held rests his head on her back: after
## REST_TIME they are a couple, with the card.
func _the_bond() -> void:
	await _to_the_ring()
	_pad(JOY_BUTTON_Y, true)
	var held := 0
	var raised := -INF
	var shot_taken := false
	while held < int((REST_TIME + 1.0) * 60) and not sow.bonded:
		await physics_frame
		held += 1
		if held > 45:
			raised = maxf(raised, head_tip)
		if not shot_taken and held == 90:
			shot_taken = true
			await _shot("step4_rest")
	_pad(JOY_BUTTON_Y, false)
	_check(sow.bonded and absf(held / 60.0 - REST_TIME) <= TIME_SLACK,
		"holding the pad's Y %.0f s, still, on the ring beside her flank, makes them a couple (after %.2f s)" % [REST_TIME, held / 60.0])
	_check(raised >= HEAD_TIP,
		"resting raises the boar's head: tipped %.0f° up from where the Idle clip holds it" % rad_to_deg(raised))
	var carded := false
	for frame in range(6 * 60):
		await process_frame
		if card.text == BOND_CARD and card.modulate.a > 0.5:
			carded = true
			break
	_check(carded, "the card shows '%s' (it reads '%s')" % [BOND_CARD, card.text])
	await _shot("the_card")
	_says("as a couple, the panel says she walks with him", ["She walks with you now", "WASD / left stick"])


# --- The couple ----------------------------------------------------------------

## He walks about the wood for a minute, down the trail and back up it
## towards her, then out and back on himself: she stays within a few metres,
## never stays in his way, and stays in the wood. Then he stands, and she
## wanders near him.
func _as_a_couple() -> void:
	var index := 0
	var farthest := 0.0
	var in_way := 0
	var longest := 0
	var travel := 0.0
	var last := boar.global_position
	var turn_back := Vector3.ZERO
	var walk_frames := int(COUPLE_WALK * 60)
	for frame in range(walk_frames + TURN_BACKS * 2 * 180):
		var way: Vector3
		if frame < walk_frames:
			var target: Vector3 = ROUTE[index % ROUTE.size()]
			if _flat(target - boar.global_position).length() < 1.5:
				index += 1
				target = ROUTE[index % ROUTE.size()]
			way = _flat(target - boar.global_position)
		else:
			# Out and back along the way he faces towards the clearing.
			if turn_back == Vector3.ZERO:
				turn_back = -_flat(boar.global_position).normalized().rotated(Vector3.UP, 0.5)
			way = turn_back if ((frame - walk_frames) / 180) % 2 == 0 else -turn_back
		_drive(way, true)
		await physics_frame
		travel += _flat(boar.global_position - last).length()
		last = boar.global_position
		if frame > 120:
			farthest = maxf(farthest, _distance())
		# His way is where he moves: turning, he may still face where he was.
		var ahead := _flat(boar.velocity).normalized()
		var from_boar := _flat(sow.global_position - boar.global_position)
		if _flat(boar.velocity).length() > 1.0 and from_boar.dot(ahead) > 0.0 and from_boar.dot(ahead) < SNOUT + 1.0 and absf(from_boar.dot(ahead.cross(Vector3.UP))) < 0.8:
			in_way += 1
			longest = maxi(longest, in_way)
		else:
			in_way = 0
		if frame == 20 * 60:
			await _shot("couple_walking")
	_drive(Vector3.ZERO, false)
	var possible := 2.2 * (COUPLE_WALK + TURN_BACKS * 6.0)
	_check(travel >= possible * 0.8 and index >= 4,
		"as a couple, the boar walks about the wood and out and back on himself %d times: %.0f m of %.0f m, past %d turns of the way" % [TURN_BACKS, travel, possible, index])
	_check(farthest <= FEW_METRES,
		"while he walks for %.0f s, she stays within %.0f m of him (farthest %.1f m)" % [COUPLE_WALK + TURN_BACKS * 6.0, FEW_METRES, farthest])
	_check(longest <= GIVE_WAY_FRAMES,
		"she never stays in his way: within 1 m ahead of his snout the way he walks, she is out of it within %.2f s (longest %.2f s)" % [GIVE_WAY_FRAMES / 60.0, longest / 60.0])
	var her_travel := 0.0
	var her_last := sow.global_position
	var near := 0.0
	var clips: Array[StringName] = []
	for frame in range(20 * 60):
		await physics_frame
		her_travel += _flat(sow.global_position - her_last).length()
		her_last = sow.global_position
		if frame > 180:
			near = maxf(near, _distance())
		var clip := StringName(sow.animation_player.current_animation)
		if not clips.has(clip):
			clips.append(clip)
	_check(near <= WANDER_NEAR and her_travel > 1.0 and clips.all(func(clip: StringName) -> bool: return clip in [&"Idle", &"Walk"]),
		"when he stands for 20 s she wanders near him: within %.0f m (farthest %.1f m), moving %.1f m, playing %s" % [WANDER_NEAR, near, her_travel, clips])
	# He stands while she wanders, then walks straight through where she
	# stands, three times: each time she steps out of his way.
	longest = 0
	var closest_start := INF
	for approach in range(3):
		await _physics_frames(150)
		var way := _to_sow()
		closest_start = minf(closest_start, way.length())
		in_way = 0
		for frame in range(150):
			_drive(way, true)
			await physics_frame
			var ahead := _flat(boar.velocity).normalized()
			var from_boar := _flat(sow.global_position - boar.global_position)
			if _flat(boar.velocity).length() > 1.0 and from_boar.dot(ahead) > 0.0 and from_boar.dot(ahead) < SNOUT + 1.0 and absf(from_boar.dot(ahead.cross(Vector3.UP))) < 0.8:
				in_way += 1
				longest = maxi(longest, in_way)
			else:
				in_way = 0
		_drive(Vector3.ZERO, false)
	_check(longest <= GIVE_WAY_FRAMES,
		"he walks straight through where she stands three times, from %.1f m at the nearest: each time she is out of his way within %.2f s (longest %.2f s)" % [closest_start, GIVE_WAY_FRAMES / 60.0, longest / 60.0])
	_says("as a couple, the panel still says she walks with him", ["She walks with you now"])
	# Having stood once beside him, she wanders next, whatever her draw says
	# (seed 42, before the cornered-run change: five stands in a row, 21 s,
	# left her still beside him). Her draw is set to one that would have her
	# stand again, and then put back.
	var draws := sow.rng.state
	var standing_draw := 1
	var probe := RandomNumberGenerator.new()
	for candidate in range(1, 200):
		probe.seed = candidate
		if probe.randf() >= 0.6:
			standing_draw = candidate
			break
	sow.rng.seed = standing_draw
	sow._start_stationary(&"Idle")
	var coming_home := sow._coming_home()
	sow._next_activity()
	var wandered := sow.activity == &"Walk"
	sow.rng.state = draws
	_check(wandered and not coming_home,
		"as a couple, having stood once beside him, she wanders next even on a draw that would have her stand (%s)" % sow.activity)


# --- Rushing -------------------------------------------------------------------

## The boar runs at her: she runs, the courtship stops, keeping its step, and
## the panel says why.
func _rush_by_running(label: String) -> void:
	var step := sow.courtship_step
	_key_tap(KEY_3)
	var ran_at := -1
	for frame in range(180):
		_drive(_to_sow(), true)
		await physics_frame
		if sow.running and ran_at < 0:
			ran_at = frame
			break
	_drive(Vector3.ZERO, false)
	_key_tap(KEY_SPACE)
	await _rushed(label, step, "running at her", ran_at, 20)


## The boar attacks where it stands: she runs, and the courtship stops.
func _rush_by_attacking(label: String) -> void:
	var step := sow.courtship_step
	_attack()
	var ran_at := -1
	for frame in range(60):
		await physics_frame
		if sow.running and ran_at < 0:
			ran_at = frame
			break
	await _rushed(label, step, "attacking %.1f m from her" % _distance(), ran_at, 20)


func _rushed(label: String, step: int, how: String, ran_at: int, within: int) -> void:
	await _physics_frames(3)
	_check(step >= 1 and ran_at >= 0 and ran_at <= within and sow.courtship_step == 0 and sow.resume_step == step,
		"in %s, %s makes her run%s, and the courtship stops, keeping step %d (step %d, kept %d)"
			% [label, how, " after %d frames" % ran_at if ran_at >= 0 else " — she never ran", step, sow.courtship_step, sow.resume_step])
	_says("after a rush in %s, the panel says why she left, that the courtship waits at the step reached, and to stop following her and stay back" % label,
		["You rushed her", "she is wary", "frightened her", "waits at step %d of 4" % step, "walk up to her again", "Stop following her", "stay back"])
	if step == 2:
		await _shot("rushed")


## Once she has settled, walking up to her goes on with the courtship at the
## step it had reached, and the panel says so.
func _goes_on(label: String, step: int) -> void:
	await _let_her_settle()
	_says("after the rush in %s, once she is calm the panel says walking up goes on from step %d" % [label, step],
		["She is calm", "goes on from step %d of 4" % step])
	var at := await _walk_up("after the rush in " + label)
	await _physics_frames(2)
	_check(at >= 0.0 and absf(at - COMFORT) <= REACTION_SLACK and sow.courtship_step == step and sow.courtship_resumed
			and panel.text().contains("The courtship goes on from step %d" % step),
		"after the rush in %s, walking up to her goes on with the courtship at step %d, at her comfort distance, and the panel says so (%s, step %d; '%s')"
			% [label, step, "at %.1f m" % at if at >= 0.0 else "never", sow.courtship_step, panel.status.text])


# --- Getting there -------------------------------------------------------------

## Near the edge of the wood, with the boar coming from inside it: from each
## start the courtship begins, step 1 is done, and she never stands still
## while he walks in the band.
func _edge_courtships() -> void:
	for bearing in EDGE_BEARINGS:
		var out := Vector3(cos(deg_to_rad(bearing)), 0.0, sin(deg_to_rad(bearing)))
		_place_sow(out * EDGE_OUT)
		_teleport_boar(out * (EDGE_OUT - 12.0))
		await _physics_frames(20)
		var began := -1.0
		for frame in range(20 * 60):
			_drive(_to_sow(), true)
			await physics_frame
			if sow.courtship_step == 1:
				began = _distance()
				break
		band_time = 0.0
		out_time = 0.0
		var still_before := longest_still
		var still_at_before := still_at
		longest_still = 0.0
		still_at = Vector3.ZERO
		var done := false
		if began >= 0.0:
			done = await _follow_until(func() -> bool: return sow.courtship_step == 2, 90.0)
		_check(done and longest_still <= LEAD_STILL,
			"near the edge, from (%.0f, %.0f) with the boar coming from inside the wood, step 1 is done (%s) and she never stands still while he walks in the band longer than %.0f s (longest %.1f s, at (%.1f, %.1f), %.1f m from the centre)"
				% [out.x * EDGE_OUT, out.z * EDGE_OUT, "after %.1f s of walking in the band" % band_time if done else "not in 90 s", LEAD_STILL, longest_still, still_at.x, still_at.z, _flat(still_at).length()])
		if still_before >= longest_still:
			longest_still = still_before
			still_at = still_at_before
	await _home_again()


## In a pocket at the edge, with the boar just outside her comfort distance
## where no walk-up would put him, the courtship begun there as he walks at
## her: her first walk is the sweep's (and, where only its second round can
## take her on, ends farther out than she stands); step 1 is done with the
## test's follower; and she never stands still while he walks in the band.
func _edge_pocket(spot: Vector3, him: Vector3, round_two: bool) -> void:
	_place_sow(spot)
	_teleport_boar(him)
	await _physics_frames(3)
	var standing_out := _flat(sow.global_position).length()
	var swept_before := _swept_walks()
	# He is walking at her as it begins, so she leads him on at once.
	_drive(_to_sow(), true)
	await physics_frame
	sow._begin_courtship()
	var first_end := -1.0
	for frame in range(30):
		_drive(_to_sow(), true)
		await physics_frame
		if sow.activity == &"Walk":
			first_end = _flat(sow.target).length()
			break
	var swept := _swept_walks() - swept_before
	_check(first_end >= 0.0 and swept == 1 and (not round_two or first_end > standing_out),
		"in the pocket at (%.1f, %.1f), %.2f m out, her first walk is her last pass's sweep%s (%s, %d swept)"
			% [spot.x, spot.z, standing_out, ", its second round, ending farther out than she stands" if round_two else "",
				"ending %.3f m out" % first_end if first_end >= 0.0 else "no walk in 0.5 s", swept])
	band_time = 0.0
	out_time = 0.0
	var still_before := longest_still
	var still_at_before := still_at
	still_leading = 0.0
	longest_still = 0.0
	still_at = Vector3.ZERO
	var done := await _follow_until(func() -> bool: return sow.courtship_step == 2, 90.0)
	_check(done and longest_still <= LEAD_STILL,
		"in the pocket at the edge, at (%.1f, %.1f) with trunks by her and the boar %.1f m off, she walks on: step 1 is done (%s) and she never stands still while he walks in the band longer than %.0f s (longest %.1f s, at (%.1f, %.1f), %.1f m from the centre)"
			% [spot.x, spot.z, spot.distance_to(him), "after %.1f s of walking in the band" % band_time if done else "not in 90 s", LEAD_STILL, longest_still, still_at.x, still_at.z, _flat(still_at).length()])
	if still_before >= longest_still:
		longest_still = still_before
		still_at = still_at_before
	await _home_again()


## At each of the sweep's spots, one pick of a walk on in step 1, with her
## random draws set and then put back: the sweep finds one.
func _sweep_grain() -> void:
	var state := sow.rng.state
	for spot_case in SWEEP_SPOTS:
		var bearing := deg_to_rad(spot_case[0])
		var spot := Vector3(cos(bearing), 0.0, sin(bearing)) * float(spot_case[1])
		var side := deg_to_rad(spot_case[2])
		var him := spot + Vector3(cos(side), 0.0, sin(side)) * 5.7
		_place_sow(spot)
		_teleport_boar(him)
		sow._set_step(1)
		sow.rng.seed = 1
		var swept_before := _swept_walks()
		var found := sow._start_lead_walk()
		var length := _flat(sow.target - spot).length() if found else 0.0
		_check(found and _swept_walks() - swept_before == 1,
			"at (%.2f, %.2f), %.1f m out against a trunk with the boar 5.7 m off, her last pass's sweep finds %s (%s)"
				% [spot.x, spot.z, spot.length(), spot_case[3], "a walk of %.2f m" % length if found else "no walk"])
	sow.rng.state = state
	await _home_again()


## At the census's one spot with no way on (review 013, round 04, finding 4),
## the courtship begun there with the boar standing where the census put him:
## she waits, and the panel says so and to walk after her, which he can do
## (the old line told him to walk after her when she pulled ahead, which she
## could not); walking after her as it says finishes step 1, since the bar
## fills while he walks in the band, and the panel never tells him to stop or
## stand.
func _no_way_on() -> void:
	var side := deg_to_rad(NO_WAY_BOAR_BEARING)
	_place_sow(NO_WAY)
	_teleport_boar(NO_WAY + Vector3(cos(side), 0.0, sin(side)) * 5.7)
	await _physics_frames(3)
	sow._begin_courtship()
	var moved := 0.0
	var start := sow.global_position
	# Past the opening line, 4 s.
	await _physics_frames(300)
	moved = _flat(sow.global_position - start).length()
	var advice := panel.status.text
	_check(sow.courtship_step == 1 and moved < 0.5 and advice.contains("She waits for you") and advice.contains("walk after her"),
		"at (%.0f, %.0f), where no way on is open, with him standing 5.7 m off, she waits and the panel says so and to walk after her (moved %.1f m; '%s')"
			% [NO_WAY.x, NO_WAY.z, moved, advice])
	band_time = 0.0
	out_time = 0.0
	var said_stand := false
	var done := false
	var took := 0.0
	for frame in range(60 * 60):
		if sow.courtship_step == 2:
			done = true
			took = frame / 60.0
			break
		_drive(_to_sow(), true)
		await physics_frame
		var text := panel.text()
		said_stand = said_stand or text.contains("Standing still") or text.contains("stop")
	_drive(Vector3.ZERO, false)
	_check(done and not said_stand,
		"at (%.0f, %.0f), where no way on is open, walking after her as the panel says finishes step 1 (%s), and the panel never tells him to stop or stand"
			% [NO_WAY.x, NO_WAY.z, "in %.1f s" % took if done else "not in 60 s"])
	await _home_again()


## Beside a trunk that stands where the boar's body would be as he stands on
## the ring facing her, on his side of her, the ring goes to her other side,
## where he fits (the windowed run, 2026-09-26: set beside a trunk, the ring
## was where he could not stand, and the test's boar never reached her flank).
## The trunk is 2.82 m out from her middle, where his body, 1.7 m long and
## 1 m wide, standing on the ring, meets it, and where the ring's side check as
## first built, sweeping 0.2 m beyond the ring, did not.
func _ring_beside_a_trunk() -> void:
	var case := _trunk_case()
	var trunk: Vector3 = case[0]
	var out: Vector3 = case[1]
	var her := trunk - out * TRUNK_OUT
	_place_sow(her)
	# Her right side, +x, faces the trunk.
	sow.rotation.y = atan2(-out.z, out.x)
	sow._set_step(3)
	var ahead := -_flat(sow.global_basis.z).normalized()
	_teleport_boar(her + out * 1.0 + ahead * 5.0)
	await _physics_frames(3)
	var ring := _ring()
	var ring_spot: Vector3 = sow.get_node("NudgeRing").global_position
	var side := signf(_flat(ring_spot - sow.global_position).dot(out))
	var fits := _boar_fits_at(ring_spot)
	_check(ring.z > 0.0 and side < 0.0 and fits,
		"with a trunk %.2f m out from her flank on his side of her, at (%.1f, %.1f), the ring goes to her other side, where he fits, facing her (%s side, %s)"
			% [TRUNK_OUT, trunk.x, trunk.z, "his" if side > 0.0 else "the other", "he fits" if fits else "his body meets something there"])
	await _home_again()


## A trunk 16–38 m from the centre and a way out from it, such that she can
## stand TRUNK_OUT from it along that way with no other trunk within 3 m of
## her or of the ring's spot on her other side, clear of the places.
func _trunk_case() -> Array:
	var trunks: Array[Vector3] = []
	for shape in world.find_children("*", "CollisionShape3D", true, false):
		if shape.shape is CylinderShape3D and absf(shape.shape.radius - 0.32) < 0.01:
			trunks.append(_flat(shape.global_position))
	for trunk in trunks:
		if trunk.length() < 16.0 or trunk.length() > 38.0:
			continue
		for turn in range(24):
			var out := Vector3(1.0, 0.0, 0.0).rotated(Vector3.UP, TAU * turn / 24.0)
			var her := trunk - out * TRUNK_OUT
			var other_ring := her - out * 1.7
			var crowded := trunks.any(func(other: Vector3) -> bool:
				return other != trunk and (other.distance_to(her) < 3.0 or other.distance_to(other_ring) < 3.0))
			var in_place := false
			for place in world.get_node("Places").get_children():
				if _flat(place.global_position).distance_to(her) < place.clear_radius + 3.0:
					in_place = true
			if not crowded and not in_place:
				return [trunk, out]
	_check(false, "a trunk for the ring's check is found (%d trunks)" % trunks.size())
	return [Vector3(30.0, 0.0, 0.0), Vector3(1.0, 0.0, 0.0)]


## True if the boar's body, standing at `spot` and facing her, meets no trunk,
## stone or bank.
func _boar_fits_at(spot: Vector3) -> bool:
	var body: CollisionShape3D = boar.get_node("CollisionShape3D")
	var facing := _flat(sow.global_position - spot)
	var yaw := atan2(-facing.x, -facing.z)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = body.shape
	query.collision_mask = 1
	query.exclude = [boar.get_rid()]
	query.transform = Transform3D(Basis(Vector3.UP, yaw), _flat(spot) + Vector3.UP * boar.global_position.y) * body.transform
	return world.get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


## In step 1, with her walk on under way, the boar is set on it, 6 m and
## 9 m ahead of her, and walks at her for 4 s, from seven spots round the
## wood (review 015, finding 2: she hurried on along her walk, then ran,
## straight at him, to 0.01 m): she keeps the floor, and never comes at him
## faster than 1.5 m/s while he is within her step-ahead distance.
func _boar_on_her_way() -> void:
	var nearest := INF
	var nearest_at := ""
	var charging := 0
	var trials := 0
	for spot in ON_HER_WAY_SPOTS:
		for ahead in [6.0, 9.0]:
			_place_sow(spot)
			_teleport_boar(spot - Vector3(1.0, 0.0, 0.3).normalized() * 7.0)
			await _physics_frames(3)
			# He walks at her, so that she begins it and leads on.
			var under_way := false
			for frame in range(8 * 60):
				_drive(_to_sow(), true)
				await physics_frame
				if sow.courtship_step == 1 and sow.activity == &"Walk" and _flat(sow.target - sow.global_position).length() > 2.0 and not sow.stepping_ahead:
					under_way = true
					break
			_drive(Vector3.ZERO, false)
			if not under_way:
				continue
			trials += 1
			var way := _flat(sow.target - sow.global_position).normalized()
			_teleport_boar(sow.global_position + way * ahead)
			for frame in range(4 * 60):
				_drive(_to_sow(), true)
				await physics_frame
				var gap := _distance()
				if gap < nearest:
					nearest = gap
					nearest_at = "from (%.0f, %.0f), %.0f m ahead" % [spot.x, spot.z, ahead]
				if gap < STEP_AHEAD and _flat(sow.velocity).dot(-_to_sow().normalized()) > 1.5:
					charging += 1
			_drive(Vector3.ZERO, false)
	_check(trials == ON_HER_WAY_SPOTS.size() * 2 and nearest >= FLOOR and charging == 0,
		"in step 1, with the boar set on her way on and walking at her, she picks a new way: never within %.1f m, never coming at him faster than 1.5 m/s within %.1f m (%d trials; nearest %.2f m, %s; %d frames coming at him)"
			% [FLOOR, STEP_AHEAD, trials, nearest, nearest_at, charging])
	await _home_again()


## The sow's count of walks her last pass's sweep has picked; 0 on a sow that
## has none, so that the test runs, and fails, against one from before it.
func _swept_walks() -> int:
	var count: Variant = sow.get(&"swept_walks")
	return count if count != null else 0


## Puts her at `spot`, calm, not his, with no courtship under way or waiting,
## as the sow test does.
func _place_sow(spot: Vector3) -> void:
	sow.global_position = _flat(spot) + Vector3.UP * 0.05
	sow.velocity = Vector3.ZERO
	sow.state = WaryAnimal.State.CALM
	sow.running = false
	sow.frightened = false
	sow.steer = Vector3.ZERO
	sow.detour_side = 0.0
	sow.bonded = false
	sow.family_stage = Sow.Family.COUPLE
	sow._set_step(0)
	sow.resume_step = 0
	sow._start_stationary(&"Idle")


## She is put back home with no courtship, and the boar 14 m off.
func _home_again() -> void:
	_drive(Vector3.ZERO, false)
	_place_sow(sow.home.global_position)
	_teleport_boar(sow.home.global_position - _flat(sow.home.global_position).normalized() * 14.0)
	await _physics_frames(20)


## No courtship under way or waiting, where she stands, and the boar 12 m off.
func _fresh() -> void:
	_drive(Vector3.ZERO, false)
	_place_sow(sow.global_position)
	await _stand_off(12.0)
	await _physics_frames(20)


## The boar stands `distance` from her, on the side of her away from the bank.
func _stand_off(distance: float) -> void:
	var inward := -_flat(sow.global_position).normalized()
	_teleport_boar(sow.global_position + inward * distance)
	await _physics_frames(3)


## The boar stands still until she is calm again, then walks up to her until
## the courtship begins or goes on. Returns the distance it did so at, or -1.
func _walk_up(label: String) -> float:
	await _let_her_settle()
	for frame in range(40 * 60):
		_drive(_to_sow(), true)
		await physics_frame
		if sow.courtship_step >= 1:
			var at := _distance()
			_drive(Vector3.ZERO, false)
			return at
	_drive(Vector3.ZERO, false)
	_check(false, "%s, walking up to her begins the courtship (still step %d at %.1f m)" % [label, sow.courtship_step, _distance()])
	return -1.0


## Stands still until she is calm and no courtship is under way; if she is
## far, walks to 12 m of her first.
func _let_her_settle() -> void:
	_drive(Vector3.ZERO, false)
	for frame in range(30 * 60):
		await physics_frame
		if sow.state == WaryAnimal.State.CALM and sow.courtship_step == 0 and frame > 30:
			break
	if _distance() > 16.0:
		for frame in range(30 * 60):
			_drive(_to_sow(), true)
			await physics_frame
			if _distance() < 12.0:
				break
		_drive(Vector3.ZERO, false)
		for frame in range(10 * 60):
			await physics_frame
			if sow.state == WaryAnimal.State.CALM and frame > 30:
				break


## Walks after her as the panel says, forward held at her, until `done` holds
## or `seconds` pass; counts the time he walks in the band, the time out of
## it, and how long she stands still while he walks in it.
func _follow_until(done: Callable, seconds: float) -> bool:
	for frame in range(int(seconds * 60)):
		if done.call():
			_drive(Vector3.ZERO, false)
			return true
		_drive(_to_sow(), true)
		await physics_frame
		var pace := _flat(sow.velocity).length()
		var his := _flat(boar.velocity).length()
		var distance := _distance()
		var in_band := distance >= FOLLOW_NEAR + 0.1 and distance <= FOLLOW_FAR - 0.1
		if sow.courtship_step == 1 and sow.state == WaryAnimal.State.CALM and his > 1.0 and in_band and pace < 0.1:
			still_leading += 1.0 / 60.0
			if still_leading > longest_still:
				longest_still = still_leading
				still_at = sow.global_position
		else:
			still_leading = 0.0
		if his >= 0.5 and his <= 3.0 and in_band:
			band_time += 1.0 / 60.0
		elif band_time > 0.0 and (his < 0.5 or distance < FOLLOW_NEAR - 0.1 or distance > FOLLOW_FAR + 0.1):
			out_time += 1.0 / 60.0
	_drive(Vector3.ZERO, false)
	return done.call()


## Steady tapping, never watching the beat, at TAP_RATES from TAP_PHASES
## after a flick, for 20 s each from a fresh step 2 with the boar standing
## 7 m off: none finishes step 2 (review 015, round 02, finding 1: with
## misses forgiven, a tap every 0.4-0.7 s finished it from every phase in
## 4-7 s; owner decision 5 closes it). Step 2 is begun afresh again after.
func _steady_tapping() -> void:
	await _close_to(7.0, 8.0)
	var finished: Array[String] = []
	var trials := 0
	for rate in TAP_RATES:
		for phase in TAP_PHASES:
			sow._set_step(2)
			await _next_flick()
			await _physics_frames(int(round(phase * 60.0)))
			trials += 1
			var next_tap := 0.0
			for frame in range(20 * 60):
				if frame / 60.0 >= next_tap:
					_key_tap(KEY_E)
					next_tap += rate
				await physics_frame
				if sow.courtship_step != 2:
					finished.append("every %.1f s from %.1f s after a flick: step %d after %.1f s" % [rate, phase, sow.courtship_step, frame / 60.0])
					break
	_check(trials == TAP_RATES.size() * TAP_PHASES.size() and finished.is_empty(),
		"tapping the grunt key steadily, never watching the beat, every %s s from %d phases of the beat, 20 s each, never finishes step 2 (%d trials; %s)"
			% [TAP_RATES, TAP_PHASES.size(), trials, "none finished" if finished.is_empty() else "; ".join(finished)])
	# Irregular tapping, 0.5–1.0 s apart, each trial on its own fixed seed
	# (review 015, round 03: 4 of 6 such trials finished with two misses
	# forgiven).
	var irregular: Array[String] = []
	var gaps := RandomNumberGenerator.new()
	for trial in range(IRREGULAR_TRIALS):
		gaps.seed = 1000 + trial
		sow._set_step(2)
		await _next_flick()
		var next_tap := 0.0
		for frame in range(30 * 60):
			if frame / 60.0 >= next_tap:
				_key_tap(KEY_E)
				next_tap += gaps.randf_range(0.5, 1.0)
			await physics_frame
			if sow.courtship_step != 2:
				irregular.append("trial %d: step %d after %.1f s" % [trial, sow.courtship_step, frame / 60.0])
				break
	sow._set_step(2)
	await _physics_frames(3)
	_check(irregular.is_empty(),
		"tapping the grunt key at random 0.5–1.0 s apart, never watching the beat, %d trials of 30 s, never finishes step 2 (%s)"
			% [IRREGULAR_TRIALS, "none finished" if irregular.is_empty() else "; ".join(irregular)])


## Four grunts on the beat finish step 2; each counts on the panel. The
## second is the pad's B.
func _grunt_to_step_three() -> void:
	await _close_to(7.0, 8.0)
	var counted: Array[int] = []
	for grunt in range(GRUNTS):
		await _grunt_at(0.0, grunt == 1)
		await _physics_frames(3)
		counted.append(_tally().x if sow.courtship_step == 2 else GRUNTS)
	_check(sow.courtship_step == 3 and counted == [1, 2, 3, 4],
		"%d grunts on the beat, in a row, finish step 2 (on the beat after each: %s; step %d)" % [GRUNTS, counted, sow.courtship_step])


## Walks the boar to within `near` of `spot`, re-aimed every frame,
## sidestepping trees.
func _come_to(spot: Vector3, seconds: float, near := 0.35) -> bool:
	for frame in range(int(seconds * 60)):
		var way := _flat(spot - boar.global_position)
		if way.length() < near:
			_drive(Vector3.ZERO, false)
			await _physics_frames(5)
			return true
		_drive(way, true)
		await physics_frame
	_drive(Vector3.ZERO, false)
	return false


## Walks the boar onto the ring, then a step towards her until he faces her,
## as a player does; held up, it backs off and comes again, up to three
## times. Returns where his snout is against her flank, by the test's measure.
func _to_the_ring() -> Vector3:
	var ring: Node3D = sow.get_node("NudgeRing")
	for attempt in range(3):
		for frame in range(15 * 60):
			var way := _flat(ring.global_position - boar.global_position)
			if way.length() < 0.2:
				break
			_drive(way, true)
			await physics_frame
		_drive(Vector3.ZERO, false)
		await _physics_frames(5)
		for frame in range(60):
			if _snout().z > 0.9:
				break
			_drive(_to_sow(), true)
			await physics_frame
		_drive(Vector3.ZERO, false)
		await _physics_frames(10)
		var snout := _snout()
		if snout.y <= NUDGE_REACH - 0.2 and absf(snout.x) <= MIDDLE - 0.1 and snout.z > 0.8:
			return snout
		await _come_to(sow.global_position + _flat(boar.global_position - sow.global_position).normalized() * 4.0, 5.0)
	return _snout()


## Where the ring is, by the test's measure: x, how far along her body from
## her middle; y, how far out from her middle; z, 1 if shown, else 0.
func _ring() -> Vector3:
	var ring: Node3D = sow.get_node("NudgeRing")
	var offset := _flat(ring.global_position - sow.global_position)
	var along := offset.dot(-_flat(sow.global_basis.z).normalized())
	var out := absf(offset.dot(_flat(sow.global_basis.x).normalized()))
	return Vector3(along, out, 1.0 if ring.is_visible_in_tree() else 0.0)


## Walks the boar straight at her middle until its snout is within `reach` of
## her flank by the test's measure.
func _close_in(reach: float, seconds: float) -> bool:
	for frame in range(int(seconds * 60)):
		if _snout().y <= reach:
			_drive(Vector3.ZERO, false)
			await _physics_frames(5)
			return true
		_drive(_to_sow(), true)
		await physics_frame
	_drive(Vector3.ZERO, false)
	return false


## Walks the boar towards her, or away, until it is within `distance` of her
## and more than her step-ahead distance off.
func _close_to(distance: float, seconds: float) -> bool:
	for frame in range(int(seconds * 60)):
		var gap := _distance()
		if gap <= distance and gap > STEP_AHEAD + 0.5:
			_drive(Vector3.ZERO, false)
			await _physics_frames(5)
			return true
		_drive(_to_sow() if gap > distance else -_to_sow(), true)
		await physics_frame
	_drive(Vector3.ZERO, false)
	return false


## Walks the boar to a spot `out` from her middle, square to her flank, then
## straight at her until its snout is within `reach` of her flank. Where a
## trunk throws the approach off her middle, it tries again from her other
## side, up to three times. True once the snout is there, beside her middle
## and facing her.
func _to_her_flank(out: float, reach: float) -> bool:
	var flip := false
	for attempt in range(3):
		await _come_to(_beside_flank(out, flip), 20.0, 0.1)
		await _close_in(reach, 10.0)
		var snout := _snout()
		if snout.y <= reach + 0.2 and absf(snout.x) <= MIDDLE - 0.1 and snout.z > 0.8:
			return true
		flip = not flip
	return false


## Walks the boar to 3.2 m before her head, or behind her tail where a trunk
## stands before her head, then straight at her middle to 1.9 m.
## Retried from her other end, up to three times, until the snout ends well
## off her middle and he faces her.
func _to_her_end() -> void:
	var ahead := -_flat(sow.global_basis.z).normalized()
	var way := ahead
	if not _clear_between(sow.global_position + ahead * 3.2, sow.global_position + ahead * 1.0):
		way = -ahead
	for attempt in range(3):
		await _come_to(sow.global_position + way * 3.2, 20.0, 0.1)
		for frame in range(10 * 60):
			if _distance() <= 1.9:
				break
			_drive(_to_sow(), true)
			await physics_frame
		_drive(Vector3.ZERO, false)
		await _physics_frames(5)
		var snout := _snout()
		if absf(snout.x) > MIDDLE + 0.2 and snout.z > 0.8:
			return
		way = -way


## A spot `out` from her middle, square to her flank: on the boar's side (the
## other, with `flip`) unless a tree or stone stands on the spot or on the
## way from it to her.
func _beside_flank(out: float, flip := false) -> Vector3:
	var side := _flat(sow.global_basis.x).normalized()
	if (_flat(boar.global_position - sow.global_position).dot(side) < 0.0) != flip:
		side = -side
	for way in [side, -side]:
		var spot: Vector3 = sow.global_position + way * out
		if _clear_between(spot, sow.global_position + way * 1.0):
			return spot
	return sow.global_position + side * out


## True if a sphere the boar's width passes from `from` to `to` with no tree
## or stone in the way.
func _clear_between(from: Vector3, to: Vector3) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	var probe := SphereShape3D.new()
	probe.radius = 0.6
	query.shape = probe
	query.collision_mask = 1
	query.transform = Transform3D(Basis(), _flat(from) + Vector3.UP * 0.8)
	query.motion = _flat(to - from)
	return world.get_world_3d().direct_space_state.cast_motion(query)[0] >= 1.0


## The boar's snout against her flank: x, how far along her body from her
## middle; y, how far from her flank (0 inside her); z, how straight he faces
## her.
func _snout() -> Vector3:
	var her_forward := -_flat(sow.global_basis.z).normalized()
	var her_side := _flat(sow.global_basis.x).normalized()
	var boar_forward := -_flat(boar.global_basis.z).normalized()
	var middle := _flat(sow.global_position)
	var snout := _flat(boar.global_position) + boar_forward * SNOUT
	var along := (snout - middle).dot(her_forward)
	var across := absf((snout - middle).dot(her_side))
	var out := maxf(across - FLANK, 0.0)
	var beyond := maxf(absf(along) - MIDDLE, 0.0)
	return Vector3(along, Vector2(out, beyond).length(), boar_forward.dot((middle - _flat(boar.global_position)).normalized()))


# --- Grunts --------------------------------------------------------------------

## Waits for the flick lamp on the panel to light; false if it does not in 2 s.
func _next_flick() -> bool:
	var was := panel.flick_lit()
	for frame in range(150):
		await physics_frame
		var lit := panel.flick_lit()
		if lit and not was:
			return true
		was = lit
	return false


func _grunt_on_beat(pad := false) -> void:
	if await _next_flick():
		_grunt(pad)


## Grunts `offset` seconds after a beat, or before it when negative: the beat
## is the first, by the flick lamp's steady count, after the one last aimed
## at, and far enough ahead to reach it.
func _grunt_at(offset: float, pad := false) -> void:
	var beat_frames := int(round(BEAT * 60.0))
	# No flick seen within the last beat: the count is stale, as after a rush.
	if flick_frame < 0 or frame_count - flick_frame > beat_frames + 5:
		await _next_flick()
	var beat := flick_frame
	while beat <= aimed_beat + beat_frames / 2 or beat + int(round(offset * 60.0)) <= frame_count + 1:
		beat += beat_frames
	aimed_beat = beat
	while frame_count < beat + int(round(offset * 60.0)):
		await physics_frame
	_grunt(pad)


func _grunt(pad: bool) -> void:
	if pad:
		_pad(JOY_BUTTON_B, true)
		_pad(JOY_BUTTON_B, false)
	else:
		_key_tap(KEY_E)


## Grunts on the beat and misses, as the panel's pips show them.
func _tally() -> Vector2i:
	var line := panel.status.text
	var split := line.find("Misses")
	if split < 0:
		return Vector2i(-1, -1)
	return Vector2i(line.substr(0, split).count("•"), line.substr(split).count("•"))


# --- The first-time player -----------------------------------------------------

## A player who has never played: each frame it reads the panel's text for
## what to do and which key does it, doing nothing the panel does not say,
## and in step 2 grunts when the panel's GRUNT lights, answering `reaction`
## frames later. It sees where she is, where the boar is, and the ring on the
## ground; it never reads the sow's state or the courtship's workings. From
## each start it courts her to the couple.
func _first_time_player(index: int, reaction: int) -> void:
	var start: Array = FIRST_STARTS[index]
	var her: Vector3 = sow.home.global_position if start[0] == Vector3.INF else start[0]
	var him: Vector3
	if start[1] == Vector3.INF:
		var side := deg_to_rad(NO_WAY_BOAR_BEARING)
		him = her + Vector3(cos(side), 0.0, sin(side)) * 5.7
	elif start[0] == Vector3.INF:
		him = her + start[1]
	else:
		him = start[1]
	_place_sow(her)
	_teleport_boar(him)
	await _physics_frames(5)
	held_keys.clear()
	first_flash_was = false
	first_press_in = -1
	first_reaction = reaction
	var headings: Array[String] = []
	var bonded_at := -1.0
	for frame in range(int(FIRST_LIMIT * 60)):
		var text := panel.text()
		var heading := panel.heading.text
		if headings.is_empty() or not headings[-1].begins_with(heading):
			headings.append("%s (%.0f s)" % [heading, frame / 60.0])
		if text.contains("She walks with you now"):
			bonded_at = frame / 60.0
			break
		_play_as_first_timer(text)
		await physics_frame
	_drive(Vector3.ZERO, false)
	_release_first_timer_keys()
	_check(bonded_at >= 0.0,
		"a first-time player who reads only the panel and answers GRUNT in %.2f s courts her to the couple from (%.0f, %.0f), the boar at (%.0f, %.0f) (%s; the panel went %s)"
			% [reaction / 60.0, her.x, her.z, him.x, him.z, "in %.0f s" % bonded_at if bonded_at >= 0.0 else "not in %.0f s: '%s'" % [FIRST_LIMIT, panel.text().replace("\n", " / ")],
				" → ".join(headings)])
	if index == 0 and reaction == REACTIONS[0]:
		await _shot("first_timer_couple")
	await _home_again()


## One frame of the first-time player: what the panel says, done.
func _play_as_first_timer(text: String) -> void:
	if text.contains("You are running"):
		_key_tap(_key_named(text, "Press (\\S+)"))
	if text.contains("rest your head"):
		var rest_key := _key_named(text, "hold (\\S+) / hold pad")
		if text.contains("Move back onto the ring"):
			_hold_first_timer_key(rest_key, false)
			_walk_to_the_ring()
		else:
			_drive(Vector3.ZERO, false)
			_hold_first_timer_key(rest_key, true)
		return
	_release_first_timer_keys()
	if text.contains("nudge her flank"):
		var nudge_key := _key_named(text, "(\\S+) / pad \\S+  nudge")
		if text.contains("In reach"):
			_drive(Vector3.ZERO, false)
			if _flat(boar.velocity).length() < 0.1:
				_key_tap(nudge_key)
		elif text.contains("Turn to face her"):
			_drive(_to_sow(), true)
		else:
			_walk_to_the_ring()
		return
	if text.contains("grunt with her"):
		var grunt_key := _key_named(text, "(\\S+) / pad \\S+  grunt")
		var band := RegEx.create_from_string("stay (\\d+)–(\\d+) m from her").search(text)
		var near := float(band.get_string(1)) if band != null else 4.0
		var far := float(band.get_string(2)) if band != null else 9.0
		var distance := _distance()
		if text.contains("Too far") or distance > far - 1.0:
			_drive(_to_sow(), true)
		elif text.contains("Too close") or distance < near:
			_drive(-_to_sow(), true)
		else:
			_drive(Vector3.ZERO, false)
		var lit := panel.grunt_flash_lit()
		if lit and not first_flash_was:
			first_press_in = first_reaction
		first_flash_was = lit
		if first_press_in >= 0:
			first_press_in -= 1
			if first_press_in < 0:
				_key_tap(grunt_key)
		return
	if text.contains("follow her"):
		# Step 1: it walks after her only while the panel says to, and a
		# panel that says to stand has it stand (review 015, finding 3).
		var walk := text.contains("alk after her") and not text.contains("Stand still") and not text.contains("stand still")
		_drive(_to_sow(), walk)
		return
	if text.contains("She is wary") or text.contains("You rushed her"):
		var back := RegEx.create_from_string("more than (\\d+) m").search(text)
		var off := float(back.get_string(1)) if back != null else 8.0
		if _distance() < off + 2.0:
			_drive(-_to_sow(), true)
		else:
			_drive(Vector3.ZERO, false)
		return
	# The sow in sight: walk up to her, if the panel says so; else it stands.
	_drive(_to_sow(), text.contains("Walk up to her") or text.contains("walk up to her"))


## Walks to the ring the player sees on the ground, coming onto it from
## straight out from her, as a person walks round to her side, and on it, a
## step towards her. Walking at the ring from wherever he stood, round the
## trunks beside it, took 153 s on seed 17 (review 015, round 02).
func _walk_to_the_ring() -> void:
	var ring: Node3D = sow.get_node("NudgeRing")
	var at := _flat(ring.global_position)
	var way := at - _flat(boar.global_position)
	if not ring.is_visible_in_tree() or way.length() < 0.25:
		_drive(_to_sow(), true)
		return
	var out := (at - _flat(sow.global_position)).normalized()
	var approach := at + out * 1.5
	if (_flat(boar.global_position) - at).dot(out) < 0.5 and _flat(approach - boar.global_position).length() > 0.4:
		_drive(approach - _flat(boar.global_position), true)
	else:
		_drive(way, true)


## The key a line of the panel names, by `pattern`'s first group.
func _key_named(text: String, pattern: String) -> Key:
	var found := RegEx.create_from_string(pattern).search(text)
	if found == null:
		return KEY_NONE
	return OS.find_keycode_from_string(found.get_string(1))


func _hold_first_timer_key(keycode: Key, down: bool) -> void:
	if held_keys.get(keycode, false) == down:
		return
	held_keys[keycode] = down
	_key(keycode, down)


func _release_first_timer_keys() -> void:
	for keycode in held_keys.keys():
		_hold_first_timer_key(keycode, false)


# --- Watching ------------------------------------------------------------------

func _watch() -> void:
	if sow == null or not sow.is_inside_tree():
		return
	frame_count += 1
	var distance := _distance()
	farthest_out = maxf(farthest_out, _flat(sow.global_position).length())
	if sow.courtship_step == 1 or sow.courtship_step == 2:
		if distance < nearest_early:
			nearest_early = distance
			nearest_early_at = "step %d, frame %d, at (%.1f, %.1f)" % [sow.courtship_step, frame_count, sow.global_position.x, sow.global_position.z]
		if sow.state == WaryAnimal.State.WARY:
			wary_in_court += 1
	elif sow.courtship_step >= 3:
		nearest_late = minf(nearest_late, distance)
	if StringName(boar.animation_player.current_animation) in [&"Attack1", &"Attack2"] and frame_count - attack_pressed_frame > 90:
		stray_attacks += 1
	if panel.size.x > widest_panel:
		widest_panel = panel.size.x
		widest_text = panel.text()
	var lit := panel.flick_lit()
	if lit and not flick_was:
		flick_frame = frame_count
	flick_was = lit
	# In step 1 the bar rises only while he walks in the band, and falls only
	# beyond it.
	var speed := _flat(boar.velocity).length()
	stood = stood + 1.0 / 60.0 if speed < 0.2 else 0.0
	var bar := sow.follow_progress
	if sow.courtship_step == 1 and last_step == 1:
		if bar > last_bar + 0.001:
			# Still in both frames: the sow may see him start a frame before the test.
			if last_stood > 0.05 and stood > 0.05:
				rose_standing += 1
			if minf(distance, last_distance) < FOLLOW_NEAR - 0.2 or maxf(distance, last_distance) > FOLLOW_FAR + 0.2:
				rose_outside += 1
			if speed > 3.2:
				rose_running += 1
		elif bar < last_bar - 0.001 and maxf(distance, last_distance) <= FOLLOW_FAR - 0.2:
			fell_in_band += 1
	last_step = sow.courtship_step
	last_bar = bar
	last_stood = stood
	last_distance = distance


func _note_head() -> void:
	if head_bone < 0:
		return
	var to_boar := boar.global_transform.affine_inverse() * skeleton.global_transform
	var snout := to_boar * (skeleton.get_bone_global_pose(head_bone) * snout_in_head)
	var joint := to_boar * skeleton.get_bone_global_pose(neck_bone).origin
	head_tilt = atan2(snout.y - joint.y, joint.z - snout.z)
	head_forward = -snout.z
	var player: AnimationPlayer = boar.animation_player
	if player == null:
		return
	if player.current_animation != "Idle":
		head_tip = 0.0
		head_push = 0.0
		return
	var slice := clampi(int(player.current_animation_position / player.current_animation_length * IDLE_SLICES), 0, IDLE_SLICES - 1)
	if learning_idle:
		idle_tilt[slice] = head_tilt
		idle_forward[slice] = head_forward
		idle_learnt[slice] = 1
	elif idle_learnt.size() == IDLE_SLICES and idle_learnt[slice] == 1:
		head_tip = head_tilt - idle_tilt[slice]
		head_push = head_forward - idle_forward[slice]


## Learns where the Idle clip holds the head, over a little more than one
## play of the clip, with the boar standing and no gesture.
func _learn_idle() -> void:
	idle_tilt.resize(IDLE_SLICES)
	idle_forward.resize(IDLE_SLICES)
	idle_learnt.resize(IDLE_SLICES)
	idle_learnt.fill(0)
	learning_idle = true
	await _physics_frames(170)
	learning_idle = false
	_check(boar.animation_player.current_animation == "Idle" and idle_learnt.count(1) > IDLE_SLICES * 0.9,
		"the Idle clip's head is learnt, standing (%d of %d slices)" % [idle_learnt.count(1), IDLE_SLICES])


# --- Input ---------------------------------------------------------------------

## Holds or lets go forward, and aims the camera behind the boar along `way`;
## like a player, it sidesteps when a tree holds it up, longer and farther
## round each time it is held up again, trying the other side each time.
func _drive(way: Vector3, go: bool) -> void:
	if go and not moving:
		Input.action_press("move_forward")
		moving = true
		# A new walk: nothing held it up yet.
		stuck_frame = 0
		stuck_count = 0
		sidestep_frames = 0
		stuck_check = boar.global_position
	elif not go and moving:
		Input.action_release("move_forward")
		moving = false
	if not go:
		return
	stuck_frame += 1
	way = _flat(way)
	if sidestep_frames > 0:
		sidestep_frames -= 1
		# Held up again and again, it turns farther, backing out of a pocket.
		way = way.rotated(Vector3.UP, sidestep_sign * PI * (0.5 if stuck_count < 3 else 0.8))
		if sidestep_frames == 0:
			# The next check measures the way gained from here, not from
			# before the sidestep, which led it away.
			stuck_frame = 0
			stuck_check = boar.global_position
	elif stuck_frame % 20 == 0:
		# Held up: it gained less than a third of a walk's way along `way` in
		# the last third of a second, as when sliding along a trunk. The first
		# third of a second of a walk, or after a sidestep, is not judged: the
		# boar is still turning to `way` and getting going.
		var gained := (boar.global_position - stuck_check).dot(way.normalized()) if way.length_squared() > 0.0001 else 0.0
		if stuck_frame <= 20:
			pass
		elif gained < 2.2 * 20.0 / 60.0 * 0.3:
			stuck_count += 1
			sidestep_frames = 30 + 15 * mini(stuck_count, 4)
			sidestep_sign = -sidestep_sign
		else:
			stuck_count = 0
		stuck_check = boar.global_position
	_aim_camera(way)


## Puts the camera straight behind the boar, facing `way`; the boar walks
## relative to the camera, so forward is then `way`.
func _aim_camera(way: Vector3) -> void:
	if way.length_squared() < 0.0001:
		return
	way = way.normalized()
	world.orbit_yaw = atan2(-way.x, -way.z)
	var look := boar.global_position + Vector3.UP * 0.62
	var across: float = cos(world.orbit_pitch) * world.camera_distance
	world.camera.global_position = look + Vector3(sin(world.orbit_yaw) * across,
		sin(world.orbit_pitch) * world.camera_distance, cos(world.orbit_yaw) * across)
	world.camera.look_at(look, Vector3.UP)


func _key(keycode: Key, pressed: bool, echo := false) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.keycode = keycode
	event.pressed = pressed
	event.echo = echo
	Input.parse_input_event(event)


func _pad(button: JoyButton, pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = pressed
	Input.parse_input_event(event)


func _key_tap(keycode: Key) -> void:
	_key(keycode, true)
	_key(keycode, false)


func _attack() -> void:
	attack_pressed_frame = frame_count
	_key_tap(KEY_4)


# --- Helpers -------------------------------------------------------------------

func _says(label: String, words: Array) -> void:
	var text := panel.text()
	var missing := words.filter(func(word: String) -> bool: return not text.contains(word))
	_check(missing.is_empty(), "%s (%s)" % [label, "reads '%s'" % text.replace("\n", " / ") if missing.is_empty() else "missing %s in '%s'" % [missing, text.replace("\n", " / ")]])


func _to_sow() -> Vector3:
	return _flat(sow.global_position - boar.global_position)


func _distance() -> float:
	return _to_sow().length()


func _teleport_boar(spot: Vector3) -> void:
	boar.global_position = _flat(spot) + Vector3.UP * 0.05
	boar.velocity = Vector3.ZERO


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
		push_error("test_courtship: FAIL — " + message)


# --- Frames --------------------------------------------------------------------

func _shot(shot_name: String) -> void:
	if shots_dir == "" or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots_dir.path_join(shot_name + ".png"))
