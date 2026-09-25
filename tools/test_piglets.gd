extends SceneTree
## Checks the piglets, F-3's third slice: home to the Wallow begins the nest,
## the nest grows in stages while she gathers, the wait counts only with the
## boar near, the piglets are born with a card, they are small and striped,
## and as a family they follow the sow, stay in the wood, are never stuck and
## step out of the boar's way; the places never see them and the fox ignores
## them; and the panel names each stage and what to do. The boar walks and
## runs by the movement action with the camera behind it, and runs and walks
## again by keys 3 and Space, as a player steers it.
##
## It begins from a bonded couple, made through the sow's own bond path,
## Sow._bond(), the call that ends the courtship's fourth step. The courtship
## test (tools/test_courtship.gd) plays all four steps to reach it through
## real input; this test starts where that one ends.
##
##   godot --headless --path . --fixed-fps 60 --script res://tools/test_piglets.gd
##
## `-- --seed=N` runs it on another seed. Without --headless,
## `-- --shots=<dir>` saves the nest growing and built, the birth card, the
## piglets close up beside the sow, and the family walking.

const MAIN_SCENE := "res://scenes/main.tscn"
const SEED := 6106
## The contract's numbers ("F-3, third slice — The piglets" in ROADMAP.md, as
## built): the test holds its own copies, so a game that drifts from them
## fails.
const HOME_REACH := 8.0
const HOME_STAND := 2.0
const GATHER := 20.0
const WAIT := 60.0
const WAIT_NEAR := 20.0
const LITTER_MIN := 4
const LITTER_MAX := 6
const PIGLET_SIZE := 0.3
const SIZE_SLACK := 0.03
const BIRTH_CARD := "%s piglets are born."
const NUMBER_WORDS := ["No", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight"]
## How far off a time may be: keys and positions reach the game a frame or
## two late, and a boar crossing a line takes a few frames.
const TIME_SLACK := 0.5
## How far off a distance may be: the boar and the sow move up to 0.09 m a
## frame.
const DISTANCE_SLACK := 0.3
## "A few metres": every piglet stays within this of the sow as a family.
const FEW_METRES := 7.0
## "Stuck", over this long, while the sow walks more than FOLLOWED: a piglet
## that walks less than STUCK_MOVE, frozen; or one that walks less than
## HELD_BACK of her way while she draws more than LEFT_BEHIND farther from
## it, held back, as by a trunk. (Following her round a small loop it may end
## where it began, stepping out of the boar's way it may step back again, and
## as her way straightens out the line lengthens: none of these is stuck.)
## Or, going nowhere, as circling on the spot: it falls more than LEFT_BEHIND
## farther behind its place in the line, where the litter sends it, while it
## gets less than HELD_BACK of her way from where it was (review 011, finding
## 2: a piglet circling on the spot walks far, and the first two measures
## never saw it). Not while the boar walks with its place in his way, within
## PLACE_AHEAD ahead of him and PLACE_ASIDE of his way: it waits beside his way
## then, as it should (a little wider than the piglet's own 6 m and 1.6 m).
const PLACE_AHEAD := 7.0
const PLACE_ASIDE := 2.0
## Only over stretches with the boar never within CLEAR_OF_BOAR of it: near
## him, the in-way check judges.
const STUCK_FRAMES := 120
const FOLLOWED := 1.5
const STUCK_MOVE := 0.3
const HELD_BACK := 0.5
const LEFT_BEHIND := 1.0
const CLEAR_OF_BOAR := 3.0
## The Wallow's rim: the boar stands this far from its middle, inside its
## HOME_REACH, on each of RIM_BEARINGS bearings, with her farther out, and she
## picks RIM_PICKS walks near him from each.
## At least RIM_INSIDE of them end inside it: the rest are her fallback, any
## spot near him, where no spot inside is open from where she stands (1-1.3%
## on seeds 4, 14 and 6106; 46% when she keeps no rule).
const RIM := 7.0
const RIM_BEARINGS := 8
const RIM_PICKS := 40
const RIM_INSIDE := 0.95
## Standing this far beyond him, outside the Wallow, after a 0.6 s pause she
## must set off inward within COME_IN_FRAMES.
const RIM_OUTSIDE := 2.5
const COME_IN_FRAMES := 60
## "In his way": within 1 m ahead of his snout, the way he moves, and within
## 0.8 m of that way, for no longer than this (a quarter of a second).
const SNOUT := 0.9
const GIVE_WAY_FRAMES := 15
const WOOD_RADIUS := 47.0
## Piglets rest a little below the ground's surface, as the boar and the sow
## do, since the capsule sits above the body's origin.
const GROUND_HIGH := 0.5
const GROUND_LOW := -0.3
## A trot at the family's walk and a run at the boar's: the piglets' speed
## while the boar walks and while he runs, on average over the stretch.
const TROT_AT_LEAST := 1.5
const RUN_AT_LEAST := 3.5
## The share of those frames on `Run`, the trot or the run.
const ON_RUN := 0.6
## The coat: the pale bands must be at least this much lighter than the dark
## ones, over the flanks and back, and the bands must go round the body at
## least this many times from light to dark.
const BANDS_LIGHTER := 1.8
const BAND_CHANGES := 8
## The family's starts: after the birth at the nest; near the east edge,
## past the Old Oak; and near the south-west edge, past Beech Hollow and the
## Fern Bank. Each: where the boar starts (the first at the nest, so none),
## the route he walks, and the stretch of it he runs.
const STARTS := [
	[null, [Vector3(-14.0, 0.0, 6.0), Vector3(-4.0, 0.0, -4.0), Vector3(0.0, 0.0, -22.0), Vector3(10.0, 0.0, -8.0), Vector3(14.0, 0.0, 10.0), Vector3(2.0, 0.0, 16.0)], [2, 4]],
	[Vector3(39.0, 0.0, 6.0), [Vector3(40.0, 0.0, -10.0), Vector3(33.0, 0.0, -24.0), Vector3(18.0, 0.0, -32.0), Vector3(12.0, 0.0, -18.0), Vector3(26.0, 0.0, -8.0), Vector3(36.0, 0.0, 12.0)], [3, 5]],
	[Vector3(-38.0, 0.0, -12.0), [Vector3(-34.0, 0.0, -26.0), Vector3(-20.0, 0.0, -38.0), Vector3(-6.0, 0.0, -36.0), Vector3(-10.0, 0.0, -20.0), Vector3(-28.0, 0.0, -18.0), Vector3(-40.0, 0.0, -4.0)], [1, 3]],
]
## How long each start's route is walked, and run, at the most.
const ROUTE_SECONDS := 70.0

var world: Node3D
var boar: CharacterBody3D
var sow: Sow
var fox: Fox
var nest: Node3D
var litter: Node3D
var home: Place
var panel: InstructionPanel
var card: Label
var counter: Label
var failures := 0
var shots_dir := ""
var run_seed := SEED
var rng := RandomNumberGenerator.new()

## Driving: whether forward is held, and the sidestep round a tree.
var moving := false
var stuck_frame := 0
var stuck_check := Vector3.ZERO
var sidestep_frames := 0
var sidestep_sign := 1.0
var stuck_count := 0

## Watching the family, once born: each piglet's frames in the boar's way in a
## row and the longest; its recent positions and the sow's; the farthest any
## went from the sow and from the centre; frames stuck; heights.
var watching := false
var settle_frames := 0
var in_way: Array[int] = []
var longest_in_way := 0
var longest_in_way_at := ""
var recent_piglets: Array[Array] = []
## Per piglet, over the same frames: how far it is from its place in the line.
var recent_gaps: Array[Array] = []
var recent_sow: Array[Vector3] = []
var farthest_from_sow := 0.0
var farthest_from_sow_at := ""
var stuck_seen := ""
var farthest_out := 0.0
var max_height := -INF
var min_height := INF
var stray_clips: Array[String] = []
## The wait by the test's own count: seconds on the nest with the boar within
## WAIT_NEAR of it; and how many piglets the birth announced.
var near_nest_time := 0.0
var born_count := -1


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots_dir = arg.trim_prefix("--shots=")
		if arg.begins_with("--seed="):
			run_seed = int(arg.trim_prefix("--seed="))
	rng.seed = run_seed
	world = load(MAIN_SCENE).instantiate()
	sow = world.get_node("Sow")
	sow.rng_seed = run_seed
	fox = world.get_node("Fox")
	fox.rng_seed = run_seed
	root.add_child(world)
	boar = world.get_node("Boar")
	nest = world.get_node("Nest")
	litter = world.get_node("Piglets")
	home = world.get_node("Places/Wallow")
	panel = world.get_node("Interface/HintPanel")
	card = world.get_node("Interface/PlaceCard")
	counter = world.get_node("Interface/PlaceCounter")
	sow.piglets_born.connect(_on_born_now)
	physics_frame.connect(_watch)
	_run.call_deferred()


func _run() -> void:
	print("test_piglets: seed %d" % run_seed)
	await _physics_frames(30)
	await _bonded_couple()
	await _no_nest_away_from_home()
	await _rim_of_the_wallow()
	await _home_begins_the_nest()
	await _nest_grows()
	await _the_wait()
	await _the_birth()
	for start_index in range(STARTS.size()):
		await _family_walks(start_index)
		await _walk_through_family(start_index)
	await _places_never_see_them()
	await _fox_ignores_them()
	_check(stray_clips.is_empty(), "the piglets play only Idle, Walk and Run%s" % ("" if stray_clips.is_empty() else " (%s)" % ", ".join(stray_clips)))
	_check(farthest_out < WOOD_RADIUS and max_height < GROUND_HIGH and min_height > GROUND_LOW,
		"the piglets stay on the wood's floor, inside it (farthest %.1f m from the centre, heights %.2f to %.2f m)" % [farthest_out, min_height, max_height])
	if failures == 0:
		print("test_piglets: PASS")
		quit(0)
	else:
		print("test_piglets: %d failure(s)" % failures)
		quit(1)


# --- Home to the Wallow --------------------------------------------------------

## A couple in the clearing, made by the sow's own bond path (see the top).
func _bonded_couple() -> void:
	_teleport_boar(Vector3(4.0, 0.0, 4.0))
	_teleport_sow(Vector3(4.0, 0.0, 7.0))
	await _physics_frames(2)
	sow._bond()
	await _physics_frames(10)
	_check(sow.bonded and _nest_meshes() == 0 and _piglets().is_empty(),
		"the test begins from a bonded couple, made by the sow's own bond path, with no nest shown and no piglets (%d nest meshes, %d piglets)" % [_nest_meshes(), _piglets().size()])
	_says("as a couple, the panel says to take her home to the Wallow", ["She walks with you now", "Take her home to the Wallow", "stand still", "WASD / left stick", "The Wallow is"])
	var middle := _flat(home.global_position)
	_check(_flat(nest.global_position).distance_to(middle) < HOME_REACH,
		"the nest's spot is at the Wallow, %.1f m from its middle" % _flat(nest.global_position).distance_to(middle))


## Standing in the clearing, standing just outside the Wallow's 8 m, and
## walking through the Wallow with her without stopping: no nest.
func _no_nest_away_from_home() -> void:
	await _physics_frames(5 * 60)
	_check(_stage() == Sow.Family.COUPLE and _nest_meshes() == 0,
		"standing 5 s in the clearing, %.0f m from the Wallow, begins no nest" % _from_home(boar))
	var middle := _flat(home.global_position)
	await _walk_to(middle + Vector3(12.0, 0.0, 0.0), 30.0, 1.0)
	await _physics_frames(3 * 60)
	var boar_off := _from_home(boar)
	var her_off := _from_home(sow)
	await _physics_frames(2 * 60)
	_check(_stage() == Sow.Family.COUPLE and _nest_meshes() == 0 and boar_off > HOME_REACH + DISTANCE_SLACK,
		"standing 5 s just outside the Wallow, %.1f m from its middle (she is %.1f m), begins no nest" % [boar_off, her_off])
	_says("outside the Wallow the panel says how far it is", ["Take her home to the Wallow", "The Wallow is"])
	# Walking through, never stopping: in by the east, out by the north.
	var both_in := false
	var stopped_frames := 0
	var through: Array[Vector3] = [middle + Vector3(1.0, 0.0, 0.0), middle + Vector3(1.0, 0.0, 12.0)]
	for waypoint in through:
		var frames := 0
		while frames < 20 * 60 and _flat(waypoint - boar.global_position).length() > 1.0:
			_drive(_flat(waypoint - boar.global_position), true)
			await physics_frame
			frames += 1
			both_in = both_in or (_from_home(boar) < HOME_REACH - DISTANCE_SLACK and _from_home(sow) < HOME_REACH - DISTANCE_SLACK)
			if _flat(boar.velocity).length() < 0.3 and frames > 30:
				stopped_frames += 1
	_drive(Vector3.ZERO, false)
	await _physics_frames(20)
	_check(both_in and _stage() == Sow.Family.COUPLE and _nest_meshes() == 0,
		"walking through the Wallow with her, both within %.0f m of its middle, without stopping, begins no nest (both in: %s; %d frames slower than 0.3 m/s)" % [HOME_REACH, both_in, stopped_frames])


## At the Wallow's rim, with the boar standing inside its HOME_REACH, the walks
## she picks near him end inside it too, so the nest does not wait on her
## wandering back in (review 011, finding 3); and while he is home and she is
## not, the panel gives her distance from its middle, not his, and says to
## stand still. Her walks are picked with no physics step, so no nest can
## begin, and her random draws are put back after, and both where they were.
func _rim_of_the_wallow() -> void:
	var middle := _flat(home.global_position)
	var boar_was := boar.global_position
	var her_was := sow.global_position
	var state := sow.rng.state
	var picked := 0
	var outside := 0
	var farthest := 0.0
	for bearing_index in range(RIM_BEARINGS):
		var out := Vector3(cos(TAU * bearing_index / RIM_BEARINGS), 0.0, sin(TAU * bearing_index / RIM_BEARINGS))
		_teleport_boar(_free_spot(middle + out * RIM))
		_teleport_sow(_free_spot(middle + out * (RIM + 3.5)))
		for sample in range(RIM_PICKS):
			if not sow._start_wander_near_boar():
				continue
			picked += 1
			var end := _flat(sow.target).distance_to(middle)
			farthest = maxf(farthest, end)
			if end > HOME_REACH - DISTANCE_SLACK:
				outside += 1
	# She comes in at once: standing just outside with him home, as when she
	# has followed him there, she sets off on her next choice, with no chance
	# of standing on (review 014, round 01, finding 2).
	var set_off := 0
	var stood_on: Array[String] = []
	for bearing_index in range(RIM_BEARINGS):
		var out := Vector3(cos(TAU * bearing_index / RIM_BEARINGS), 0.0, sin(TAU * bearing_index / RIM_BEARINGS))
		_teleport_boar(_free_spot(middle + out * RIM))
		_teleport_sow(_free_spot(middle + out * (RIM + RIM_OUTSIDE)))
		sow.boar_still_for = 2.0
		sow._pause(0.6)
		var walked := false
		for frame in range(COME_IN_FRAMES):
			await physics_frame
			if sow.activity == &"Walk" and _flat(sow.target).distance_to(middle) < _from_home(sow):
				walked = true
				break
		if walked:
			set_off += 1
		else:
			stood_on.append("%.0f°" % rad_to_deg(TAU * bearing_index / RIM_BEARINGS))
	_check(set_off == RIM_BEARINGS,
		"with him standing %.0f m from the Wallow's middle and her standing %.1f m out beyond him, she sets off inward within %.0f s of her pause, from all %d bearings (%d%s)"
			% [RIM, RIM + RIM_OUTSIDE, COME_IN_FRAMES / 60.0, RIM_BEARINGS, set_off, "; stood on at " + ", ".join(stood_on) if not stood_on.is_empty() else ""])
	sow.rng.state = state
	_check(picked >= RIM_BEARINGS * RIM_PICKS / 2 and outside <= picked * (1.0 - RIM_INSIDE),
		"at the Wallow's rim, with the boar standing %.0f m from its middle on %d bearings, at least %.0f%% of the walks she picks near him end within %.1f m of it (%d of %d picks beyond; farthest %.1f m)"
			% [RIM, RIM_BEARINGS, RIM_INSIDE * 100.0, HOME_REACH - DISTANCE_SLACK, outside, picked, farthest])
	_teleport_boar(_free_spot(middle + Vector3(RIM, 0.0, 0.0)))
	_teleport_sow(_free_spot(middle + Vector3(RIM + 4.0, 0.0, 0.0)))
	sow._start_stationary(&"Idle")
	await _physics_frames(3)
	var hers := _from_home(sow)
	_says("with him %.1f m from the Wallow's middle and her %.1f m, the panel gives her distance and says to stand still" % [_from_home(boar), hers],
		["You are at the Wallow", "she is %.0f m from its middle" % hers, "stand still"])
	_teleport_boar(boar_was)
	_teleport_sow(her_was)
	sow._start_stationary(&"Idle")
	await _physics_frames(2)


## The boar stands at the Wallow while she is carried 25 m off: no nest until
## she is home too, and then it begins once he has stood there HOME_STAND.
func _home_begins_the_nest() -> void:
	var middle := _flat(home.global_position)
	await _walk_to(middle + Vector3(1.5, 0.0, -2.0), 30.0, 0.6)
	_teleport_sow(middle + Vector3(24.0, 0.0, -6.0))
	var still_since := -1
	var her_home_at := -1
	var begun_at := -1
	var begun_both := Vector2.ZERO
	var shown_early := 0
	for frame in range(20 * 60):
		await physics_frame
		var boar_in := _from_home(boar)
		var her_in := _from_home(sow)
		if _flat(boar.velocity).length() < 0.3:
			if still_since < 0:
				still_since = frame
		else:
			still_since = -1
		if her_home_at < 0 and her_in <= HOME_REACH - DISTANCE_SLACK:
			her_home_at = frame
		if _stage() != Sow.Family.COUPLE:
			begun_at = frame
			begun_both = Vector2(boar_in, her_in)
			break
		if her_in > HOME_REACH + DISTANCE_SLACK:
			shown_early = maxi(shown_early, _nest_meshes())
	var waited := (begun_at - maxi(her_home_at, still_since)) / 60.0 if begun_at >= 0 and her_home_at >= 0 and still_since >= 0 else -1.0
	_check(begun_at >= 0 and her_home_at >= 0 and shown_early == 0,
		"with the boar standing at the Wallow and her 25 m off, no nest begins until she is home too (she came within %.0f m after %.1f s; it began after %.1f s)"
			% [HOME_REACH, her_home_at / 60.0, begun_at / 60.0])
	_check(begun_both.x <= HOME_REACH + DISTANCE_SLACK and begun_both.y <= HOME_REACH + DISTANCE_SLACK and absf(waited - HOME_STAND) <= TIME_SLACK,
		"the nest begins with both within %.0f m of the Wallow's middle (boar %.1f m, sow %.1f m), once he has stood there with her %.0f s (%.2f s)"
			% [HOME_REACH, begun_both.x, begun_both.y, HOME_STAND, waited])
	_says("as she begins her nest, the panel says so and to stay near", ["She is making a nest", "stay near", "within 20 m"])


## While she gathers, the nest grows in stages, and she walks short loops
## about it.
func _nest_grows() -> void:
	var centre := _flat(nest.global_position)
	var sizes: Array[int] = []
	var heights: Array[float] = []
	var shrank := false
	var arrived := -1
	var done := -1
	var swept := 0.0
	var last_angle := INF
	var walking := 0
	var farthest := 0.0
	var shot_taken := false
	for frame in range(40 * 60):
		await physics_frame
		var meshes := _nest_meshes()
		if sizes.is_empty() or meshes != sizes[-1]:
			if not sizes.is_empty() and meshes < sizes[-1]:
				shrank = true
			sizes.append(meshes)
			heights.append(_nest_size().y)
		var offset := _flat(sow.global_position) - centre
		if arrived < 0 and offset.length() < 3.0:
			arrived = frame
		if arrived >= 0:
			farthest = maxf(farthest, offset.length())
			var angle := atan2(offset.z, offset.x)
			if last_angle != INF:
				swept += wrapf(angle - last_angle, -PI, PI)
			last_angle = angle
			if sow.animation_player.current_animation == "Walk":
				walking += 1
		if not shot_taken and sizes.size() >= 3:
			shot_taken = true
			await _shot_nest("nest_growing")
			await _far_while_she_gathers()
		if _stage() != Sow.Family.NESTING:
			done = frame
			break
	var gathered := (done - arrived) / 60.0 if done >= 0 and arrived >= 0 else -1.0
	_check(absf(gathered - GATHER) <= TIME_SLACK * 2.0,
		"she gathers about %.0f s at the nest, from her coming within 3 m of it (%.1f s)" % [GATHER, gathered])
	_check(sizes.size() >= 4 and sizes[0] > 0 and not shrank,
		"the nest grows in stages while she gathers: its pieces shown go %s, never fewer" % [sizes])
	var first_height: float = heights[0] if not heights.is_empty() else 0.0
	var final_size := _nest_size()
	_check(first_height < 0.35 and final_size.y >= 0.4 and final_size.x >= 2.0 and final_size.z >= 2.0,
		"from a low bed (%.2f m high) it becomes a mound a player sees: %.2f m high and %.1f by %.1f m" % [first_height, final_size.y, final_size.x, final_size.z])
	_check(absf(swept) >= TAU and farthest <= 3.0 and walking > (done - arrived) * 0.4,
		"she walks short loops about the nest: round it %.1f times, never more than 3 m from its middle (%.1f m), walking %.0f%% of the time"
			% [absf(swept) / TAU, farthest, 100.0 * walking / maxf(done - arrived, 1)])


## Carried 25 m from the nest while she gathers, and back: nothing depends on
## where he is yet, so the panel says she gathers on and that the wait after
## counts only within WAIT_NEAR, and does not tell him to go back (review 011,
## finding 4).
func _far_while_she_gathers() -> void:
	var was := boar.global_position
	_teleport_boar(_free_spot(_flat(nest.global_position) + Vector3(25.0, 0.0, 0.0)))
	await _physics_frames(3)
	var away := _flat(boar.global_position - nest.global_position).length()
	_says("%.0f m from the nest while she gathers, the panel says she gathers on without him and that the wait counts only within %.0f m" % [away, WAIT_NEAR],
		["She is making a nest", "%.0f m from the nest: she gathers on without you" % away, "the wait after counts only within %.0f m" % WAIT_NEAR])
	_check(not panel.text().to_lower().contains("go back"),
		"%.0f m from the nest while she gathers, the panel does not tell him to go back" % away)
	_teleport_boar(was)
	await _physics_frames(3)


# --- The wait ------------------------------------------------------------------

## She rests on the nest. The wait counts only while the boar is within 20 m
## of it, pauses when he goes farther, and goes on when he comes back; she
## stays at the nest meanwhile.
func _the_wait() -> void:
	var centre := _flat(nest.global_position)
	await _physics_frames(60)
	_says("the nest built, the panel says to wait with her, with the wait's bar", ["Wait with her at the nest", "within 20 m", "You are near", "/ 60 s"])
	await _shot_nest("nest_built")
	var away_moved := 0.0
	var clips: Array[StringName] = []
	# [where he stands, from the nest, and how long; whether it must count]
	var stands := [
		[Vector3(0.0, 0.0, -6.0), 12.0],
		[Vector3(31.0, 0.0, -9.0), 15.0],
		[Vector3(17.5, 0.0, -2.0), 5.0],
		[Vector3(22.5, 0.0, -2.0), 5.0],
	]
	for stand in stands:
		var spot: Vector3 = centre + stand[0]
		await _walk_to(spot, 40.0, 0.8)
		var bar_before := panel.progress.value
		var from_nest := _flat(boar.global_position).distance_to(centre)
		var she_moved := 0.0
		var her_start := sow.global_position
		for frame in range(int(stand[1] * 60)):
			await physics_frame
			she_moved = maxf(she_moved, _flat(sow.global_position - her_start).length())
			var clip := StringName(sow.animation_player.current_animation)
			if not clips.has(clip):
				clips.append(clip)
		var gained := panel.progress.value - bar_before
		if from_nest < WAIT_NEAR - DISTANCE_SLACK:
			_check(absf(gained - stand[1]) <= TIME_SLACK and _stage() == Sow.Family.WAITING,
				"standing %.1f m from the nest for %.0f s, the wait's bar counts %.1f s" % [from_nest, stand[1], gained])
			_says("near the nest, the panel says the wait goes on", ["Wait with her", "You are near"])
		elif from_nest > WAIT_NEAR + DISTANCE_SLACK:
			away_moved = maxf(away_moved, she_moved)
			_check(absf(gained) <= 0.05 and _stage() == Sow.Family.WAITING and she_moved < 0.5,
				"standing %.1f m from the nest for %.0f s, the wait is paused (the bar gains %.2f s) and she stays on the nest (moved %.2f m)" % [from_nest, stand[1], gained, she_moved])
			_says("away from the nest, the panel says he has wandered off and to go back", ["wandered off", "go back within 20 m", "paused"])
		else:
			_check(false, "the boar stood %.1f m from the nest, too near its 20 m to judge" % from_nest)
	_check(clips.all(func(clip: StringName) -> bool: return clip == &"Idle"),
		"on the nest she rests on Idle, and does not follow him (she played %s)" % [clips])
	# Back near, until the birth.
	await _walk_to(centre + Vector3(-1.0, 0.0, -6.0), 40.0, 0.8)
	var born_at := -1.0
	for frame in range(int((WAIT + 10.0) * 60)):
		await physics_frame
		if _stage() == Sow.Family.FAMILY:
			born_at = near_nest_time
			break
	_check(absf(born_at - WAIT) <= TIME_SLACK * 2.0,
		"the piglets are born after %.0f s of the boar near the nest, by the test's own count (%.1f s)" % [WAIT, born_at])


func _on_born_now(count: int) -> void:
	born_count = count


# --- The birth -----------------------------------------------------------------

## Four to six piglets at the nest, with a card; each about 0.3 of the boar's
## size, smaller than the sow, on its own layer, and striped.
func _the_birth() -> void:
	await _physics_frames(2)
	var piglets := _piglets()
	var centre := _flat(nest.global_position)
	var farthest := 0.0
	for piglet in piglets:
		farthest = maxf(farthest, _flat(piglet.global_position).distance_to(centre))
	_check(piglets.size() >= LITTER_MIN and piglets.size() <= LITTER_MAX and farthest < 2.0 and born_count == piglets.size(),
		"%d piglets are born at the nest, from %d to %d (the farthest %.1f m from its middle)" % [piglets.size(), LITTER_MIN, LITTER_MAX, farthest])
	var word: String = NUMBER_WORDS[piglets.size()] if piglets.size() < NUMBER_WORDS.size() else "?"
	var carded := false
	for frame in range(6 * 60):
		await process_frame
		if card.text == BIRTH_CARD % word and card.modulate.a > 0.5:
			carded = true
			break
	_check(carded, "the card shows '%s' (it reads '%s')" % [BIRTH_CARD % word, card.text])
	# Read before the shot: a windowed run waits for a drawn frame, and the
	# game plays on meanwhile (review 014, round 01, finding 4).
	_says("at the birth, the panel says the piglets are born, and how many", ["The piglets are born", word, "Walk on"])
	await _shot("birth_card")
	var boar_visual: Node3D = boar.get_node("BoarVisual")
	var sow_visual: Node3D = sow.get_node("SowVisual")
	var sizes: Array[String] = []
	var sized := true
	var layered := true
	var places := world.get_node("Places").get_children()
	for piglet in piglets:
		var visual: Node3D = piglet.get_node("PigletVisual")
		var size := visual.scale.y / boar_visual.scale.y
		sizes.append("%.2f" % size)
		sized = sized and absf(size - PIGLET_SIZE) <= SIZE_SLACK and visual.scale.y < sow_visual.scale.y \
			and absf(visual.scale.x - visual.scale.y) < 0.001
		var seen := places.filter(func(place: Place) -> bool: return (place.collision_mask & piglet.collision_layer) != 0)
		layered = layered and piglet.collision_mask == 1 and seen.is_empty() \
			and (piglet.collision_layer & (boar.collision_layer | fox.collision_layer | sow.collision_layer)) == 0 \
			and (fox.collision_mask & piglet.collision_layer) == 0
	_check(sized, "each piglet is about %.1f of the boar's size and smaller than the sow (%s; she is %.2f)" % [PIGLET_SIZE, ", ".join(sizes), sow_visual.scale.y / boar_visual.scale.y])
	_check(layered, "the piglets have their own physics layer, collide only with layer 1, and neither the places nor the fox see it (layer %d)" % piglets[0].collision_layer)
	_check_coat(piglets[0])
	await _shot_close_up()


## Their coat, from its shader, as the sow's coat is checked: the boar's
## texture at points over the model's surface, as the coat's shader turns it.
## Over the flanks and back, the test's own "along the body", the pale bands
## must be clearly lighter than the dark ones, go round the body many times,
## and run along it: the same bands in its front, middle and rear.
func _check_coat(piglet: Node3D) -> void:
	var visual: Node3D = piglet.get_node("PigletVisual")
	var mesh := visual.find_child("Mesh", true, false) as MeshInstance3D
	var coat := mesh.get_active_material(0) as ShaderMaterial
	var boar_mesh := boar.get_node("BoarVisual").find_child("Mesh", true, false) as MeshInstance3D
	var sow_mesh := sow.get_node("SowVisual").find_child("Mesh", true, false) as MeshInstance3D
	if coat == null or coat.shader == null:
		_check(false, "the piglets' coat is a shader material (it is %s)" % mesh.get_active_material(0))
		return
	_check(coat != boar_mesh.get_active_material(0) and coat != sow_mesh.get_active_material(0),
		"the piglets wear their own coat, not the boar's or the sow's")
	var code := coat.shader.code
	var modelled := code.contains("body = (skeleton_to_body * vec4(VERTEX, 1.0)).xyz;") \
		and code.contains("float band = smoothstep(0.35, 0.65, cos(atan(body.x, body.y) * bands));") \
		and code.contains("float torso = (1.0 - smoothstep(0.3, 0.42, body.z)) * smoothstep(-0.75, -0.62, body.z) * smoothstep(-0.3, -0.2, body.y);") \
		and code.contains("ALBEDO = clamp(mix(colour * brown, pale, band * torso * strength), 0.0, 1.0);")
	# The shader draws the skinned model in the skeleton's space, where each
	# bone's rest pose times its bind pose puts the model at rest; the way it
	# is given back to the model's own must undo that for every bone, within
	# a millimetre over the model's size.
	var skeleton: Skeleton3D = visual.find_children("*", "Skeleton3D", true, false)[0]
	var skin := mesh.skin
	var given_value: Variant = coat.get_shader_parameter(&"skeleton_to_body")
	var given := Transform3D(given_value as Projection) if given_value is Projection else Transform3D()
	var worst := 0.0
	for bind in range(skin.get_bind_count()):
		var bone := skin.get_bind_bone(bind)
		if bone < 0:
			bone = skeleton.find_bone(skin.get_bind_name(bind))
		var undone := given * skeleton.get_bone_global_rest(bone) * skin.get_bind_pose(bind)
		for corner: Vector3 in [Vector3(0.3, 0.5, 0.85), Vector3(-0.3, -0.6, -0.72), Vector3.ZERO]:
			worst = maxf(worst, (undone * corner).distance_to(corner))
	_check(given_value is Projection and skin.get_bind_count() > 0 and worst < 0.001,
		"the coat's shader is given the way from the skeleton's space back to the model's own: for all %d bones it lands within %.4f m" % [skin.get_bind_count(), worst])
	var texture: Texture2D = coat.get_shader_parameter(&"coat")
	var brown: Vector3 = coat.get_shader_parameter(&"brown")
	var pale: Vector3 = coat.get_shader_parameter(&"pale")
	var bands: float = coat.get_shader_parameter(&"bands")
	var strength: float = coat.get_shader_parameter(&"strength")
	var image := texture.get_image()
	if image.is_compressed():
		image.decompress()
	var arrays := mesh.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var weights := Vector3(0.2126, 0.7152, 0.0722)
	var light := Vector2.ZERO
	var dark := Vector2.ZERO
	# Paleness by angle round the body, in slices of 7.5°, in the body's front,
	# middle and rear thirds.
	var slices := 48
	var pale_in: Array[PackedFloat32Array] = []
	var count_in: Array[PackedFloat32Array] = []
	for third in range(3):
		var pale_row := PackedFloat32Array()
		pale_row.resize(slices)
		pale_in.append(pale_row)
		var count_row := PackedFloat32Array()
		count_row.resize(slices)
		count_in.append(count_row)
	# Points over each triangle, on a grid of its corners' weights.
	var samples: Array[Vector3] = []
	var steps := 8
	for i in range(steps + 1):
		for j in range(steps + 1 - i):
			samples.append(Vector3(i, j, steps - i - j) / float(steps))
	for triangle in range(0, indices.size(), 3):
		for sample in samples:
			var a := indices[triangle]
			var b := indices[triangle + 1]
			var c := indices[triangle + 2]
			var body: Vector3 = vertices[a] * sample.x + vertices[b] * sample.y + vertices[c] * sample.z
			# The test's own "along the body": the flanks and back between the
			# shoulders and the rump, above the legs and belly.
			if body.z < -0.55 or body.z > 0.2 or body.y < -0.15:
				continue
			var uv: Vector2 = uvs[a] * sample.x + uvs[b] * sample.y + uvs[c] * sample.z
			var texel := Vector2i(posmod(int(uv.x * image.get_width()), image.get_width()), posmod(int(uv.y * image.get_height()), image.get_height()))
			var pixel := image.get_pixelv(texel).srgb_to_linear()
			var colour := Vector3(pixel.r, pixel.g, pixel.b)
			var band := smoothstep(0.35, 0.65, cos(atan2(body.x, body.y) * bands))
			var torso := (1.0 - smoothstep(0.3, 0.42, body.z)) * smoothstep(-0.75, -0.62, body.z) * smoothstep(-0.3, -0.2, body.y)
			var paleness := band * torso * strength
			var shown := (colour * brown).lerp(pale, paleness).clamp(Vector3.ZERO, Vector3.ONE)
			var luma := shown.dot(weights)
			if paleness > 0.5:
				light += Vector2(luma, 1.0)
			elif paleness < 0.05:
				dark += Vector2(luma, 1.0)
			var third := clampi(int((body.z + 0.55) / 0.75 * 3.0), 0, 2)
			var slice := clampi(int((atan2(body.x, body.y) + PI) / TAU * slices), 0, slices - 1)
			pale_in[third][slice] += paleness / strength
			count_in[third][slice] += 1.0
	var light_luma := light.x / maxf(light.y, 1.0)
	var dark_luma := dark.x / maxf(dark.y, 1.0)
	# Round the body in its middle third: light slices (mostly pale) and dark
	# ones (hardly pale), and how often they change, passing over slices
	# between; and whether the front and rear thirds show the same light and
	# dark slices.
	var changes := 0
	var agree := 0
	var judged := 0
	var previous := -1
	for slice in range(slices):
		var kind := _band_kind(pale_in[1][slice], count_in[1][slice])
		if kind < 0:
			continue
		if previous >= 0 and kind != previous:
			changes += 1
		previous = kind
		for third in [0, 2]:
			var other := _band_kind(pale_in[third][slice], count_in[third][slice])
			if other >= 0:
				judged += 1
				agree += 1 if other == kind else 0
	_check(modelled and light.y >= 20.0 and dark.y >= 20.0 and light_luma >= dark_luma * BANDS_LIGHTER,
		"the piglets are striped: over their flanks and back the pale bands are clearly lighter than the dark ones, luminance %.3f against %.3f (at least ×%.1f; %d and %d points)%s"
			% [light_luma, dark_luma, BANDS_LIGHTER, light.y, dark.y, "" if modelled else "; the shader is not the one this check models"])
	_check(changes >= BAND_CHANGES and judged >= 10 and agree >= judged * 0.8,
		"the bands run along the body: round its middle they go from light to dark %d times (at least %d), and its front and rear show the same bands in %d of %d slices"
			% [changes, BAND_CHANGES, agree, judged])


## 1 for a light slice, mostly pale; 0 for a dark one, hardly pale; -1 for
## one between, or with too few points to judge.
func _band_kind(paleness: float, points: float) -> int:
	if points < 3.0:
		return -1
	var share := paleness / points
	if share > 0.5:
		return 1
	if share < 0.1:
		return 0
	return -1


# --- The family ----------------------------------------------------------------

## The boar walks, then runs, then walks a route about the wood from each
## start: every piglet stays within a few metres of the sow and in the wood,
## none is stuck, none stays in his way, and they trot while he walks and run
## while he runs.
func _family_walks(start_index: int) -> void:
	var start: Array = STARTS[start_index]
	var label := "from the nest" if start[0] == null else "from (%.0f, %.0f)" % [start[0].x, start[0].z]
	if start[0] != null:
		_teleport_family(start[0])
	await _physics_frames(2)
	_begin_watching(label)
	var route: Array = start[1]
	var runs: Array = start[2]
	var index := 0
	var travel := 0.0
	var last := boar.global_position
	var walk_speeds := Vector2.ZERO
	var run_speeds := Vector2.ZERO
	var run_clip := Vector2.ZERO
	var walk_clip := Vector2.ZERO
	var running := false
	var run_frames := 0
	var walk_frames := 0
	var shot_taken := false
	var previous := {}
	for piglet in _piglets():
		previous[piglet] = piglet.global_position
	for frame in range(int(ROUTE_SECONDS * 60)):
		if index >= route.size():
			break
		var target: Vector3 = route[index]
		if _flat(target - boar.global_position).length() < 1.5:
			index += 1
			if index >= route.size():
				break
			target = route[index]
		var want_run: bool = index > runs[0] and index <= runs[1]
		if want_run != running:
			_key_tap(KEY_3 if want_run else KEY_SPACE)
			running = want_run
			run_frames = 0
			walk_frames = 0
		_drive(_flat(target - boar.global_position), true)
		await physics_frame
		travel += _flat(boar.global_position - last).length()
		last = boar.global_position
		var boar_speed := _flat(boar.velocity).length()
		if running:
			run_frames += 1
		else:
			walk_frames += 1
		# Steady stretches only: a second after walking or running began.
		for piglet in _piglets():
			var speed := _flat(piglet.global_position - previous[piglet]).length() * 60.0
			previous[piglet] = piglet.global_position
			var clip := StringName(piglet.animation_player.current_animation)
			if running and run_frames > 120 and boar_speed > 4.0:
				run_speeds += Vector2(speed, 1.0)
				run_clip += Vector2(1.0 if clip == &"Run" else 0.0, 1.0)
			elif not running and walk_frames > 120 and boar_speed > 2.0:
				walk_speeds += Vector2(speed, 1.0)
				walk_clip += Vector2(1.0 if clip == &"Run" else 0.0, 1.0)
		if not shot_taken and frame == 20 * 60 and start_index == 0:
			shot_taken = true
			await _shot_family("family_walking")
	if running:
		_key_tap(KEY_SPACE)
	_drive(Vector3.ZERO, false)
	_says("as a family, the panel says the family follows him", ["Your family follows you", "piglets follow her", "WASD / left stick"])
	_check(index >= route.size() and travel > 60.0,
		"%s, the boar walks and runs the route about the wood: %.0f m, %d of %d turns" % [label, travel, index, route.size()])
	var walk_mean := walk_speeds.x / maxf(walk_speeds.y, 1.0)
	var run_mean := run_speeds.x / maxf(run_speeds.y, 1.0)
	_check(walk_speeds.y > 300.0 and walk_mean >= TROT_AT_LEAST and walk_clip.x >= walk_clip.y * ON_RUN,
		"%s, while he walks the piglets trot along at %.1f m/s on average (at least %.1f), on Run, a trot, %.0f%% of the time (at least %.0f%%)"
			% [label, walk_mean, TROT_AT_LEAST, 100.0 * walk_clip.x / maxf(walk_clip.y, 1.0), 100.0 * ON_RUN])
	_check(run_speeds.y > 300.0 and run_mean >= RUN_AT_LEAST and run_clip.x >= run_clip.y * ON_RUN,
		"%s, while he runs they run, at %.1f m/s on average (at least %.1f), on Run %.0f%% of the time"
			% [label, run_mean, RUN_AT_LEAST, 100.0 * run_clip.x / maxf(run_clip.y, 1.0)])
	_end_watching(label)


## He stands a few seconds, then walks straight at a piglet three times, a
## different one each time: each time it is out of his way within a quarter
## of a second.
func _walk_through_family(start_index: int) -> void:
	var label := "walking straight at them after start %d" % (start_index + 1)
	_begin_watching(label)
	for approach in range(3):
		await _physics_frames(180)
		var piglets := _piglets()
		var piglet: Node3D = piglets[(approach * 2 + start_index) % piglets.size()]
		var way := _flat(piglet.global_position - boar.global_position)
		for frame in range(150):
			_drive(way, true)
			await physics_frame
		_drive(Vector3.ZERO, false)
	await _physics_frames(60)
	_end_watching(label)


func _begin_watching(_label: String) -> void:
	watching = true
	settle_frames = 180
	in_way.clear()
	recent_piglets.clear()
	recent_gaps.clear()
	recent_sow.clear()
	longest_in_way = 0
	longest_in_way_at = ""
	farthest_from_sow = 0.0
	farthest_from_sow_at = ""
	stuck_seen = ""
	for piglet in _piglets():
		in_way.append(0)
		recent_piglets.append([])
		recent_gaps.append([])


func _end_watching(label: String) -> void:
	watching = false
	_check(farthest_from_sow <= FEW_METRES,
		"%s, every piglet stays within %.0f m of the sow (farthest %.1f m%s)" % [label, FEW_METRES, farthest_from_sow, farthest_from_sow_at])
	_check(stuck_seen == "",
		"%s, no piglet is stuck: in no %.0f s while the sow walks more than %.1f m, with the boar more than %.0f m off, does one walk less than %.1f m, or less than half her way while she draws %.0f m farther from it, or fall %.0f m farther behind its place in the line while it gets less than half her way from where it was%s"
			% [label, STUCK_FRAMES / 60.0, FOLLOWED, CLEAR_OF_BOAR, STUCK_MOVE, LEFT_BEHIND, LEFT_BEHIND, "" if stuck_seen == "" else " (" + stuck_seen + ")"])
	_check(longest_in_way <= GIVE_WAY_FRAMES,
		"%s, no piglet stays in the boar's way, within 1 m ahead of his snout: each is out of it within %.2f s (longest %.2f s%s)"
			% [label, GIVE_WAY_FRAMES / 60.0, longest_in_way / 60.0, longest_in_way_at])


# --- The places and the fox ----------------------------------------------------

## The places see only the boar's layer: the piglets in every place count
## nothing, and no place feels them.
func _places_never_see_them() -> void:
	var places := world.get_node("Places").get_children()
	var found_before := places.filter(func(place: Place) -> bool: return place.found).size()
	var counter_before := counter.text
	var felt := 0
	_teleport_boar(Vector3(4.0, 0.0, 4.0))
	for place: Place in places:
		for piglet in _piglets():
			piglet.global_position = _flat(place.global_position) + Vector3(rng.randf_range(-1.0, 1.0), 0.05, rng.randf_range(-1.0, 1.0))
			piglet.velocity = Vector3.ZERO
		await _physics_frames(3)
		for body in place.get_overlapping_bodies():
			if body is Piglet:
				felt += 1
	var found_after := places.filter(func(place: Place) -> bool: return place.found).size()
	_check(found_after == found_before and counter.text == counter_before and felt == 0,
		"the piglets in every place find none: %d places found before and after, counter '%s', %d piglets felt" % [found_before, counter.text, felt])
	await _physics_frames(5 * 60)


## The fox stands where the piglets are set down about it, 25 m from the
## boar; they run back to the sow past it, and it stays calm.
func _fox_ignores_them() -> void:
	var fox_spot := _free_spot(_flat(boar.global_position) + Vector3(0.0, 0.0, -25.0))
	fox.global_position = fox_spot + Vector3.UP * 0.05
	fox.velocity = Vector3.ZERO
	await _physics_frames(5)
	var reacted := ""
	for piglet in _piglets():
		var angle := rng.randf_range(0.0, TAU)
		piglet.global_position = fox_spot + Vector3(cos(angle), 0.05, sin(angle)) * rng.randf_range(0.8, 1.5)
		piglet.velocity = Vector3.ZERO
	var nearest := INF
	for frame in range(4 * 60):
		await physics_frame
		for piglet in _piglets():
			nearest = minf(nearest, _flat(piglet.global_position - fox.global_position).length())
		if reacted == "" and fox.state != Fox.State.CALM:
			reacted = "; at frame %d the fox is %s" % [frame, Fox.State.keys()[fox.state]]
	_check(reacted == "" and nearest < 1.6 and _flat(fox.global_position - boar.global_position).length() > 20.0,
		"with the piglets about it, as near as %.1f m, and the boar 25 m off, the fox stays calm%s" % [nearest, reacted])


# --- Watching ------------------------------------------------------------------

func _watch() -> void:
	if litter == null or not litter.is_inside_tree():
		return
	if _stage() == Sow.Family.WAITING and _flat(boar.global_position - nest.global_position).length() <= WAIT_NEAR:
		near_nest_time += 1.0 / 60.0
	var piglets := _piglets()
	for piglet in piglets:
		farthest_out = maxf(farthest_out, _flat(piglet.global_position).length())
		max_height = maxf(max_height, piglet.global_position.y)
		min_height = minf(min_height, piglet.global_position.y)
		var clip := String(piglet.animation_player.current_animation)
		if not clip in ["Idle", "Walk", "Run", ""] and stray_clips.size() < 5:
			stray_clips.append("%s played %s" % [piglet.name, clip])
	if not watching:
		return
	if settle_frames > 0:
		settle_frames -= 1
	recent_sow.append(sow.global_position)
	if recent_sow.size() > STUCK_FRAMES:
		recent_sow.pop_front()
	var ahead := _flat(boar.velocity).normalized()
	var boar_speed := _flat(boar.velocity).length()
	for index in range(mini(piglets.size(), in_way.size())):
		var piglet: Node3D = piglets[index]
		var from_sow := _flat(piglet.global_position - sow.global_position).length()
		if settle_frames == 0 and from_sow > farthest_from_sow:
			farthest_from_sow = from_sow
			farthest_from_sow_at = ", %s at (%.1f, %.1f)" % [piglet.name, piglet.global_position.x, piglet.global_position.z]
		var from_boar := _flat(piglet.global_position - boar.global_position)
		if boar_speed > 1.0 and from_boar.dot(ahead) > 0.0 and from_boar.dot(ahead) < SNOUT + 1.0 and absf(from_boar.dot(ahead.cross(Vector3.UP))) < 0.8:
			in_way[index] += 1
			if in_way[index] > longest_in_way:
				longest_in_way = in_way[index]
				longest_in_way_at = ", %s at (%.1f, %.1f)" % [piglet.name, piglet.global_position.x, piglet.global_position.z]
		else:
			in_way[index] = 0
		var recent: Array = recent_piglets[index]
		var gaps: Array = recent_gaps[index]
		if from_boar.length() < CLEAR_OF_BOAR:
			recent.clear()
			gaps.clear()
		recent.append(piglet.global_position)
		var place: Vector3 = litter.place_for(piglet.index)
		var place_from_boar := _flat(place - boar.global_position)
		if boar_speed > 0.3 and place_from_boar.dot(ahead) > -0.5 and place_from_boar.dot(ahead) < PLACE_AHEAD \
				and absf(place_from_boar.dot(ahead.cross(Vector3.UP))) < PLACE_ASIDE:
			gaps.clear()
		gaps.append(_flat(place - piglet.global_position).length())
		if recent.size() > STUCK_FRAMES:
			recent.pop_front()
		if gaps.size() > STUCK_FRAMES:
			gaps.pop_front()
		if stuck_seen == "" and settle_frames == 0 and recent.size() == STUCK_FRAMES and recent_sow.size() == STUCK_FRAMES:
			var she_walked := _walked(recent_sow)
			var it_walked := _walked(recent)
			var drawn_off := _flat(recent_sow[-1] - recent[-1]).length() - _flat(recent_sow[recent_sow.size() - recent.size()] - recent[0]).length()
			var it_got := _flat(recent[-1] - recent[recent.size() - gaps.size()]).length()
			var fell_behind: float = gaps[-1] - gaps[0]
			if she_walked > FOLLOWED and (it_walked < STUCK_MOVE or (it_walked < she_walked * HELD_BACK and drawn_off > LEFT_BEHIND)
					or (gaps.size() == STUCK_FRAMES and fell_behind > LEFT_BEHIND and it_got < she_walked * HELD_BACK)):
				stuck_seen = "%s at (%.1f, %.1f) walked %.2f m, got %.2f m from where it was and fell %.1f m farther behind its place, while she walked %.1f m and drew %.1f m farther off" % [piglet.name, piglet.global_position.x, piglet.global_position.z, it_walked, it_got, fell_behind, she_walked, drawn_off]


## How far a body walked along `positions`.
func _walked(positions: Array) -> float:
	var total := 0.0
	for index in range(1, positions.size()):
		total += _flat(positions[index] - positions[index - 1]).length()
	return total


# --- Driving -------------------------------------------------------------------

## Walks the boar to `spot`, and stops within `near` of it.
func _walk_to(spot: Vector3, seconds: float, near: float) -> void:
	for frame in range(int(seconds * 60)):
		var way := _flat(spot - boar.global_position)
		if way.length() < near:
			break
		_drive(way, true)
		await physics_frame
	_drive(Vector3.ZERO, false)
	# Coming to a stop.
	await _physics_frames(20)


## Holds or lets go forward, and aims the camera behind the boar along `way`;
## like a player, it sidesteps when a tree holds it up, longer and farther
## round each time it is held up again, trying the other side each time.
func _drive(way: Vector3, go: bool) -> void:
	if go and not moving:
		Input.action_press("move_forward")
		moving = true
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
	var pace: float = boar.run_speed if boar.is_run_mode() else boar.walk_speed
	if sidestep_frames > 0:
		sidestep_frames -= 1
		way = way.rotated(Vector3.UP, sidestep_sign * PI * (0.5 if stuck_count < 3 else 0.8))
		if sidestep_frames == 0:
			stuck_frame = 0
			stuck_check = boar.global_position
	elif stuck_frame % 20 == 0:
		var gained := (boar.global_position - stuck_check).dot(way.normalized()) if way.length_squared() > 0.0001 else 0.0
		if stuck_frame <= 20:
			pass
		elif gained < pace * 20.0 / 60.0 * 0.3:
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


func _key_tap(keycode: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = keycode
		event.keycode = keycode
		event.pressed = pressed
		Input.parse_input_event(event)


# --- Helpers -------------------------------------------------------------------

func _stage() -> Sow.Family:
	return sow.family_stage


func _piglets() -> Array[Node3D]:
	var found: Array[Node3D] = []
	if litter == null:
		return found
	for child in litter.get_children():
		if child is Piglet and child.is_visible_in_tree():
			found.append(child)
	return found


## How many of the nest's pieces show.
func _nest_meshes() -> int:
	var shown := 0
	for mesh: MeshInstance3D in nest.find_children("*", "MeshInstance3D", true, false):
		if mesh.is_visible_in_tree():
			shown += 1
	return shown


## The size of what shows of the nest: its width, height and depth.
func _nest_size() -> Vector3:
	var box := AABB()
	var first := true
	for mesh: MeshInstance3D in nest.find_children("*", "MeshInstance3D", true, false):
		if not mesh.is_visible_in_tree():
			continue
		var piece := mesh.global_transform * mesh.get_aabb()
		box = piece if first else box.merge(piece)
		first = false
	return box.size


func _from_home(body: Node3D) -> float:
	return _flat(body.global_position - home.global_position).length()


func _teleport_boar(spot: Vector3) -> void:
	boar.global_position = _flat(spot) + Vector3.UP * 0.05
	boar.velocity = Vector3.ZERO


func _teleport_sow(spot: Vector3) -> void:
	sow.global_position = _flat(spot) + Vector3.UP * 0.05
	sow.velocity = Vector3.ZERO
	sow.steer = Vector3.ZERO


## The whole family to a new start: the boar at `spot`, the sow behind him
## towards the centre, and the piglets scattered about her.
func _teleport_family(spot: Vector3) -> void:
	_teleport_boar(_free_spot(spot))
	var inward := -_flat(spot).normalized()
	var her_spot := _free_spot(_flat(boar.global_position) + inward * 3.0)
	_teleport_sow(her_spot)
	for piglet in _piglets():
		var angle := rng.randf_range(0.0, TAU)
		var at := _free_spot(her_spot + Vector3(cos(angle), 0.0, sin(angle)) * rng.randf_range(1.0, 3.5))
		piglet.global_position = at + Vector3.UP * 0.05
		piglet.velocity = Vector3.ZERO


## `spot`, moved a little until no tree or stone stands on it.
func _free_spot(spot: Vector3) -> Vector3:
	var probe := SphereShape3D.new()
	probe.radius = 0.6
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = probe
	query.collision_mask = 1
	for turn in range(24):
		var candidate := _flat(spot) + Vector3(cos(turn * 0.9), 0.0, sin(turn * 0.9)) * 0.25 * float(turn)
		query.transform = Transform3D(Basis(), candidate + Vector3.UP * 0.8)
		if world.get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty():
			return candidate
	return _flat(spot)


func _says(label: String, words: Array) -> void:
	var text := panel.text()
	var missing := words.filter(func(word: String) -> bool: return not text.contains(word))
	_check(missing.is_empty(), "%s (%s)" % [label, "reads '%s'" % text.replace("\n", " / ") if missing.is_empty() else "missing %s in '%s'" % [missing, text.replace("\n", " / ")]])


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
		push_error("test_piglets: FAIL — " + message)


# --- Frames --------------------------------------------------------------------

func _taking_shots() -> bool:
	return shots_dir != "" and DisplayServer.get_name() != "headless"


func _shot(shot_name: String) -> void:
	if not _taking_shots():
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots_dir.path_join(shot_name + ".png"))


## The nest from a little above, with her at it; the orbit camera is paused
## for the shot.
func _shot_nest(shot_name: String) -> void:
	if not _taking_shots():
		return
	world.set_process(false)
	var centre := nest.global_position
	world.camera.global_position = centre + Vector3(3.2, 2.4, 3.2)
	world.camera.look_at(centre + Vector3.UP * 0.3, Vector3.UP)
	await _shot(shot_name)
	world.set_process(true)


## The piglets held still beside the sow on the clearing's open ground, all
## side-on to the camera and at the same depth, for their size and stripes;
## then one close up.
func _shot_close_up() -> void:
	if not _taking_shots():
		return
	var piglets := _piglets()
	var held: Array[Node] = [sow, boar]
	held.append_array(piglets)
	for animal in held:
		animal.set_physics_process(false)
	world.set_process(false)
	var spots := {}
	for animal in held:
		spots[animal] = [animal.global_position, animal.rotation.y]
	var base := Vector3(2.0, 0.0, 2.0)
	boar.global_position = base + Vector3(30.0, 0.0, 0.0)
	sow.global_position = base + Vector3(0.0, -0.15, 0.0)
	sow.rotation.y = PI * 0.5
	sow.animation_player.speed_scale = 1.0
	sow.animation_player.play(&"Idle")
	for index in range(piglets.size()):
		var piglet: Node3D = piglets[index]
		piglet.global_position = base + Vector3(1.4 + 0.6 * index, -0.05, 0.0)
		piglet.rotation.y = PI * 0.5
		piglet.animation_player.speed_scale = 1.0
		piglet.animation_player.play(&"Idle")
	var middle := base + Vector3(1.2 + 0.3 * piglets.size(), 0.0, 0.0)
	world.camera.global_position = middle + Vector3(0.0, 0.7, 4.4)
	world.camera.look_at(middle + Vector3.UP * 0.35, Vector3.UP)
	await _physics_frames(3)
	await _shot("piglets_beside_sow")
	var first: Node3D = piglets[0]
	world.camera.global_position = first.global_position + Vector3(-0.4, 0.45, 1.2)
	world.camera.look_at(first.global_position + Vector3.UP * 0.15, Vector3.UP)
	await _physics_frames(2)
	await _shot("piglet_close")
	for animal in held:
		animal.global_position = spots[animal][0]
		animal.rotation.y = spots[animal][1]
		animal.set_physics_process(true)
	world.set_process(true)
	await _physics_frames(2)


## The family walking, from the side and a little above, with the walk paused
## for the frames the shot takes.
func _shot_family(shot_name: String) -> void:
	if not _taking_shots():
		return
	var held: Array[Node] = [sow, boar]
	held.append_array(_piglets())
	for animal in held:
		animal.set_physics_process(false)
	world.set_process(false)
	var middle := (sow.global_position + boar.global_position) * 0.5
	var along := _flat(boar.velocity).normalized() if _flat(boar.velocity).length() > 0.1 else _flat(-boar.global_basis.z)
	var across := along.cross(Vector3.UP)
	var space := world.get_world_3d().direct_space_state
	for side in [1.0, -1.0, 1.5, -1.5]:
		var spot: Vector3 = middle - along * 2.5 + across * side * 7.0 + Vector3.UP * 2.6
		var ray := PhysicsRayQueryParameters3D.create(spot, sow.global_position + Vector3.UP * 0.5, 1)
		world.camera.global_position = spot
		if space.intersect_ray(ray).is_empty():
			break
	world.camera.look_at(middle - along * 2.0 + Vector3.UP * 0.3, Vector3.UP)
	await _physics_frames(2)
	await _shot(shot_name)
	for animal in held:
		animal.set_physics_process(true)
	world.set_process(true)
