extends SceneTree
## Plays the courtship through real input: the boar walks and runs by the
## movement action with the camera behind it, as a player steers it, and
## grunts, nudges, rests, runs and attacks by key events. It checks that each
## step completes as described and the four make the couple, with the card;
## that each step's failure works; that holding keys, mashing them and standing
## still never finish it; that the panel names the right step and keys at
## every stage; that the boar's gestures are head movements, never the attack
## clips; and that as a couple she walks with the boar through the wood.
##
##   godot --headless --path . --fixed-fps 60 --script res://tools/test_courtship.gd
##
## Without --headless, `-- --shots=<dir>` saves the panel at every stage: the
## wood, the debug keys, the sow in sight, each step with its instructions,
## after a rush, the card, and the couple walking.

const MAIN_SCENE := "res://scenes/main.tscn"
const SEED := 5105
## The contract's numbers ("F-3, second slice — The courtship" in ROADMAP.md,
## as built), and the first slice's: the test holds its own copies, so a sow
## that drifts from them fails.
const COMFORT := 5.0
const FOLLOW_FAR := 9.0
const FOLLOW_TIME := 15.0
## A boar that has stood still this long is not following her, and the bar
## fills no more until he walks.
const FOLLOW_STAND := 4.0
## Walking towards him this fast or faster, she is not leading him, and the
## bar does not fill.
const LEAD_CLOSING := 0.5
const BEAT := 0.8
const GRUNTS := 4
const MISSES := 3
const NUDGE_REACH := 1.5
const REST_TIME := 3.0
const FLOOR := 2.5
const ALARM := 9.0
## Her quick-boar speed: a boar faster than this within ALARM rushes her.
const QUICK := 3.0
## She runs within this many frames of a boar rushing her: of his coming on
## faster than QUICK within ALARM, or of his attack key. Timed from the rush,
## not from the run key, so a trunk in his way does not count against her
## (review 013, round 04, finding 1: on seed 42 a trunk held him 20 frames).
const RUN_REACTION := 3
const ATTACK_REACTION := 20
## Frames after she runs from an attack made in run mode at which the attack
## clip must still play, run mode already off (review 010, finding 1).
const ATTACK_GOES_ON := 6
## His walk: after a rush has switched run mode off he is never faster.
const WALK := 2.2
const WOOD_RADIUS := 47.0
const BOND_CARD := "She walks with you now."
## How far off a timing may be: the boar's key reaches the game a frame or two
## after the test sends it.
const TIME_SLACK := 0.5
## How far off her reaction may be: the boar closes up to 0.07 m a frame.
const REACTION_SLACK := 0.5
## The follower walks towards her while she is farther than FOLLOW_GO, and
## stops once nearer than FOLLOW_STOP: inside the band, as a player would.
const FOLLOW_STOP := 6.0
const FOLLOW_GO := 7.6
## She leads at a walk: faster than this and she is moving off, slower and
## she has paused.
const LEAD_SLOW := 0.6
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
## The time she has led at a walk with the boar within the band, by the test's
## own measure, since the follow began: not walking towards him, and he not
## stood longer than FOLLOW_STAND.
var band_time := 0.0
## Each physics frame: how long the boar has stood still, and, from the frame
## before, the step, the bar, how long he had stood and how fast she walked
## towards him; and the frames the bar rose in step 1 while she walked
## towards him, or with him stood longer than FOLLOW_STAND.
var stood := 0.0
var last_step := 0
var last_bar := 0.0
var last_stood := 0.0
var last_closing := 0.0
var filled_closing := 0
var filled_standing := 0
## Step 1, whole run: frames with both standing, she calm and not walking,
## him in the band and stood past FOLLOW_STAND, from the third in a row; and
## those without the panel's word that she waits for him to step back.
var waiting_run := 0
var waiting_seen := 0
var waiting_unsaid := 0
var waiting_said := ""
## Once some band time is had, the time out of the band, too far or with her
## moving off, when the sow's progress may drain.
var out_time := 0.0
## The longest she has stood still in step 1, calm, with the follower in the
## band, and where; she should always be leading him on.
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
var nearest_late := INF
var farthest_out := 0.0
var stray_attacks := 0
var attack_pressed_frame := -1000
var frame_count := 0
## Near the edge of the wood with the boar coming from inside it (review 009,
## round 01): 39 m from the centre, on bearings where she once stood still
## for good in step 1, the boar 12 m inward.
const EDGE_BEARINGS: Array[float] = [45.0, 247.5, 337.5, 90.0]
const EDGE_OUT := 39.0
## Seed 5 (2026-09-25): cornered near the edge south of the Wallow, beside
## Beech Hollow, with the boar on her homeward side, she walked on back past a
## boar who never moved, and those walks filled 9.3 s of step 1's bar. The
## check stands him there on every seed.
const CORNER := Vector3(-30.7, 0.0, -21.0)
const CORNER_BOAR := Vector3(-34.3, 0.0, -17.4)
## Pockets at the edge, where she stood still for good on every seed, each
## with the boar standing 5.7 m off: her spot, his, and whether only the
## sweep's second round, which alone ends a walk farther out than she stands
## beyond 45 m, can take her on.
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
## When the test's boar is held up again and again, it sidesteps farther out
## and for longer, and it tries the other way each time.
var stuck_count := 0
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
	await _standing_still_and_crowding()
	await _step_one()
	await _step_two()
	await _step_three()
	await _step_four()
	await _edge_courtships()
	for pocket in EDGE_POCKETS:
		await _edge_pocket(pocket[0], pocket[1], pocket[2])
	await _sweep_grain()
	await _made_to_wait()
	await _the_bond()
	await _as_a_couple()
	_check(longest_still <= LEAD_STILL,
		"in step 1 she always leads him on: with him in the band she never stands still longer than %.0f s (longest %.1f s, at (%.0f, %.0f), %.0f m from the Wallow)"
			% [LEAD_STILL, longest_still, still_at.x, still_at.z, _flat(still_at - sow.home.global_position).length()])
	_check(nearest_early >= FLOOR,
		"in the courtship's first two steps she keeps the first slice's floor: the boar never within %.1f m (nearest %.1f m)" % [FLOOR, nearest_early])
	_check(nearest_late < FLOOR,
		"in steps 3 and 4 she lets him touch her: the boar within %.1f m (nearest %.1f m)" % [FLOOR, nearest_late])
	_check(filled_closing == 0,
		"in step 1 the bar never fills while she walks towards him at %.1f m/s or more, back past him or at him as he comes on (%d frames it rose)" % [LEAD_CLOSING, filled_closing])
	_check(filled_standing == 0,
		"in step 1 the bar never fills once he has stood still longer than %.0f s (%d frames it rose)" % [FOLLOW_STAND, filled_standing])
	_check(waiting_unsaid == 0 and waiting_seen > 0,
		"in step 1, while both stand with him in the band and he has stood longer than %.0f s, the panel says she waits for him to move and to step back, not to walk after her (%d of %d frames without it%s)"
			% [FOLLOW_STAND, waiting_unsaid, waiting_seen, "; last read '%s'" % waiting_said if waiting_said != "" else ""])
	_check(stray_attacks == 0,
		"grunting, nudging and resting never play an attack clip (%d frames of one with no attack key pressed)" % stray_attacks)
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
	_says("with the sow in sight and not yet courted, the panel says to walk, not run, and get close", ["A sow", "Walk, don't run", "within about 5 m", "WASD / left stick", "Space / let go of RT"])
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
## her do, and the panel says he is following her; put back into run mode, he
## is warned again. Once he stops and she settles, the panel says she is
## calm, and walking up begins the courtship again.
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
	var began := false
	var said_following := false
	var after_rush := ""
	for frame in range(600):
		_drive(_to_sow(), true)
		await physics_frame
		fastest = maxf(fastest, _flat(boar.velocity).length())
		warned = warned or panel.text().contains("You are running")
		began = began or sow.courtship_step != 0
		said_following = said_following or panel.text().contains("You are following her")
		if frame == 3:
			after_rush = panel.text()
	_check(fastest <= WALK + 0.05,
		"after the rush, with forward still held at her, he walks, not runs: never faster than his %.1f m/s walk (fastest %.2f m/s)" % [WALK, fastest])
	_check(not after_rush.contains("You are running") and after_rush.contains("You rushed her") and after_rush.contains("You walk again")
			and after_rush.contains("Stop following her") and after_rush.contains("stay back"),
		"after the rush, the running warning is gone, and the rush notice says he walks again, to stop following her and stay back (%s)"
			% after_rush.replace("\n", " / "))
	var text := panel.text()
	_check(not began and not warned and sow.state == WaryAnimal.State.WARY and said_following and text.contains("You walk again"),
		"walking after her for 10 s, she stays wary and no courtship begins; the panel says he is following her and walks again, and never that he is running (%s)"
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
	_check(calm_at >= 0 and sow.state == WaryAnimal.State.CALM,
		"once he stops, the panel says she is calm and to walk up (%s)" % ("after %.1f s" % (calm_at / 60.0) if calm_at >= 0 else "not in 30 s"))
	await _shot("panel_calm_again")
	var at := -1.0
	for frame in range(40 * 60):
		_drive(_to_sow(), true)
		await physics_frame
		if sow.courtship_step == 1:
			at = _distance()
			break
	_drive(Vector3.ZERO, false)
	_check(at >= 0.0 and absf(at - COMFORT) <= REACTION_SLACK,
		"then walking up to her begins the courtship again, at her comfort distance of %.0f m (%s)" % [COMFORT, "at %.1f m" % at if at >= 0.0 else "never"])
	await _let_her_settle()


## A boar that walks up begins the courtship; one that then stands still, or
## one that walks straight at her with forward held, never finishes step 1.
func _standing_still_and_crowding() -> void:
	await _stand_still("")
	await _let_her_settle()
	_place_sow(CORNER)
	_teleport_boar(CORNER + (CORNER_BOAR - CORNER).normalized() * 8.0)
	# On the gate's seed she walks back past him and walks on in the band
	# there, so both panel checks see held frames (review 012, finding 1).
	await _stand_still(" cornered near the edge with him on her homeward side", run_seed == SEED)
	await _let_her_settle()
	var started := await _walk_up("walking at her")
	var best := 0.0
	var moved_off := false
	for frame in range(30 * 60):
		_drive(_to_sow(), true)
		await physics_frame
		moved_off = moved_off or sow.state == WaryAnimal.State.WARY
		best = maxf(best, panel.progress.value if panel.mode == &"follow" else 0.0)
	_drive(Vector3.ZERO, false)
	# Walking in across the band while she walks across his way is following
	# until he is within her comfort distance: no more than that one walk-in,
	# (FOLLOW_FAR - COMFORT) / WALK, 1.8 s (seed 4 put her across his way at
	# the edge: 1.4 s).
	var walk_in := (FOLLOW_FAR - COMFORT) / WALK
	_check(started >= 0.0 and moved_off and sow.courtship_step <= 1 and best < walk_in,
		"a boar that holds forward straight at her for 30 s crowds her: she moves off, and step 1 gets nowhere, no more than one walk-in across the band, %.1f s (step %d, the bar at most %.1f s)" % [walk_in, sow.courtship_step, best])
	await _let_her_settle()


## Walks up until the courtship begins, then stands still for 40 s: the bar
## fills for no more than FOLLOW_STAND, she loses interest, and while the bar
## holds with her walking in the band the panel says why: she walks back past
## him, or standing still is not following. With `must_hold`, each of those
## must have come at least once, so the panel checks are not empty.
func _stand_still(where: String, must_hold := false) -> void:
	var started := await _walk_up("standing still" + where)
	var best := 0.0
	var held := 0
	var unsaid := 0
	var back := 0
	var unsaid_back := 0
	# Frames in a row each has held: the panel is drawn after the frame, and
	# the sow reads the boar a frame apart from the test, so each is judged
	# from its third frame on.
	var held_run := 0
	var back_run := 0
	for frame in range(40 * 60):
		await physics_frame
		best = maxf(best, panel.progress.value if panel.mode == &"follow" else 0.0)
		var distance := _distance()
		if sow.courtship_step == 1 and sow.state == WaryAnimal.State.CALM and sow.activity == &"Walk" \
				and distance >= COMFORT + 0.1 and distance <= FOLLOW_FAR - 0.1:
			var closing := _closing()
			back_run = back_run + 1 if closing >= LEAD_CLOSING + 0.2 else 0
			held_run = held_run + 1 if closing < LEAD_CLOSING - 0.2 and stood > FOLLOW_STAND + 0.1 else 0
			if back_run >= 3:
				back += 1
				if not panel.text().contains("She walks back past you"):
					unsaid_back += 1
			if held_run >= 3:
				held += 1
				if not panel.text().contains("Standing still is not following"):
					unsaid += 1
		else:
			back_run = 0
			held_run = 0
		if sow.courtship_step >= 2:
			break
	_check(started >= 0.0 and sow.courtship_step <= 1 and best <= FOLLOW_STAND + TIME_SLACK,
		"a boar that walks up and then stands still%s for 40 s fills step 1's bar for no more than %.0f s (step %d, the bar at most %.1f s)"
			% [where, FOLLOW_STAND, sow.courtship_step, best])
	_check(sow.courtship_step == 0,
		"standing still%s, she loses interest and the courtship is over (step %d)" % [where, sow.courtship_step])
	_check(unsaid == 0 and (held > 0 or not must_hold),
		"standing still%s, while she walks on in the band and the bar holds, the panel says standing still is not following (%d of %d frames without it)"
			% [where, unsaid, held])
	_check(unsaid_back == 0 and (back > 0 or not must_hold),
		"standing still%s, while she walks back towards him in the band and the bar holds, the panel says she walks back past him (%d of %d frames without it)"
			% [where, unsaid_back, back])


# --- Step 1 --------------------------------------------------------------------

## Begins it by walking up; follows her; crowding her and falling behind each
## drain the bar without emptying it at once; then a run at her ends it.
## Begun again, a drain-free follow finishes the step after FOLLOW_TIME.
func _step_one() -> void:
	var start := await _walk_up("the first courtship")
	_check(start >= 0.0 and absf(start - COMFORT) <= REACTION_SLACK,
		"the courtship begins when the walking boar comes within her comfort distance of %.0f m (at %.1f m)" % [COMFORT, start])
	_says("step 1: the panel says to follow her, with its keys and the band, and opens by saying it has begun rather than that he is too close",
		["Courtship 1 of 4", "follow her", "5–9 m", "WASD / left stick", "let go", "don't run", "The courtship has begun"])
	_check(not panel.text().contains("Too close"), "step 1 does not open with 'Too close' (%s)" % panel.status.text)
	await _follow_until(func() -> bool: return panel.progress.value >= 8.0, 60.0)
	_check(panel.mode == &"follow" and panel.progress.value >= 8.0,
		"following her in the band fills step 1's bar (%.1f s of %.0f)" % [panel.progress.value, FOLLOW_TIME])
	_says("following well, the panel says so", ["Good"])
	await _shot("step1_follow")
	# Too close: from where the follower stops, near the band's inner edge,
	# forward held straight at her until she moves off, and 2 s more.
	await _follow_until(func() -> bool: return _distance() <= FOLLOW_STOP + 0.5 and sow.state == WaryAnimal.State.CALM, 20.0)
	var before := -1.0
	var said_close := false
	var lowest := INF
	var crowded := 0
	for frame in range(10 * 60):
		_drive(_to_sow(), true)
		await physics_frame
		if sow.state == WaryAnimal.State.WARY:
			if before < 0.0:
				before = panel.progress.value
			crowded += 1
			said_close = said_close or panel.text().contains("Too close")
			lowest = minf(lowest, panel.progress.value)
			if crowded == 120:
				break
	_drive(Vector3.ZERO, false)
	_check(crowded == 120 and said_close and lowest < before - 1.0 and lowest > 0.0 and sow.courtship_step == 1,
		"following too close, she moves off and the bar drains without emptying at once: %.1f s to %.1f s in 2 s, the panel saying 'Too close' (%s)" % [before, lowest, "said" if said_close else "never said"])
	# Too far: he stands while she walks on.
	await _follow_until(func() -> bool: return panel.progress.value >= 6.0 and sow.state == WaryAnimal.State.CALM, 60.0)
	before = -1.0
	var said_far := false
	lowest = INF
	var beyond := 0
	for frame in range(20 * 60):
		await physics_frame
		if _distance() > FOLLOW_FAR:
			if before < 0.0:
				before = panel.progress.value
			beyond += 1
			said_far = said_far or panel.text().contains("Too far")
			lowest = minf(lowest, panel.progress.value)
			if beyond == 120:
				break
	_check(beyond == 120 and said_far and lowest < before - 1.0 and lowest > 0.0 and sow.courtship_step == 1,
		"following too far drains the bar without emptying it at once: %.1f s to %.1f s in 2 s beyond %.0f m, the panel saying 'Too far' (%s)" % [before, lowest, FOLLOW_FAR, "said" if said_far else "never said"])
	await _shot("step1_too_far")
	await _follow_until(func() -> bool: return panel.progress.value >= 4.0 and _distance() <= FOLLOW_GO, 60.0)
	await _rush_by_running("step 1")
	await _let_her_settle()
	await _walk_up("after the rush in step 1")
	band_time = 0.0
	out_time = 0.0
	var reached := await _follow_until(func() -> bool: return sow.courtship_step == 2, 90.0)
	_check(reached and band_time >= FOLLOW_TIME - TIME_SLACK and band_time <= FOLLOW_TIME + TIME_SLACK + out_time,
		"followed within the band, step 1 is done after %.0f s of her leading with him %.0f–%.0f m off, plus any time he lost out of the band (%.1f s by the test's count, %.1f s out of it)" % [FOLLOW_TIME, COMFORT, FOLLOW_FAR, band_time, out_time])


# --- Step 2 --------------------------------------------------------------------

## Her ears flick on a steady beat, lit on the panel and over her head; standing
## still and holding the grunt key do not finish it; two misses do not end it;
## three in a row send her back to step 1; then an attack ends it.
func _step_two() -> void:
	_says("step 2: the panel says to grunt on her ear flicks, with the keys", ["Courtship 2 of 4", "grunt", "ears flick", "E / pad B", "Misses"])
	var flicks: Array[int] = []
	var marker_shown := true
	var was := panel.flick_lit()
	for frame in range(5 * 60):
		await physics_frame
		var lit := panel.flick_lit()
		if lit and not was:
			flicks.append(frame)
			marker_shown = marker_shown and sow.get_node("EarFlick").visible
		was = lit
	var steady := flicks.size() >= 5
	for index in range(1, flicks.size()):
		steady = steady and absf((flicks[index] - flicks[index - 1]) / 60.0 - BEAT) <= 0.05
	_check(steady and marker_shown,
		"her ears flick every %.1f s, lit on the panel and marked over her head (%d flicks, frames %s)" % [BEAT, flicks.size(), flicks])
	_check(sow.courtship_step == 2,
		"standing still, with no grunt, for 5 s does not finish step 2 (step %d)" % sow.courtship_step)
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
	# Grunts from beyond 9 m: she does not hear them.
	for frame in range(4 * 60):
		if _distance() > FOLLOW_FAR + 0.8:
			break
		_drive(-_to_sow(), true)
		await physics_frame
	_drive(Vector3.ZERO, false)
	await _physics_frames(10)
	var far_from := _distance()
	var far_before := _tally()
	for grunt in range(3):
		await _grunt_on_beat()
	await _physics_frames(3)
	var far_after := _tally()
	var unheard := panel.text().contains("cannot hear you")
	_check(sow.courtship_step == 2 and far_from > FOLLOW_FAR and far_after.x == 0 and far_after.y == far_before.y and unheard,
		"three grunts on her flicks from %.1f m, beyond %.0f m, are not heard: none counts, and the panel says she cannot hear him (%s, then %s)"
			% [far_from, FOLLOW_FAR, far_before, far_after])
	await _close_to(7.0, 5.0)
	# Two misses, then one on the beat: the row of misses breaks.
	for miss in range(2):
		await _grunt_off_beat()
	await _physics_frames(3)
	var two_misses := _tally()
	await _grunt_on_beat()
	await _physics_frames(3)
	var then_hit := _tally()
	_check(sow.courtship_step == 2 and two_misses.y == 2 and then_hit == Vector2i(1, 0),
		"two grunts off the beat are two misses and leave her in step 2, and one on the beat clears them (%s, then %s)" % [two_misses, then_hit])
	await _shot("step2_grunt_miss")
	# Two grunts on one flick, 0.05 s apart: the first is on the beat, the
	# second a miss that breaks the row.
	await _grunt_on_beat()
	await _physics_frames(3)
	var first := _tally()
	_key_tap(KEY_E)
	await _physics_frames(3)
	var second := _tally()
	_check(first == Vector2i(2, 0) and second == Vector2i(0, 1),
		"a second grunt on the same flick counts as a miss, not a second beat (%s, then %s)" % [first, second])
	await _grunt_on_beat()
	for miss in range(MISSES):
		await _grunt_off_beat()
	await _physics_frames(3)
	_check(sow.courtship_step == 1,
		"three grunts off the beat in a row send her back to step 1 (step %d)" % sow.courtship_step)
	await _follow_until(func() -> bool: return sow.courtship_step == 2, 90.0)
	for hit in range(2):
		await _grunt_on_beat()
	await _next_flick()
	await _shot("step2_grunt")
	await _rush_by_attacking("step 2")
	await _let_her_settle()


# --- Step 3 --------------------------------------------------------------------

## Mashing the grunt key sends her back to step 1; four on the beat finish step
## 2; in step 3 a nudge out of reach, a nudge at her head, and the nudge key
## held while walking up to her flank all do nothing; then a run at her ends
## it.
func _step_three() -> void:
	await _walk_up("the third courtship")
	await _follow_until(func() -> bool: return sow.courtship_step == 2, 90.0)
	# Mashing from a flick on, so that the first grunts land on the beat.
	await _next_flick()
	var reached_three := false
	for frame in range(3 * 60):
		if frame % 3 == 0:
			_key_tap(KEY_E)
		await physics_frame
		reached_three = reached_three or sow.courtship_step >= 3
	_check(not reached_three and sow.courtship_step == 1,
		"mashing the grunt key twenty times a second, from a flick on, never finishes step 2 and sends her back to step 1 (step %d)" % sow.courtship_step)
	await _follow_until(func() -> bool: return sow.courtship_step == 2, 90.0)
	# Walking straight at her while she stands in step 2: she lets him no
	# nearer than the first slice's floor, walks off, and it is back to step 1.
	var nearest := INF
	var moved_off := false
	for frame in range(6 * 60):
		_drive(_to_sow(), true)
		await physics_frame
		nearest = minf(nearest, _distance())
		moved_off = moved_off or sow.state == WaryAnimal.State.WARY
		if moved_off and sow.courtship_step == 1:
			break
	_drive(Vector3.ZERO, false)
	_check(moved_off and sow.courtship_step == 1 and nearest >= FLOOR,
		"walking straight at her in step 2, she lets him no nearer than %.1f m, walks off, and it is back to step 1 (nearest %.1f m, step %d)"
			% [FLOOR, nearest, sow.courtship_step])
	# Back in step 1, the panel does not say the courtship has begun (review
	# 009, round 02, finding 3).
	await _physics_frames(2)
	var fell_back := panel.text()
	_check(fell_back.contains("Back to step 1") and not fell_back.contains("has begun"),
		"back in step 1 from step 2, the panel says so, not that the courtship has begun (reads '%s')" % fell_back.replace("\n", " / "))
	await _let_her_settle_in_step_one()
	await _follow_until(func() -> bool: return sow.courtship_step == 2, 90.0)
	await _grunt_to_step_three()
	var step_three := panel.text()
	_check(step_three.contains("Courtship 3 of 4") and step_three.contains("nudge her flank") and step_three.contains("F / pad Y")
			and (step_three.contains("Come closer") or step_three.contains("Move to her side") or step_three.contains("Turn to face her")),
		"step 3: the panel says to nudge her flank, with the keys, and what is wrong with where he stands (reads '%s')" % step_three.replace("\n", " / "))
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
	await _shot("step3_nudge")
	await _rush_by_running("step 3")
	await _let_her_settle()


# --- Step 4 --------------------------------------------------------------------

## A nudge at her flank begins step 4; tapping the key, holding it too short,
## and holding it out of reach do not finish it; then an attack ends it.
func _step_four() -> void:
	await _to_step_four("the fourth courtship")
	_says("step 4: the panel says to hold the nudge key and keep still, with the keys", ["Courtship 4 of 4", "rest your head", "hold F / hold pad Y", "don't move"])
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
	# Holding the key while inching in towards her middle, a step every third
	# of a second: he never stands still, so the rest never builds.
	_key(KEY_F, true)
	var inching_bar := 0.0
	for frame in range(int((REST_TIME + 0.5) * 60)):
		_drive(_to_sow(), frame % 20 == 0)
		await physics_frame
		inching_bar = maxf(inching_bar, panel.progress.value)
	_drive(Vector3.ZERO, false)
	_key(KEY_F, false)
	await _physics_frames(10)
	_check(not sow.bonded and sow.courtship_step == 4 and inching_bar < 1.0,
		"holding the key for %.1f s while inching in towards her does not finish step 4: the bar never reaches 1 s (at most %.1f s)"
			% [REST_TIME + 0.5, inching_bar])
	var from := boar.global_position
	await _come_to(sow.global_position + (boar.global_position - sow.global_position).normalized() * 4.5, 10.0)
	_key(KEY_F, true)
	await _physics_frames(int((REST_TIME + 1.0) * 60))
	_key(KEY_F, false)
	_check(not sow.bonded and sow.courtship_step == 4,
		"holding the key for %.0f s, %.1f m from her, out of reach, does nothing (step %d)" % [REST_TIME + 1.0, _distance(), sow.courtship_step])
	await _come_to(from, 10.0)
	await _rush_by_attacking("step 4", true)
	await _let_her_settle()


# --- The bond ------------------------------------------------------------------

## The four steps played through: she stands for the boar resting his head,
## and they are a couple, with the card.
func _the_bond() -> void:
	# The last courtship is finished on the pad: Y nudges, and Y held rests.
	await _to_step_four("the last courtship, on the pad", true)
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
		"holding the pad's Y %.0f s, still, beside her flank, makes them a couple (after %.2f s)" % [REST_TIME, held / 60.0])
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


# --- Rushing -------------------------------------------------------------------

## The boar runs at her: she runs, the courtship is over and starts again from
## step 1, and the panel says why.
func _rush_by_running(label: String) -> void:
	var step := sow.courtship_step
	_key_tap(KEY_3)
	var quick_at := -1
	var ran_at := -1
	for frame in range(180):
		_drive(_to_sow(), true)
		await physics_frame
		if quick_at < 0 and _flat(boar.velocity).length() > QUICK and _distance() < ALARM:
			quick_at = frame
		if sow.running:
			ran_at = frame
			break
	_drive(Vector3.ZERO, false)
	_key_tap(KEY_SPACE)
	var how := "running at her, faster than %.0f m/s within %.0f m%s," % [QUICK, ALARM, "" if quick_at >= 0 else " (he never did)"]
	await _rushed(label, step, how, ran_at - quick_at if quick_at >= 0 and ran_at >= 0 else -1, RUN_REACTION)


## The boar attacks where it stands: she runs, and the courtship starts again.
## With `in_run_mode`, he has pressed 3 first, standing: the scare switches
## run mode off, and the attack clip plays on, not cut short as Space would.
func _rush_by_attacking(label: String, in_run_mode := false) -> void:
	var step := sow.courtship_step
	if in_run_mode:
		_key_tap(KEY_3)
		await _physics_frames(2)
	var was_run_mode: bool = boar.is_run_mode()
	_attack()
	var ran_at := -1
	for frame in range(60):
		await physics_frame
		if sow.running and ran_at < 0:
			ran_at = frame
			break
	var distance := _distance()
	if in_run_mode:
		await _physics_frames(ATTACK_GOES_ON)
		var clip := StringName(boar.animation_player.current_animation)
		_check(was_run_mode and ran_at >= 0 and not boar.is_run_mode() and boar.is_attacking() and clip == &"Attack1",
			"in %s, attacking in run mode, the scare switches run mode off without cutting the attack short: %d frames after she runs, run mode is %s and '%s' plays (run mode was %s before)"
				% [label, ATTACK_GOES_ON, "on" if boar.is_run_mode() else "off", clip, "on" if was_run_mode else "off"])
	await _rushed(label, step, "attacking %.1f m from her%s" % [distance, " in run mode" if in_run_mode else ""], ran_at, ATTACK_REACTION)


func _rushed(label: String, step: int, how: String, ran_at: int, within: int) -> void:
	await _physics_frames(3)
	_check(step >= 1 and ran_at >= 0 and ran_at <= within and sow.courtship_step == 0,
		"in %s (it was step %d), %s makes her run within %d frames%s, and the courtship is over (step %d)"
			% [label, step, how, within, " (after %d)" % ran_at if ran_at >= 0 else " — she never ran", sow.courtship_step])
	_says("after a rush in %s, the panel says why she left, that it starts again, and to stop following her and stay back" % label,
		["You rushed her", "she is wary", "frightened her", "starts again from step 1", "Stop following her", "stay back", "walk up to her gently"])
	if label == "step 1":
		await _shot("rushed")


# --- Getting there -------------------------------------------------------------

## Waits, standing, until she leads again in step 1 after moving off.
func _let_her_settle_in_step_one() -> void:
	for frame in range(20 * 60):
		await physics_frame
		if sow.state == WaryAnimal.State.CALM and frame > 30:
			break


## Near the edge of the wood, with the boar coming from inside it: from each
## start the courtship begins, step 1 is done, and she never stands still
## with him in the band (the check at the end of the run).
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
		_drive(Vector3.ZERO, false)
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
			"near the edge, from (%.0f, %.0f) with the boar coming from inside the wood, step 1 is done (%s) and she never stands still with him in the band longer than %.0f s (longest %.1f s, at (%.1f, %.1f), %.1f m from the centre)"
				% [out.x * EDGE_OUT, out.z * EDGE_OUT, "after %.1f s of leading" % band_time if done else "not in 90 s", LEAD_STILL, longest_still, still_at.x, still_at.z, _flat(still_at).length()])
		if still_before >= longest_still:
			longest_still = still_before
			still_at = still_at_before
	# Back home for the last courtship.
	_place_sow(sow.home.global_position)
	_teleport_boar(sow.home.global_position - _flat(sow.home.global_position).normalized() * 14.0)
	await _physics_frames(20)


## In a pocket at the edge, with the boar standing just outside her comfort
## distance where no walk-up would put him, the courtship begun there: her
## first walk is the sweep's (and, where only its second round can take her
## on, ends farther out than she stands); step 1 is done with the test's
## follower; and she never stands still with him in the band.
func _edge_pocket(spot: Vector3, him: Vector3, round_two: bool) -> void:
	_place_sow(spot)
	_teleport_boar(him)
	await _physics_frames(3)
	var standing_out := _flat(sow.global_position).length()
	var swept_before := _swept_walks()
	sow._begin_courtship()
	var first_end := -1.0
	for frame in range(30):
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
		"in the pocket at the edge, at (%.1f, %.1f) with trunks by her and the boar %.1f m off, she walks on: step 1 is done (%s) and she never stands still with him in the band longer than %.0f s (longest %.1f s, at (%.1f, %.1f), %.1f m from the centre)"
			% [spot.x, spot.z, spot.distance_to(him), "after %.1f s of leading" % band_time if done else "not in 90 s", LEAD_STILL, longest_still, still_at.x, still_at.z, _flat(still_at).length()])
	if still_before >= longest_still:
		longest_still = still_before
		still_at = still_at_before
	_place_sow(sow.home.global_position)
	_teleport_boar(sow.home.global_position - _flat(sow.home.global_position).normalized() * 14.0)
	await _physics_frames(20)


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
	_place_sow(sow.home.global_position)
	_teleport_boar(sow.home.global_position - _flat(sow.home.global_position).normalized() * 14.0)
	await _physics_frames(20)


## Where no way on keeps her comfort distance of him, as at (-46, 0), she
## waits until he moves (review 013, round 04, finding 4; the census left that
## one spot open). No start in the run stands her so, so here her own pause
## holds her 8 s, in the open, with him standing 7 m off: once he has stood
## past FOLLOW_STAND, the whole run's check wants the panel to say she waits
## for him and to step back. Her stand is the test's doing, so it is left out
## of the whole run's standing check.
func _made_to_wait() -> void:
	var still_before := longest_still
	var still_at_before := still_at
	_place_sow(sow.home.global_position)
	await _stand_off(7.0)
	var seen_before := waiting_seen
	sow._begin_courtship()
	sow._pause(8.0)
	await _physics_frames(8 * 60)
	_check(waiting_seen - seen_before >= 180,
		"made to wait by her own pause 8 s, with him standing 7 m off, she stands with him in the band at least 3 s after he has stood past %.0f s, for the panel check (%.1f s)"
			% [FOLLOW_STAND, (waiting_seen - seen_before) / 60.0])
	longest_still = still_before
	still_at = still_at_before
	_place_sow(sow.home.global_position)
	_teleport_boar(sow.home.global_position - _flat(sow.home.global_position).normalized() * 14.0)
	await _physics_frames(20)


## The sow's count of walks her last pass's sweep has picked; 0 on a sow that
## has none, so that the test runs, and fails, against one from before it.
func _swept_walks() -> int:
	var count: Variant = sow.get(&"swept_walks")
	return count if count != null else 0


## Puts her at `spot`, calm, with no courtship under way, as the sow test does.
func _place_sow(spot: Vector3) -> void:
	sow.global_position = _flat(spot) + Vector3.UP * 0.05
	sow.velocity = Vector3.ZERO
	sow.state = WaryAnimal.State.CALM
	sow.running = false
	sow.steer = Vector3.ZERO
	sow.detour_side = 0.0
	sow._set_step(0)
	sow._start_stationary(&"Idle")


## The boar stands `distance` from her, on the side of her away from the bank.
func _stand_off(distance: float) -> void:
	var inward := -_flat(sow.global_position).normalized()
	_teleport_boar(sow.global_position + inward * distance)
	await _physics_frames(3)


## The boar stands still until she is calm again, then walks up to her until
## the courtship begins. Returns the distance it began at, or -1.
func _walk_up(label: String) -> float:
	await _let_her_settle()
	for frame in range(40 * 60):
		_drive(_to_sow(), true)
		await physics_frame
		if sow.courtship_step == 1:
			var at := _distance()
			_drive(Vector3.ZERO, false)
			return at
	_drive(Vector3.ZERO, false)
	_check(false, "%s, walking up to her begins the courtship (still step %d at %.1f m)" % [label, sow.courtship_step, _distance()])
	return -1.0


## Stands still until she is calm and no courtship is under way (one left
## over lapses once he stays out of the band); if she is far, walks to 12 m
## of her first.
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


## Follows her as a player does, walking while she is more than FOLLOW_GO off
## and stopping within FOLLOW_STOP, and standing while she moves off, as the
## panel says, until `done` holds or `seconds` pass.
func _follow_until(done: Callable, seconds: float) -> bool:
	var going := false
	for frame in range(int(seconds * 60)):
		if done.call():
			_drive(Vector3.ZERO, false)
			return true
		var distance := _distance()
		if _flat(sow.velocity).length() >= LEAD_FAST:
			going = false
		elif going and distance < FOLLOW_STOP:
			going = false
		elif not going and distance > FOLLOW_GO:
			going = true
		_drive(_to_sow(), going)
		await physics_frame
		var pace := _flat(sow.velocity).length()
		distance = _distance()
		if sow.courtship_step == 1 and sow.state == WaryAnimal.State.CALM and pace < 0.1 and distance >= COMFORT and distance <= FOLLOW_FAR:
			still_leading += 1.0 / 60.0
			if still_leading > longest_still:
				longest_still = still_leading
				still_at = sow.global_position
		else:
			still_leading = 0.0
		if pace > LEAD_SLOW and pace < LEAD_FAST and distance >= COMFORT and distance <= FOLLOW_FAR:
			if _closing() < LEAD_CLOSING and stood <= FOLLOW_STAND:
				band_time += 1.0 / 60.0
		elif band_time > 0.0 and (distance > FOLLOW_FAR or pace >= LEAD_FAST):
			out_time += 1.0 / 60.0
	_drive(Vector3.ZERO, false)
	return done.call()


## Four grunts on the beat finish step 2; each counts on the panel.
func _grunt_to_step_three() -> void:
	var counted: Array[int] = []
	for grunt in range(GRUNTS):
		# The second grunt is the pad's B.
		await _grunt_on_beat(grunt == 1)
		await _physics_frames(3)
		counted.append(_tally().x if sow.courtship_step == 2 else GRUNTS)
	_check(sow.courtship_step == 3 and counted == [1, 2, 3, 4],
		"%d grunts on her ear flicks, in a row, finish step 2 (on the beat after each: %s; step %d)" % [GRUNTS, counted, sow.courtship_step])


## From walking up to her through a nudge at her flank, measured by the test's
## own geometry, and a check that the nudge pushed the boar's head forward.
func _to_step_four(label: String, pad := false) -> void:
	await _walk_up(label)
	await _follow_until(func() -> bool: return sow.courtship_step == 2, 90.0)
	await _grunt_to_step_three()
	await _to_her_flank(3.2, 0.7)
	await _physics_frames(10)
	var snout := _snout()
	if pad:
		_pad(JOY_BUTTON_Y, true)
		_pad(JOY_BUTTON_Y, false)
	else:
		_key_tap(KEY_F)
	var pushed := -INF
	for frame in range(30):
		await process_frame
		pushed = maxf(pushed, head_push)
	_check(sow.courtship_step == 4 and snout.y <= NUDGE_REACH and absf(snout.x) <= MIDDLE,
		"%s: a nudge with his snout %.1f m from her flank, %.1f m along from her middle, begins step 4 (step %d)" % [label, snout.y, snout.x, sow.courtship_step])
	_check(pushed >= HEAD_PUSH, "a nudge pushes the boar's head forward: %.2f m beyond where the Idle clip holds it" % pushed)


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


## Walks the boar straight at her middle until it is within `distance` of her.
func _close_to(distance: float, seconds: float) -> bool:
	for frame in range(int(seconds * 60)):
		if _distance() <= distance:
			_drive(Vector3.ZERO, false)
			await _physics_frames(5)
			return true
		_drive(_to_sow(), true)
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
		await _close_to(1.9, 10.0)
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
	for frame in range(120):
		await physics_frame
		var lit := panel.flick_lit()
		if lit and not was:
			return true
		was = lit
	return false


func _grunt_on_beat(pad := false) -> void:
	if await _next_flick():
		if pad:
			_pad(JOY_BUTTON_B, true)
			_pad(JOY_BUTTON_B, false)
		else:
			_key_tap(KEY_E)


## Half a beat after a flick, as far from the beat as a grunt can be.
func _grunt_off_beat() -> void:
	await _next_flick()
	await _physics_frames(int(BEAT * 0.5 * 60))
	_key_tap(KEY_E)


## Grunts on the beat and misses, as the panel's pips show them.
func _tally() -> Vector2i:
	var line := panel.status.text
	var split := line.find("Misses")
	if split < 0:
		return Vector2i(-1, -1)
	return Vector2i(line.substr(0, split).count("●"), line.substr(split).count("●"))


# --- Watching ------------------------------------------------------------------

func _watch() -> void:
	if sow == null or not sow.is_inside_tree():
		return
	frame_count += 1
	farthest_out = maxf(farthest_out, _flat(sow.global_position).length())
	if sow.courtship_step == 1 or sow.courtship_step == 2:
		nearest_early = minf(nearest_early, _distance())
	elif sow.courtship_step >= 3:
		nearest_late = minf(nearest_late, _distance())
	if StringName(boar.animation_player.current_animation) in [&"Attack1", &"Attack2"] and frame_count - attack_pressed_frame > 90:
		stray_attacks += 1
	# In step 1 the bar rises only while she leads him and he follows.
	stood = stood + 1.0 / 60.0 if _flat(boar.velocity).length() < 0.2 else 0.0
	var bar := sow.follow_progress
	if sow.courtship_step == 1 and last_step == 1 and bar > last_bar + 0.001:
		if last_closing >= LEAD_CLOSING + 0.05:
			filled_closing += 1
		# Still in both frames: the sow may see him start a frame before the test.
		if last_stood > FOLLOW_STAND + 0.1 and stood > FOLLOW_STAND + 0.1:
			filled_standing += 1
	# She stands too (review 013, round 04, finding 4: hemmed in at the edge,
	# she waits until he moves).
	var distance := _distance()
	if sow.courtship_step == 1 and sow.state == WaryAnimal.State.CALM and sow.activity != &"Walk" and _flat(sow.velocity).length() < 0.3 and distance >= COMFORT + 0.1 and distance <= FOLLOW_FAR - 0.1 and stood > FOLLOW_STAND + 0.1:
		waiting_run += 1
	else:
		waiting_run = 0
	if waiting_run >= 3:
		waiting_seen += 1
		var text := panel.text()
		if not (text.contains("She waits for you to move") and text.contains("step back")):
			waiting_unsaid += 1
			waiting_said = text.replace(char(10), " / ")
	last_step = sow.courtship_step
	last_bar = bar
	last_stood = stood
	last_closing = _closing()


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


## How fast she walks towards the boar, by the test's own measure.
func _closing() -> float:
	var to_boar := -_to_sow()
	return _flat(sow.velocity).dot(to_boar.normalized()) if to_boar.length() > 0.001 else 0.0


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
