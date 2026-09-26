extends SceneTree
## Checks the sow at the Wallow: where she starts, what she does while calm,
## where her calm walks lead, that places never see her and that she and the
## fox ignore each other, that she lets a walking boar closer than the fox
## does, that she runs from a boar that runs at her or attacks near her and
## keeps it beyond a floor, that she settles again once it stops, that she
## goes home again after being chased away, and that she never reaches the
## bank.
##
## The courtship (F-3's second slice, tools/test_courtship.gd) begins when a
## walking boar comes within her comfort distance while she is calm, so every
## walking chase here begins it. Since the courtship was made playable
## (iteration 8), in its first step she does not take fright from a walking
## boar: she leads him on, and steps on ahead once he comes within her
## step-ahead distance, running only when he corners her, so the floor holds.
## The walking chases check that, and that none gets past step 1, since only
## steps 3 and 4 let the boar within the floor. Each chase starts with no
## courtship under way, as she is before a boar ever comes.
##
##   godot --headless --path . --fixed-fps 60 --script res://tools/test_sow.gd
##
## Without --headless, `-- --shots=<dir>` saves her beside the boar, at the
## Wallow, walking off, running, and close up.

const MAIN_SCENE := "res://scenes/main.tscn"
const SEED := 3103
## Centre to centre. The boar's nose is about 0.9 m from its centre and her
## rump about 0.75 m from hers, so 2.5 m leaves more than 0.8 m between them.
const DISTANCE_FLOOR := 2.5
## The Wallow's area, and her home range: the contract's "about 15 m". Her
## calm walks at home end within it.
const WALLOW_AREA := 5.0
const HOME_RANGE := 15.0
## In the courtship's first step she steps on ahead of a walking boar this
## near, not at her comfort distance ("F-3, second slice, follow-up" in
## ROADMAP.md: about 3 m, as built).
const STEP_AHEAD := 3.5
const WOOD_RADIUS := 47.0
## She may react this much off her settings: the boar closes up to 0.07 m a
## frame.
const REACTION_SLACK := 0.5
## A calm walk ends at least 2 m inside where the trees stop.
const CALM_REACH := WOOD_RADIUS - 2.0
## Where the trees stop; the bank's inner foot is at about 50.4 m.
const BANK_CLEAR := WOOD_RADIUS
## She rests about 0.15 m below the ground's surface, as the boar does, since
## the capsule sits above the body's origin; only the bank rises.
const GROUND_HIGH := 0.5
const GROUND_LOW := -0.3
const CALM_FRAMES := 3600
const WALK_SAMPLES := 40
const CHASE_FRAMES := 900
## The boar starts this far from her in every chase: outside her alarm distance.
const CHASE_START := 12.0
## A chase counts only if the boar covers this share of the way it could.
const CHASE_COVERED := 0.7
## In the attacking chases, the boar walks at her and attacks once within this.
const ATTACK_FROM := 7.0
## Once the boar has stopped, she is calm again within this.
const SETTLE_FRAMES := 480
## Where a chase can leave her far from home: east of the clearing, and the
## spots where the first build left her stranded (review 007, round 01),
## behind Beech Hollow, the Stone Circle and the Old Oak from the Wallow, and
## pressed against a trunk on the homeward side.
const HOMECOMINGS: Array[Vector3] = [
	Vector3(30.0, 0.0, -5.0), Vector3(-20.0, 0.0, -38.0), Vector3(34.0, 0.0, -20.0),
	Vector3(28.0, 0.0, 28.0), Vector3(28.4, 0.0, 33.7), Vector3(33.7, 0.0, 28.4),
	Vector3(28.8, 0.0, -3.4), Vector3(-13.9, 0.0, -14.7),
]
## She is home from each within this: about twice the time a 70 m walk takes
## at her pace with her stops.
const HOME_WITHIN := 180 * 60
## Going round something on the way home, a calm walk ends at most this much
## farther from home than where she stands.
const DETOUR_SLACK := 6.0
## On her whole way home, going round what stands in the way, she never gets
## more than this much farther from home than where she was left: her 6 m
## detour reach and 1 m for her body and steering.
const DRIFT_LIMIT := 7.0
## Her coat against his: at least this much lighter, and at most this share
## of his colour, on average over the colours his model shows.
const COAT_LIGHTER := 1.2
const COAT_GREYER := 0.6
## A boar still coming towards her at this speed or more has not stopped
## following her: half its walk. Her own threshold may be lower, never higher.
const COMING_ON := 1.0
## CORNER is a walking chase that drives her into the bank where the trees
## leave her no room, so that she must run. Both starts cornered her in all
## five runs with the start moved 0.5 m each way; the first choice, (0, 43),
## cornered her in only half of twelve seeds (review 007, round 01).
enum Mode { WALK, RUN, ATTACK, CORNER }
const MODE_WORDS := ["walking", "running", "walking and attacking", "walking her into the bank"]
## Each chase after the first: where she starts, the way from her to the boar,
## and how the boar comes at her.
const CHASES := [
	[Vector3(-28.0, 0.0, 10.0), Vector3(-1.0, 0.0, 0.2), Mode.WALK],
	[Vector3(-40.0, 0.0, 8.0), Vector3(1.0, 0.0, 0.1), Mode.WALK],
	[Vector3(-42.5, 0.0, 11.4), Vector3(0.966, 0.0, -0.259), Mode.CORNER],
	[Vector3(31.1, 0.0, -31.1), Vector3(-0.707, 0.0, 0.707), Mode.CORNER],
	[Vector3(-28.0, 0.0, 6.0), Vector3(0.0, 0.0, -1.0), Mode.RUN],
	[Vector3(-28.0, 0.0, 10.0), Vector3(1.0, 0.0, 1.0), Mode.RUN],
	[Vector3(-37.0, 0.0, 21.0), Vector3(1.0, 0.0, -0.3), Mode.RUN],
	[Vector3(-28.0, 0.0, 10.0), Vector3(1.0, 0.0, -1.0), Mode.ATTACK],
	[Vector3(-24.0, 0.0, 14.0), Vector3(0.0, 0.0, 1.0), Mode.ATTACK],
]
## The boar attacks standing still this far from her calm self, with this
## attack; she runs within her alarm distance and not beyond it. The last
## attacks in run mode (key 3): the scare switches run mode off without
## cutting the attack short (review 010, finding 1).
const STANDING_ATTACKS := [
	[8.0, &"Attack1", true],
	[6.0, &"Attack2", true],
	[10.0, &"Attack2", false],
	[11.0, &"Attack1", false],
	[8.0, &"Attack1", true, true],
]
## Frames after she takes fright at an attack made in run mode at which the
## attack clip must still play, run mode already off.
const ATTACK_GOES_ON := 6

var world: Node3D
var boar: CharacterBody3D
var sow: Sow
var fox: Fox
var home: Place
var counter: Label
var card: Label
var failures := 0
var shots_dir := ""

var chasing := false
var chase_speed := 0.0
var chase_frame := 0
var check_position := Vector3.ZERO
var last_boar_position := Vector3.ZERO
var boar_travel := 0.0
var sidestep_frames := 0
var sidestep_sign := 1.0
var min_distance := INF
## The boar's distance when she first moved off and first ran, and whether she
## was running when she first moved off; -1 if she never did, which fails.
var wary_at := -1.0
var ran_at := -1.0
var ran_first := false
## The courtship's step when she first moved off, and the furthest it got in
## the chase; the boar's distance when it began, and when she first stepped on
## ahead of him in it, -1 if never.
var step_at_wary := -1
var furthest_step := 0
var began_at := -1.0
var stepped_at := -1.0
## The boar's distance when it first attacked in this chase; -1 if it has not.
var attack_at := -1.0
var attack_next := &"Attack1"
## Every time she goes from wary to calm, and those that came too soon: with
## the boar within her settle distance, or still coming on or attacking in the
## last 55 frames, and within her far distance.
var settles := 0
var early_settles: Array[String] = []
var last_state := Sow.State.CALM
## The boar's approach and whether it attacked within her alarm distance, over
## the last 55 frames.
var recent: Array[Array] = []
var max_radius := 0.0
var max_height := -INF
var min_height := INF


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots_dir = arg.trim_prefix("--shots=")
	world = load(MAIN_SCENE).instantiate()
	sow = world.get_node("Sow")
	sow.rng_seed = SEED
	fox = world.get_node("Fox")
	fox.rng_seed = SEED
	root.add_child(world)
	boar = world.get_node("Boar")
	# The running chases keep the boar in run mode by setting it before each
	# physics frame; the sow's scare switches it off in her own physics, so
	# she must come after him in the frame. Stated here, not left to the
	# scene's node order (review 010, finding 2); the chases check it held.
	sow.process_physics_priority = boar.process_physics_priority + 1
	home = world.get_node("Places/Wallow")
	counter = world.get_node("Interface/PlaceCounter")
	card = world.get_node("Interface/PlaceCard")
	physics_frame.connect(_watch)
	_run.call_deferred()


func _run() -> void:
	await _physics_frames(30)
	var places: Array[Node] = world.get_node("Places").get_children()
	_check_spawn(places)
	await _shot_beside_boar()
	await _calm()
	# The boar has found nothing yet; it is still in the clearing.
	var grazed := sow.global_position
	await _ignores_the_fox()
	await _places_never_see_her(places)
	await _chase(grazed, Vector3(1.0, 0.0, 0.0), Mode.WALK, "walking from the east, from where she grazed")
	await _calm_walks(places)
	for chase in CHASES:
		var start: Vector3 = chase[0]
		var mode: Mode = chase[2]
		await _chase(start, chase[1], mode, "%s from (%d, %d)" % [MODE_WORDS[mode], start.x, start.z])
	for attack in STANDING_ATTACKS:
		await _standing_attack(attack[0], attack[1], attack[2], attack.size() > 3)
	await _goes_home()
	# Every chase that frightens her ends in a settle: the running and the
	# attacking ones, and the standing attacks she runs from. Since iteration
	# 8 a walking chase leads her on in the courtship and never frightens her.
	var frights := CHASES.filter(func(chase: Array) -> bool: return chase[2] == Mode.RUN or chase[2] == Mode.ATTACK).size() \
		+ STANDING_ATTACKS.filter(func(attack: Array) -> bool: return attack[2]).size()
	_check(settles >= frights and early_settles.is_empty(),
		"she settles only once the boar keeps its distance: beyond %.1f m and no longer coming on at %.1f m/s for %.1f s, or beyond %.1f m (%d settles%s)"
			% [sow.settle_distance, COMING_ON, sow.settle_time, sow.far_distance, settles, "; " + "; ".join(early_settles) if not early_settles.is_empty() else ""])
	_check(max_radius < BANK_CLEAR and max_height < GROUND_HIGH and min_height > GROUND_LOW,
		"the sow stays on the wood's floor and never reaches the bank (farthest %.1f m from the centre, heights %.2f to %.2f m)"
			% [max_radius, min_height, max_height])

	if failures == 0:
		print("test_sow: PASS")
		quit(0)
	else:
		print("test_sow: %d failure(s)" % failures)
		quit(1)


func _check_spawn(places: Array[Node]) -> void:
	var spot := sow.global_position
	var from_wallow := _flat(spot - home.global_position).length()
	_check(from_wallow < WALLOW_AREA and _flat(spot).length() < WOOD_RADIUS,
		"the sow starts at the Wallow, inside the wood (%.1f m from its middle, %.1f m from the wood's centre)"
			% [from_wallow, _flat(spot).length()])
	var seen_by := places.filter(func(place: Place) -> bool: return (place.collision_mask & sow.collision_layer) != 0)
	_check((sow.collision_layer & (boar.collision_layer | fox.collision_layer)) == 0 and sow.collision_mask == 1
			and (fox.collision_mask & sow.collision_layer) == 0 and seen_by.is_empty(),
		"the sow has her own physics layer, collides only with layer 1, and neither the fox nor any place sees it (layer %d, mask %d; boar %d, fox %d)"
			% [sow.collision_layer, sow.collision_mask, boar.collision_layer, fox.collision_layer])
	var visual: Node3D = sow.get_node("SowVisual")
	var boar_visual: Node3D = boar.get_node("BoarVisual")
	var size := visual.scale.y / boar_visual.scale.y
	var width := visual.scale.x / visual.scale.y
	_check(absf(size - 0.85) < 0.03 and width < 1.0 and width > 0.8,
		"the sow is about 0.85 of the boar's size (%.2f) and a little narrower (%.2f of her length)" % [size, width])
	# Her steering sweeps a sphere ahead to see whether she fits through a gap:
	# it must be as wide as her body, and clear of the ground she stands on.
	var capsule: CapsuleShape3D = sow.get_node("CollisionShape3D").shape
	var probe_bottom := sow.global_position.y + sow.probe_height - sow.body_probe.radius
	_check(sow.body_probe.radius >= capsule.radius and probe_bottom > 0.0,
		"her steering's probe is as wide as her body and clears the ground (radius %.2f m against %.2f m, %.2f m above the ground)"
			% [sow.body_probe.radius, capsule.radius, probe_bottom])
	var mesh := visual.find_child("Mesh", true, false) as MeshInstance3D
	var boar_mesh := boar_visual.find_child("Mesh", true, false) as MeshInstance3D
	_check(sow.coat != null and mesh.get_active_material(0) == sow.coat and boar_mesh.get_active_material(0) != sow.coat,
		"the sow wears her own coat and the boar keeps his (the boar's is '%s')" % boar_mesh.get_active_material(0).resource_name)
	_check_coat(mesh, boar_mesh)


## Her coat against his, colour by colour, at each of the model's UVs: his as
## his own material shows it, its texture times its colour, and hers as her
## coat's shader turns its own texture. She must come out clearly lighter and
## greyer. His colours come from his material, not from her coat's texture
## setting, so a change to that setting cannot compare her with herself
## (review 007, round 02, finding 1). The check models the shader's ALBEDO
## line, so it first finds that line in the shader's code.
func _check_coat(mesh: MeshInstance3D, boar_mesh: MeshInstance3D) -> void:
	var coat := sow.coat as ShaderMaterial
	if coat == null or coat.shader == null:
		_check(false, "her coat is a shader material (it is %s)" % sow.coat)
		return
	var his_material := boar_mesh.get_active_material(0) as BaseMaterial3D
	if his_material == null or his_material.albedo_texture == null:
		_check(false, "his coat is a material with a texture (it is %s)" % boar_mesh.get_active_material(0))
		return
	var modelled := coat.shader.code.contains("ALBEDO = clamp(mix(colour, vec3(luma), greyness) * lightness * tint, 0.0, 1.0);")
	var greyness: float = coat.get_shader_parameter(&"greyness")
	var lightness: float = coat.get_shader_parameter(&"lightness")
	var tint_value: Vector3 = coat.get_shader_parameter(&"tint")
	var her_image := _image(coat.get_shader_parameter(&"coat"))
	var his_image := _image(his_material.albedo_texture)
	var his_tint := his_material.albedo_color.srgb_to_linear()
	var weights := Vector3(0.2126, 0.7152, 0.0722)
	var his := Vector2.ZERO
	var hers := Vector2.ZERO
	var count := 0
	var uvs: PackedVector2Array = mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
	for uv in uvs:
		var his_pixel := his_image.get_pixelv(_texel(his_image, uv)).srgb_to_linear() * his_tint
		var his_colour := Vector3(his_pixel.r, his_pixel.g, his_pixel.b)
		var her_pixel := her_image.get_pixelv(_texel(her_image, uv)).srgb_to_linear()
		var colour := Vector3(her_pixel.r, her_pixel.g, her_pixel.b)
		var luma := colour.dot(weights)
		var turned := (colour.lerp(Vector3.ONE * luma, greyness) * lightness * tint_value).clamp(Vector3.ZERO, Vector3.ONE)
		his += Vector2(his_colour.dot(weights), _saturation(his_colour))
		hers += Vector2(turned.dot(weights), _saturation(turned))
		count += 1
	his /= count
	hers /= count
	_check(modelled and hers.x >= his.x * COAT_LIGHTER and hers.y <= his.y * COAT_GREYER,
		"her coat is clearly lighter and greyer than his, over the %d colours the model shows: luminance %.3f against %.3f (at least ×%.2f), saturation %.2f against %.2f (at most ×%.2f)%s"
			% [count, hers.x, his.x, COAT_LIGHTER, hers.y, his.y, COAT_GREYER, "" if modelled else "; the shader is not the one this check models"])


func _image(texture: Texture2D) -> Image:
	var image := texture.get_image()
	if image.is_compressed():
		image.decompress()
	return image


func _texel(image: Image, uv: Vector2) -> Vector2i:
	return Vector2i(posmod(int(uv.x * image.get_width()), image.get_width()), posmod(int(uv.y * image.get_height()), image.get_height()))


func _saturation(colour: Vector3) -> float:
	var most := maxf(colour.x, maxf(colour.y, colour.z))
	return (most - minf(colour.x, minf(colour.y, colour.z))) / most if most > 0.0 else 0.0


## The boar stands still in the clearing, 30 m off; she goes about her business.
func _calm() -> void:
	var start := sow.global_position
	var farthest := 0.0
	var farthest_home := 0.0
	var seen: Array[StringName] = []
	var stray := ""
	for frame in range(CALM_FRAMES):
		await physics_frame
		var playing := StringName(sow.animation_player.current_animation)
		if not seen.has(playing):
			seen.append(playing)
		if stray == "" and (sow.state != Sow.State.CALM or not Sow.CALM_ANIMATIONS.has(playing)):
			stray = "at frame %d she is %s playing '%s'" % [frame, Sow.State.keys()[sow.state], playing]
		farthest = maxf(farthest, _flat(sow.global_position - start).length())
		farthest_home = maxf(farthest_home, _flat(sow.global_position - home.global_position).length())
	_check(stray == "", "with the boar still, the sow stays calm and plays only Idle or Walk (saw %s%s)"
		% [seen, "; " + stray if stray != "" else ""])
	_check(farthest > 2.0, "the calm sow moves about (farthest %.1f m from where she started in %d s)" % [farthest, CALM_FRAMES / 60])
	_check(farthest_home <= HOME_RANGE + 0.5,
		"the calm sow stays within %.0f m of the Wallow (farthest %.1f m)" % [HOME_RANGE, farthest_home])
	await _shot_at_wallow()


## The fox stands beside her for 5 s, with the boar far off: neither reacts.
func _ignores_the_fox() -> void:
	_check(_distance() > 12.0, "the boar is far from the sow before the fox joins her (%.1f m)" % _distance())
	var fox_start := sow.global_position + Vector3(1.2, 0.0, 0.6)
	fox.global_position = fox_start + Vector3.UP * 0.05
	fox.velocity = Vector3.ZERO
	var reacted := ""
	for frame in range(300):
		await physics_frame
		if reacted == "" and (sow.state != Sow.State.CALM or fox.state != Fox.State.CALM):
			reacted = "at frame %d the sow is %s and the fox %s" % [frame, Sow.State.keys()[sow.state], Fox.State.keys()[fox.state]]
	_check(reacted == "", "with the fox beside her, the sow and the fox both stay calm%s" % ("; " + reacted if reacted != "" else ""))
	fox.global_position = Vector3(-8.0, 0.05, -9.0)
	fox.velocity = Vector3.ZERO


## The places see only the boar's layer: the sow standing in each counts nothing.
func _places_never_see_her(places: Array[Node]) -> void:
	for place: Place in places:
		_teleport_sow(place.global_position)
		await _physics_frames(10)
	var found := places.filter(func(place: Place) -> bool: return place.found)
	_check(counter.text == "Places found 0 / 5" and found.is_empty() and card.modulate.a == 0.0,
		"the sow in every place finds none (counter '%s', %d found)" % [counter.text, found.size()])


## Stands her at spots about the Wallow and far from it, and in the middle of
## every other place, and has her choose calm walks there. Every spot must give
## her somewhere to walk; at home every walk ends within her home range, away
## from it no walk ends more than DETOUR_SLACK farther from home, and where
## the way home is open, as from the spots 22–34 m off, three in four lead her
## nearer (the rest go round what stands in a narrow way); from the spots in
## HOMECOMINGS, where a place or a trunk stands across the way home, walks are
## found all the same; none ends outside the wood, or in or across
## another place's area (from inside one, it ends outside it). With the boar
## standing near, none takes her within her comfort distance of it.
func _calm_walks(places: Array[Node]) -> void:
	var at_home: Array[Vector3] = [home.global_position]
	for index in range(8):
		var bearing := TAU * float(index) / 8.0
		at_home.append(_free_spot(home.global_position + Vector3(cos(bearing), 0.0, sin(bearing)) * 12.0))
	var away: Array[Vector3] = []
	for index in range(6):
		var bearing := TAU * float(index) / 6.0 + 0.4
		for reach in [22.0, 34.0]:
			var spot: Vector3 = home.global_position + Vector3(cos(bearing), 0.0, sin(bearing)) * reach
			if _flat(spot).length() < 43.0:
				away.append(_free_spot(spot))
	for place: Place in places:
		if place != home:
			away.append(place.global_position)
	# The boar out of the wood; walks beside a boar standing near come after.
	var boar_was := boar.global_position
	boar.global_position = Vector3(0.0, 0.05, 2.0) - _flat(home.global_position).normalized() * 400.0 + Vector3.DOWN * 50.0
	boar.velocity = Vector3.ZERO
	var walks := 0
	var faults: Array[String] = []
	for start in at_home + away + HOMECOMINGS.slice(1):
		var starts_home := at_home.has(start)
		var stranded := HOMECOMINGS.has(start)
		_teleport_sow(start)
		await _physics_frames(2)
		var from := _flat(sow.global_position)
		var from_here := 0
		var homeward := 0
		for sample in range(WALK_SAMPLES):
			# Where a way home is open, each sample starts with no detour under way.
			if not stranded:
				sow.detour_side = 0.0
			if not sow._start_walk():
				continue
			from_here += 1
			var to := _flat(sow.target)
			var fault := _stray_walk(from, to, places)
			if fault == "" and starts_home and to.distance_to(_flat(home.global_position)) > HOME_RANGE:
				fault = "(%.1f, %.1f) is %.1f m from the Wallow" % [to.x, to.z, to.distance_to(_flat(home.global_position))]
			var nearer := from.distance_to(_flat(home.global_position)) - to.distance_to(_flat(home.global_position))
			if nearer > 0.0:
				homeward += 1
			if fault == "" and not starts_home and nearer < -DETOUR_SLACK:
				fault = "(%.1f, %.1f) to (%.1f, %.1f) goes %.1f m farther from home" % [from.x, from.z, to.x, to.z, -nearer]
			if fault != "" and faults.size() < 4:
				faults.append(fault)
		walks += from_here
		if from_here < WALK_SAMPLES / 4:
			faults.append("%d walks from (%.1f, %.1f)" % [from_here, from.x, from.z])
		elif not starts_home and not stranded and homeward < from_here * 3 / 4:
			faults.append("only %d of %d walks from (%.1f, %.1f) lead nearer home" % [homeward, from_here, from.x, from.z])
	# With the boar standing just outside her comfort distance, on four sides:
	# walks away are found, and none takes her within that distance of it.
	var boar_start := boar_was
	for index in range(4):
		var bearing := TAU * float(index) / 4.0 + 0.2
		_teleport_sow(home.global_position)
		boar.global_position = home.global_position + Vector3(cos(bearing), 0.0, sin(bearing)) * (sow.comfort_distance + 0.6) + Vector3.UP * 0.05
		boar.velocity = Vector3.ZERO
		await _physics_frames(2)
		var from := _flat(sow.global_position)
		var at := _flat(boar.global_position)
		var from_here := 0
		for sample in range(WALK_SAMPLES):
			if not sow._start_walk():
				continue
			from_here += 1
			var closest := Geometry3D.get_closest_point_to_segment(at, from, _flat(sow.target)).distance_to(at)
			if closest < sow.comfort_distance and faults.size() < 4:
				faults.append("(%.1f, %.1f) to (%.1f, %.1f) passes %.1f m from the boar" % [from.x, from.z, sow.target.x, sow.target.z, closest])
		walks += from_here
		if from_here < WALK_SAMPLES / 4:
			faults.append("%d walks with the boar %.1f m off" % [from_here, from.distance_to(at)])
	boar.global_position = boar_start
	boar.velocity = Vector3.ZERO
	sow._start_stationary(&"Idle")
	_check(faults.is_empty(),
		"the calm sow finds walks everywhere, within %.0f m of the Wallow at home, homeward away from it or round what stands in the way, in the wood, out of the other places and clear of a boar standing near (%d walks from %d spots%s)"
			% [HOME_RANGE, walks, at_home.size() + away.size() + HOMECOMINGS.size() - 1 + 4, "; " + "; ".join(faults) if not faults.is_empty() else ""])


## Why a walk strays, or "" if it does not. A walk that starts inside a place
## must end outside it; the Wallow is her home and may hold her.
func _stray_walk(from: Vector3, to: Vector3, places: Array[Node]) -> String:
	if to.length() > CALM_REACH:
		return "(%.1f, %.1f) is %.1f m from the centre" % [to.x, to.z, to.length()]
	for place: Place in places:
		if place == home:
			continue
		var area_radius: float = place.get_node("CollisionShape3D").shape.radius
		var centre := _flat(place.global_position)
		var closest := Geometry3D.get_closest_point_to_segment(centre, from, to)
		if from.distance_to(centre) < area_radius:
			closest = to
		if closest.distance_to(centre) < area_radius:
			return "(%.1f, %.1f) to (%.1f, %.1f) goes through %s" % [from.x, from.z, to.x, to.z, place.place_name]
	return ""


## The boar comes at her from CHASE_START away, re-aimed every physics frame,
## walking, running, or walking and attacking once within ATTACK_FROM; then it
## stops.
func _chase(sow_start: Vector3, towards_boar: Vector3, mode: Mode, label: String) -> void:
	_teleport_sow(sow_start)
	# She grazes where she stands until the boar comes, so that where each chase
	# begins does not hang on how long her first idle happens to last.
	sow.activity_time_left = 30.0
	boar.global_position = sow.global_position + _flat(towards_boar).normalized() * CHASE_START + Vector3.UP * 0.05
	boar.velocity = Vector3.ZERO
	await _physics_frames(4)
	boar._set_locomotion(&"Run" if mode == Mode.RUN else &"Idle")
	chase_speed = boar.run_speed if mode == Mode.RUN else boar.walk_speed
	chase_frame = 0
	check_position = boar.global_position
	last_boar_position = boar.global_position
	boar_travel = 0.0
	sidestep_frames = 0
	min_distance = INF
	wary_at = -1.0
	ran_at = -1.0
	ran_first = false
	step_at_wary = -1
	furthest_step = 0
	began_at = -1.0
	stepped_at = -1.0
	attack_at = -1.0
	var not_running := 0
	chasing = true
	Input.action_press("move_forward")
	for frame in range(CHASE_FRAMES):
		await physics_frame
		# The clip the boar played in the frame just run: `Run` while he runs.
		if mode == Mode.RUN and StringName(boar.animation_player.current_animation) != &"Run":
			not_running += 1
		# A scare switches key 3's run mode off (owner decision 3 of the
		# courtship slice, 2026-09-25); the running boar keeps on running, as a
		# player holding RT does. Set before the boar's physics this frame, and
		# the boar moves before the sow, so it runs every frame of the chase.
		if mode == Mode.RUN and not boar.is_run_mode():
			boar.locomotion_mode = &"Run"
		if mode == Mode.ATTACK and not boar.is_attacking() and _distance() < ATTACK_FROM:
			if attack_at < 0.0:
				attack_at = _distance()
			_press_attack(attack_next)
			attack_next = &"Attack2" if attack_next == &"Attack1" else &"Attack1"
		if frame == 300 and label.begins_with("walking from the east"):
			await _shot_chase("sow_walking_off")
		if frame == 75 and mode == Mode.RUN and sow_start.z == 6.0:
			await _shot_chase("sow_running")
	Input.action_release("move_forward")
	chasing = false
	boar._set_locomotion(&"Idle")

	var possible := chase_speed * CHASE_FRAMES / 60.0
	_check(boar_travel >= possible * CHASE_COVERED,
		"%s, the chase happens: the boar covers %.0f m of %.0f m" % [label, boar_travel, possible])
	if mode == Mode.RUN:
		_check(not_running == 0,
			"%s, the boar runs all the way, playing `Run` in every frame of the chase (%d frames not)" % [label, not_running])
	match mode:
		Mode.WALK, Mode.CORNER:
			# Iteration 8: in the courtship's first step she leads a walking
			# boar on and steps on ahead of him, and never takes fright.
			_check(absf(began_at - sow.comfort_distance) <= REACTION_SLACK and began_at < fox.comfort_distance and wary_at < 0.0
					and absf(stepped_at - STEP_AHEAD) <= REACTION_SLACK,
				"%s, the walking boar begins the courtship at her comfort distance of %.1f m, closer than the fox's %.1f m, and she never takes fright: she steps on ahead once he is within %.1f m (began %s, stepped ahead %s, took fright %s)"
					% [label, sow.comfort_distance, fox.comfort_distance, STEP_AHEAD, _at(began_at), _at(stepped_at), _at(wary_at)])
			var cornered := mode == Mode.CORNER
			_check((ran_at < 0.0 and not cornered) or absf(ran_at - sow.run_distance) <= REACTION_SLACK,
				"%s, she runs %s the walking boar corners her within %.1f m (%s)"
					% [label, "when" if cornered else "only if", sow.run_distance, "ran " + _at(ran_at) if ran_at >= 0.0 else "never ran"])
		Mode.RUN:
			_check(absf(wary_at - sow.alarm_distance) <= REACTION_SLACK and absf(ran_at - sow.alarm_distance) <= REACTION_SLACK,
				"%s, she runs when the running boar comes within %.1f m (moves off %s, runs %s)"
					% [label, sow.alarm_distance, _at(wary_at), _at(ran_at)])
		Mode.ATTACK:
			_check(attack_at > sow.comfort_distance and absf(wary_at - attack_at) <= REACTION_SLACK and ran_first,
				"%s, she runs as soon as the boar attacks, %s, outside her comfort distance (moves off %s, %s)"
					% [label, _at(attack_at), _at(wary_at), "running" if ran_first else "walking"])
	var walking := mode == Mode.WALK or mode == Mode.CORNER
	_check((furthest_step == 1 if walking else step_at_wary == 0 and furthest_step == 0) and not sow.bonded,
		"%s, %s, and the courtship gets no further than step 1, where the floor holds (step %d when she moved off, step %d at most)"
			% [label, "the walking boar begins the courtship" if walking else "no courtship begins", step_at_wary, furthest_step])
	_check(min_distance >= DISTANCE_FLOOR, "%s, the boar never gets within %.1f m of her (closest %.1f m)" % [label, DISTANCE_FLOOR, min_distance])
	await _settles(label)


## Settling is timed from when the boar has stopped: it coasts a few frames
## after the key is let go, and may still come on. Within SETTLE_FRAMES she is
## calm, and stays calm for 3 s. If she was still wary when it stopped, she
## settles only beyond her settle distance; if she was already calm, it
## stopped beyond her comfort distance.
func _settles(label: String) -> void:
	var stopped := false
	for frame in range(60):
		if _flat(boar.velocity).length() < 0.05 and not boar.is_attacking():
			stopped = true
			break
		await physics_frame
	var wary_at_stop := sow.state == Sow.State.WARY
	var settled_at := -1
	var settled_distance := 0.0
	for frame in range(SETTLE_FRAMES):
		if sow.state == Sow.State.CALM:
			settled_at = frame
			settled_distance = _distance()
			break
		await physics_frame
	var steady := stopped and settled_at >= 0
	for frame in range(180):
		await physics_frame
		if sow.state != Sow.State.CALM or not Sow.CALM_ANIMATIONS.has(StringName(sow.animation_player.current_animation)):
			steady = false
	var settled := ("calm %.1f s after the boar stopped, %.1f m from it" % [settled_at / 60.0, settled_distance]
		if settled_at >= 0 else "not calm %d s after the boar stopped" % (SETTLE_FRAMES / 60))
	# Leading him in the courtship's first step, she may be as near as her
	# step-ahead distance when he stops; she waits for him there.
	var leading := not wary_at_stop and sow.courtship_step == 1
	var beyond: float = sow.settle_distance if wary_at_stop else sow.follow_near_distance if leading else sow.comfort_distance
	_check(steady and settled_distance >= beyond,
		"%s, once the boar stops she %s beyond %.1f m and goes back to her business (%s, playing '%s')"
			% [label, "settles" if wary_at_stop else "is already calm, waiting for him in the courtship," if leading else "is already calm",
				beyond, settled, sow.animation_player.current_animation])


## The boar stands still and attacks once; she runs within her alarm distance,
## and not beyond it.
func _standing_attack(distance: float, attack: StringName, runs: bool, in_run_mode := false) -> void:
	_teleport_sow(home.global_position)
	var way := Vector3(1.0, 0.0, 0.3).normalized()
	boar.global_position = sow.global_position + way * distance + Vector3.UP * 0.05
	boar.velocity = Vector3.ZERO
	boar._set_locomotion(&"Idle")
	await _physics_frames(10)
	var label := "the boar standing %.0f m off and attacking (%s)%s" % [distance, attack, " in run mode" if in_run_mode else ""]
	if in_run_mode:
		# Key 3, standing: a standing boar in run mode does not frighten her.
		_key_tap(KEY_3)
		await _physics_frames(2)
	var was_run_mode: bool = boar.is_run_mode()
	var calm_before := sow.state == Sow.State.CALM
	_press_attack(attack)
	var reacted_at := -1
	var ran := false
	var closest := INF
	var run_mode_after := true
	var clip_after := &""
	for frame in range(120):
		await physics_frame
		closest = minf(closest, _distance())
		ran = ran or sow.running
		if reacted_at < 0 and sow.state == Sow.State.WARY:
			reacted_at = frame
		if reacted_at >= 0 and frame == reacted_at + ATTACK_GOES_ON:
			run_mode_after = boar.is_run_mode()
			clip_after = StringName(boar.animation_player.current_animation)
	if in_run_mode:
		_check(was_run_mode and reacted_at >= 0 and not run_mode_after and clip_after == attack,
			"%s, the scare switches run mode off without cutting the attack short: %d frames after she takes fright, run mode is %s and '%s' plays (run mode was %s before)"
				% [label, ATTACK_GOES_ON, "on" if run_mode_after else "off", clip_after, "on" if was_run_mode else "off"])
		boar._set_locomotion(&"Idle")
	if runs:
		_check(calm_before and reacted_at >= 0 and reacted_at <= 3 and ran and closest >= DISTANCE_FLOOR,
			"%s, she runs at once (%s, closest %.1f m)" % [label, "after %d frame(s)" % reacted_at if reacted_at >= 0 else "never", closest])
		await _settles(label)
	else:
		_check(calm_before and reacted_at < 0,
			"%s, beyond her alarm distance of %.1f m, she stays calm (%s)"
				% [label, sow.alarm_distance, "reacted after %d frame(s)" % reacted_at if reacted_at >= 0 else "calm"])


## Left far from the Wallow, with the boar out of the way, she walks home from
## every spot in HOMECOMINGS within HOME_WITHIN, never drifting more than
## DRIFT_LIMIT farther out than where she was left.
func _goes_home() -> void:
	var late: Array[String] = []
	var slowest := 0.0
	var drifts: Array[String] = []
	var widest := 0.0
	for start: Vector3 in HOMECOMINGS:
		_teleport_sow(start)
		boar.global_position = Vector3(0.0, 0.05, 2.0) - _flat(home.global_position).normalized() * 400.0 + Vector3.DOWN * 50.0
		boar.velocity = Vector3.ZERO
		var left_at := _flat(start - home.global_position).length()
		var farthest := left_at
		var home_at := -1
		for frame in range(HOME_WITHIN):
			await physics_frame
			var from_home := _flat(sow.global_position - home.global_position).length()
			farthest = maxf(farthest, from_home)
			if from_home <= HOME_RANGE:
				home_at = frame
				break
		widest = maxf(widest, farthest - left_at)
		if farthest - left_at > DRIFT_LIMIT:
			drifts.append("from (%.1f, %.1f) she got %.1f m farther out" % [start.x, start.z, farthest - left_at])
		if home_at < 0:
			late.append("from (%.1f, %.1f) not in %d s, at (%.1f, %.1f)"
				% [start.x, start.z, HOME_WITHIN / 60, sow.global_position.x, sow.global_position.z])
		else:
			slowest = maxf(slowest, home_at / 60.0)
	_check(late.is_empty(), "left at %d spots 29–69 m from the Wallow, behind places and against trunks, she walks back within %.0f m of it (%s)"
		% [HOMECOMINGS.size(), HOME_RANGE, "slowest %.0f s" % slowest if late.is_empty() else "; ".join(late)])
	_check(drifts.is_empty(), "on her way home she never gets more than %.0f m farther out than where she was left (at most %.1f m%s)"
		% [DRIFT_LIMIT, widest, "; " + "; ".join(drifts) if not drifts.is_empty() else ""])
	# A chase can carry her off while she is going round something: she starts
	# round the trunk at (-13.9, -14.7), 33 m from home, and is carried to
	# (34, -20), 69 m out behind the Old Oak, with her detour still under way.
	_teleport_sow(HOMECOMINGS[7])
	var detouring: bool = sow._start_walk() and sow.detour_side != 0.0
	_carry_sow(HOMECOMINGS[2])
	var carried_home := -1
	for frame in range(HOME_WITHIN):
		await physics_frame
		if _flat(sow.global_position - home.global_position).length() <= HOME_RANGE:
			carried_home = frame
			break
	_check(detouring and carried_home >= 0,
		"carried from (%.1f, %.1f) to (%.1f, %.1f) while going round a trunk, she still walks home (%s)"
			% [HOMECOMINGS[7].x, HOMECOMINGS[7].z, HOMECOMINGS[2].x, HOMECOMINGS[2].z,
				("in %.0f s" % (carried_home / 60.0) if carried_home >= 0 else "not in %d s, at (%.1f, %.1f)" % [HOME_WITHIN / 60, sow.global_position.x, sow.global_position.z])
				+ ("" if detouring else "; no detour was under way")])


## Runs before every physics frame: steers the chasing boar and keeps the
## tallies. Like a player, the boar sidesteps for half a second when a tree
## holds it up, the other way each time.
func _watch() -> void:
	if sow == null or not sow.is_inside_tree():
		return
	max_radius = maxf(max_radius, _flat(sow.global_position).length())
	max_height = maxf(max_height, sow.global_position.y)
	min_height = minf(min_height, sow.global_position.y)
	_note_settling()
	if not chasing:
		return
	var distance := _distance()
	min_distance = minf(min_distance, distance)
	boar_travel += _flat(boar.global_position - last_boar_position).length()
	last_boar_position = boar.global_position
	furthest_step = maxi(furthest_step, sow.courtship_step)
	if sow.courtship_step > 0 and began_at < 0.0:
		began_at = distance
	if sow.stepping_ahead and stepped_at < 0.0:
		stepped_at = distance
	if sow.state == Sow.State.WARY and wary_at < 0.0:
		wary_at = distance
		ran_first = sow.running
		step_at_wary = sow.courtship_step
	if sow.running and ran_at < 0.0:
		ran_at = distance
	var way := sow.global_position - boar.global_position
	chase_frame += 1
	if sidestep_frames > 0:
		sidestep_frames -= 1
		way = _flat(way).rotated(Vector3.UP, sidestep_sign * PI * 0.5)
	elif chase_frame % 20 == 0:
		if _flat(boar.global_position - check_position).length() < chase_speed * 20.0 / 60.0 * 0.3:
			sidestep_frames = 30
			sidestep_sign = -sidestep_sign
		check_position = boar.global_position
	_aim_camera(way)


## Counts her settles, and notes one that came before the boar kept its
## distance, by the boar's approach as she saw it.
func _note_settling() -> void:
	var from_boar := _flat(sow.global_position - boar.global_position)
	var distance := from_boar.length()
	var approach := _flat(boar.velocity).dot(from_boar / distance) if distance > 0.001 else 0.0
	recent.append([approach, boar.is_attacking() and distance < sow.alarm_distance])
	if recent.size() > 55:
		recent.pop_front()
	if last_state == Sow.State.WARY and sow.state == Sow.State.CALM:
		settles += 1
		var coming := recent.any(func(frame: Array) -> bool: return frame[0] >= COMING_ON or frame[1])
		if distance <= sow.far_distance - 0.1 and (distance < sow.settle_distance - 0.1 or coming) and early_settles.size() < 3:
			early_settles.append("at (%.1f, %.1f), %.1f m from the boar%s"
				% [sow.global_position.x, sow.global_position.z, distance, ", still coming on" if coming else ""])
	last_state = sow.state


## Puts the camera straight behind the boar, facing `way`; the boar walks
## relative to the camera, so forward is then `way`.
func _aim_camera(way: Vector3) -> void:
	way = _flat(way)
	if way.length_squared() < 0.0001:
		return
	way = way.normalized()
	world.orbit_yaw = atan2(-way.x, -way.z)
	var look := boar.global_position + Vector3.UP * 0.62
	var across: float = cos(world.orbit_pitch) * world.camera_distance
	world.camera.global_position = look + Vector3(sin(world.orbit_yaw) * across,
		sin(world.orbit_pitch) * world.camera_distance, cos(world.orbit_yaw) * across)
	world.camera.look_at(look, Vector3.UP)


## Presses and lets go the boar's attack key, 4 for Attack1 and Shift+4 for
## Attack2, as a player does.
func _press_attack(attack: StringName) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = KEY_4
		event.keycode = KEY_4
		event.shift_pressed = attack == &"Attack2"
		event.pressed = pressed
		Input.parse_input_event(event)


## Presses and lets go a key, as a player does.
func _key_tap(key: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = key
		event.keycode = key
		event.pressed = pressed
		Input.parse_input_event(event)


## `spot`, moved round the Wallow until no tree or stone stands on it.
func _free_spot(spot: Vector3) -> Vector3:
	var probe := SphereShape3D.new()
	probe.radius = 0.6
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = probe
	query.collision_mask = 1
	var centre := _flat(home.global_position)
	for turn in range(24):
		var candidate := centre + _flat(spot - centre).rotated(Vector3.UP, 0.1 * turn)
		query.transform = Transform3D(Basis(), candidate + Vector3.UP * 0.8)
		if world.get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty():
			return candidate
	return spot


func _distance() -> float:
	return _flat(sow.global_position - boar.global_position).length()


func _at(distance: float) -> String:
	return "at %.1f m" % distance if distance >= 0.0 else "never"


func _teleport_sow(spot: Vector3) -> void:
	sow.global_position = _flat(spot) + Vector3.UP * 0.05
	sow.velocity = Vector3.ZERO
	sow.state = Sow.State.CALM
	sow.running = false
	sow.steer = Vector3.ZERO
	sow.detour_side = 0.0
	sow._start_stationary(&"Idle")
	sow.courtship_step = 0
	sow.resume_step = 0
	sow.stepping_ahead = false
	last_state = Sow.State.CALM
	recent.clear()


## Moves her as a chase would, leaving what she was doing on the way home as
## it was.
func _carry_sow(spot: Vector3) -> void:
	sow.global_position = _flat(spot) + Vector3.UP * 0.05
	sow.velocity = Vector3.ZERO
	sow.state = Sow.State.CALM
	sow.running = false
	sow.steer = Vector3.ZERO
	sow._start_stationary(&"Idle")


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
		push_error("test_sow: FAIL — " + message)


# --- Frames --------------------------------------------------------------------

func _taking_shots() -> bool:
	return shots_dir != "" and DisplayServer.get_name() != "headless"


## The sow held still in front of the boar in the clearing, both side-on to the
## camera and at the same depth, so their sizes and coats compare truly.
func _shot_beside_boar() -> void:
	if not _taking_shots():
		return
	var sow_start := sow.global_position
	sow.set_physics_process(false)
	boar.global_position = Vector3(0.0, 0.03, 2.0)
	boar.rotation.y = PI * 0.5
	await _physics_frames(10)
	sow.global_position = Vector3(-2.6, -0.15, 2.0)
	sow.rotation.y = PI * 0.5
	sow.animation_player.speed_scale = 1.0
	sow.animation_player.play(&"Idle")
	world.orbit_pitch = 0.12
	world.camera_distance = 5.5
	for frame in range(45):
		_aim_camera(Vector3(0.0, 0.0, -1.0))
		# Half-way between them, so both are framed.
		world.camera.global_position.x -= 1.3
		await process_frame
	await _shot("sow_beside_boar")
	world.orbit_pitch = 0.46
	world.camera_distance = 5.8
	_teleport_sow(sow_start)
	sow.set_physics_process(true)
	await _physics_frames(2)


## Her at home beside the mud and the pond, held still and side-on, then a
## close look at her head and coat; the orbit camera is paused, and she goes
## back to where she grazed.
func _shot_at_wallow() -> void:
	if not _taking_shots():
		return
	var grazed := sow.global_position
	var facing := sow.rotation.y
	sow.set_physics_process(false)
	world.set_process(false)
	var middle := home.global_position
	sow.global_position = middle + Vector3(0.5, -0.15, 1.0)
	sow.rotation.y = PI * 0.5
	sow.animation_player.speed_scale = 1.0
	sow.animation_player.play(&"Idle")
	world.camera.global_position = middle + Vector3(1.5, 1.8, 8.0)
	world.camera.look_at(middle + Vector3(-1.5, 0.3, 0.5), Vector3.UP)
	await _physics_frames(10)
	await _shot("sow_at_wallow")
	# On the mud's far side from the pond, clear of the reeds.
	sow.global_position = middle + Vector3(2.5, -0.15, 2.0)
	var ahead := -sow.global_basis.z
	world.camera.global_position = sow.global_position + ahead.rotated(Vector3.UP, 0.8) * 2.8 + Vector3.UP * 0.9
	world.camera.look_at(sow.global_position + Vector3.UP * 0.35, Vector3.UP)
	await _physics_frames(3)
	await _shot("sow_close")
	sow.global_position = grazed
	sow.rotation.y = facing
	sow.set_physics_process(true)
	world.set_process(true)


## Mid-chase, the boar and the sow from the side, low enough to be under the
## crowns and on a side with no trunk in the way, with the chase paused for
## the few frames the shot takes.
func _shot_chase(shot_name: String) -> void:
	if not _taking_shots():
		return
	chasing = false
	sow.set_physics_process(false)
	boar.set_physics_process(false)
	world.set_process(false)
	var middle := (sow.global_position + boar.global_position) * 0.5
	var across := _flat(sow.global_position - boar.global_position).normalized().cross(Vector3.UP)
	var space := world.get_world_3d().direct_space_state
	for side in [1.0, -1.0, 1.6, -1.6]:
		var spot: Vector3 = middle + across * side * (_distance() * 0.5 + 4.0) + Vector3.UP * 1.3
		var clear := true
		for animal: Node3D in [sow, boar]:
			var ray := PhysicsRayQueryParameters3D.create(spot, animal.global_position + Vector3.UP * 0.5, 1)
			clear = clear and space.intersect_ray(ray).is_empty()
		world.camera.global_position = spot
		if clear:
			break
	world.camera.look_at(middle + Vector3.UP * 0.4, Vector3.UP)
	await _physics_frames(2)
	await _shot(shot_name)
	world.set_process(true)
	boar.set_physics_process(true)
	sow.set_physics_process(true)
	chasing = true


func _shot(shot_name: String) -> void:
	if not _taking_shots():
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots_dir.path_join(shot_name + ".png"))
