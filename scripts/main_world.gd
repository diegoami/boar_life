extends Node3D

## The earth bank that rings the wood: a torus sunk into the ground, so its inner
## foot is at about 50.4 m and its crest 3 m high at BANK_CENTRE.
const BANK_CENTRE := 55.0
const BANK_TUBE := 5.0
const BANK_SINK := 2.0
const WOOD_RADIUS := 47.0
const CLEARING_RADIUS := 13.0
const TRAIL_START_Z := 11.0
const TRAIL_END_Z := -41.0
const TRAIL_CLEARANCE := 3.0
const CLOSING_CARD := "The wood knows you now."
## Shown when the courtship is won and the sow and the boar are a couple.
const BOND_CARD := "She walks with you now."
## Shown when the piglets are born, with their number in words.
const BIRTH_CARD := "%s piglets are born."
const NUMBERS: Array[String] = ["No", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight"]
## The camera's tilt above the boar, about 3° to 70°, and its distance from the
## boar, 3 m to 12 m.
const PITCH_MIN := 0.052
const PITCH_MAX := 1.22
const ZOOM_MIN := 3.0
const ZOOM_MAX := 12.0

@onready var boar: CharacterBody3D = $Boar
@onready var camera: Camera3D = $Camera3D
@onready var place_counter: Label = $Interface/PlaceCounter
@onready var place_card: Label = $Interface/PlaceCard
@onready var sow: Sow = $Sow

var camera_distance := 5.8
var orbit_yaw := 0.0
var orbit_pitch := 0.46
var mouse_sensitivity := 0.003
var controller_look_speed := 2.2
var controller_deadzone := 0.16
## One notch of the mouse wheel moves the camera 12% nearer or farther; holding
## the D-pad up or down, it goes from nearest to farthest in about 1.5 s. The
## camera glides to the new distance.
var zoom_notch := 1.12
var zoom_pad_rate := 0.9

var places: Array[Place] = []
var places_found := 0
var card_queue: Array[String] = []
var card_tween: Tween

func _ready() -> void:
	for child in $Places.get_children():
		if child is Place:
			places.append(child)
			child.discovered.connect(_on_place_discovered)
	_build_bank()
	_build_wood()
	_build_landmarks()
	_build_path()
	_build_grass()
	sow.bonded_with_boar.connect(_queue_card.bind(BOND_CARD))
	sow.piglets_born.connect(_on_piglets_born)
	place_card.modulate.a = 0.0
	_update_counter()
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT:
				# The right button also holds free look, which the boar reads.
				Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			MOUSE_BUTTON_WHEEL_UP:
				_zoom(1.0 / pow(zoom_notch, _wheel_notches(event)))
			MOUSE_BUTTON_WHEEL_DOWN:
				_zoom(pow(zoom_notch, _wheel_notches(event)))
	elif event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_turn_view(-event.relative.x * mouse_sensitivity, -event.relative.y * mouse_sensitivity)

func _process(delta: float) -> void:
	var controller_look := _get_controller_look()
	_turn_view(-controller_look.x * controller_look_speed * delta, -controller_look.y * controller_look_speed * delta)
	var zoom_pad := Input.get_axis("zoom_in", "zoom_out")
	if zoom_pad != 0.0:
		_zoom(exp(zoom_pad * zoom_pad_rate * delta))

	var horizontal_distance := cos(orbit_pitch) * camera_distance
	var camera_offset := Vector3(
		sin(orbit_yaw) * horizontal_distance,
		sin(orbit_pitch) * camera_distance,
		cos(orbit_yaw) * horizontal_distance
	)
	var look_target := boar.global_position + Vector3.UP * 0.62
	var desired := look_target + camera_offset
	camera.global_position = camera.global_position.lerp(desired, 1.0 - exp(-4.0 * delta))
	camera.look_at(look_target, Vector3.UP)

## The right stick, from any pad: nothing inside the deadzone, and outside it
## the stick's own tilt, not rescaled from the deadzone's edge. A zero deadzone
## in get_vector passes the raw values through, capped at length 1.
func _get_controller_look() -> Vector2:
	var value := Input.get_vector("look_left", "look_right", "look_up", "look_down", 0.0)
	if value.length() < controller_deadzone:
		return Vector2.ZERO
	return value

## Swings the camera round the boar and tilts it, within the tilt bounds.
func _turn_view(yaw: float, pitch: float) -> void:
	orbit_yaw += yaw
	orbit_pitch = clampf(orbit_pitch + pitch, PITCH_MIN, PITCH_MAX)

## Moves the camera `factor` times as far from the boar, within the zoom bounds.
func _zoom(factor: float) -> void:
	camera_distance = clampf(camera_distance * factor, ZOOM_MIN, ZOOM_MAX)

## How many notches a wheel event turned; precise touchpads report fractions,
## and some platforms report nothing, which counts as one.
func _wheel_notches(event: InputEventMouseButton) -> float:
	return event.factor if event.factor > 0.0 else 1.0

# --- Discovery ---------------------------------------------------------------

func _on_place_discovered(place: Place) -> void:
	places_found += 1
	_update_counter()
	_queue_card(place.place_name)
	if places_found == places.size():
		_queue_card(CLOSING_CARD)

func _on_piglets_born(count: int) -> void:
	_queue_card(BIRTH_CARD % (NUMBERS[count] if count < NUMBERS.size() else str(count)))

func _update_counter() -> void:
	place_counter.text = "Places found %d / %d" % [places_found, places.size()]

func _queue_card(text: String) -> void:
	card_queue.append(text)
	if card_tween == null or not card_tween.is_running():
		_show_next_card()

func _show_next_card() -> void:
	if card_queue.is_empty():
		return
	place_card.text = card_queue.pop_front()
	place_card.modulate.a = 0.0
	card_tween = create_tween()
	card_tween.tween_property(place_card, "modulate:a", 1.0, 0.4)
	card_tween.tween_interval(2.2)
	card_tween.tween_property(place_card, "modulate:a", 0.0, 0.6)
	card_tween.finished.connect(_show_next_card)

# --- The wood ----------------------------------------------------------------

func _build_bank() -> void:
	var bank := MeshInstance3D.new()
	bank.name = "Bank"
	var bank_mesh := TorusMesh.new()
	bank_mesh.inner_radius = BANK_CENTRE - BANK_TUBE
	bank_mesh.outer_radius = BANK_CENTRE + BANK_TUBE
	bank_mesh.rings = 160
	bank_mesh.ring_segments = 14
	bank_mesh.material = _material(Color("#3e4a2c"), 1.0)
	bank.mesh = bank_mesh
	bank.position.y = -BANK_SINK
	$Decor.add_child(bank)
	bank.create_trimesh_collision()

func _bank_height(radius: float) -> float:
	var across := radius - BANK_CENTRE
	return -BANK_SINK + sqrt(max(0.0, BANK_TUBE * BANK_TUBE - across * across))

func _trail_x(z: float) -> float:
	return sin(z * 0.2) * 1.6

## True where scattered trees and rocks may stand: in the wood, outside the
## clearing, off the trail, and clear of every place.
func _is_open_ground(spot: Vector3) -> bool:
	var radius := Vector2(spot.x, spot.z).length()
	if radius < CLEARING_RADIUS or radius > WOOD_RADIUS:
		return false
	if spot.z > TRAIL_END_Z - 5.0 and spot.z < TRAIL_START_Z + 2.0:
		if abs(spot.x - _trail_x(spot.z)) < TRAIL_CLEARANCE:
			return false
	for place in places:
		var offset := place.global_position - spot
		offset.y = 0.0
		if offset.length() < place.clear_radius:
			return false
	return true

func _build_wood() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20260920
	var bark := _material(Color("#4b3025"), 0.95)
	var needles := _material(Color("#254d32"), 0.9)
	var needles_light := _material(Color("#3b6840"), 0.9)
	var rock_mat := _material(Color("#69706a"), 1.0)

	var planted := 0
	var attempts := 0
	while planted < 170 and attempts < 4000:
		attempts += 1
		var angle := rng.randf_range(0.0, TAU)
		var radius := sqrt(rng.randf_range(CLEARING_RADIUS * CLEARING_RADIUS, WOOD_RADIUS * WOOD_RADIUS))
		var spot := Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
		if not _is_open_ground(spot):
			continue
		var tree_height := rng.randf_range(3.8, 7.5)
		_add_conifer(spot, tree_height, rng.randf_range(0.0, TAU), true, bark,
			needles if planted % 2 == 0 else needles_light)
		planted += 1

	# The edge: a dense ring on the bank, tall enough to read as the wood's end.
	for index in range(150):
		var angle := TAU * float(index) / 150.0 + rng.randf_range(-0.015, 0.015)
		var radius := rng.randf_range(BANK_CENTRE - 1.5, BANK_CENTRE + 2.5)
		var spot := Vector3(cos(angle) * radius, _bank_height(radius), sin(angle) * radius)
		_add_conifer(spot, rng.randf_range(6.5, 10.0), rng.randf_range(0.0, TAU), false, bark,
			needles if index % 2 == 0 else needles_light)

	var placed := 0
	attempts = 0
	while placed < 45 and attempts < 2000:
		attempts += 1
		var angle := rng.randf_range(0.0, TAU)
		var radius := rng.randf_range(7.0, WOOD_RADIUS)
		var spot := Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
		if radius > CLEARING_RADIUS and not _is_open_ground(spot):
			continue
		var rock := MeshInstance3D.new()
		var rock_mesh := SphereMesh.new()
		rock_mesh.radius = rng.randf_range(0.16, 0.42)
		rock_mesh.height = rock_mesh.radius * rng.randf_range(1.2, 1.8)
		rock_mesh.radial_segments = 8
		rock_mesh.rings = 4
		rock_mesh.material = rock_mat
		rock.mesh = rock_mesh
		rock.position = spot + Vector3.UP * rock_mesh.radius * 0.35
		rock.scale = Vector3(rng.randf_range(0.8, 1.4), rng.randf_range(0.55, 0.9), rng.randf_range(0.8, 1.4))
		rock.rotation.y = rng.randf_range(0.0, TAU)
		$Decor.add_child(rock)
		placed += 1

func _add_conifer(spot: Vector3, height: float, yaw: float, solid: bool,
		bark: Material, crown_material: Material) -> void:
	var tree := Node3D.new()
	tree.position = spot
	tree.rotation.y = yaw
	$Decor.add_child(tree)

	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.16
	trunk_mesh.bottom_radius = 0.28
	trunk_mesh.height = height * 0.56
	trunk_mesh.radial_segments = 7
	trunk_mesh.material = bark
	trunk.mesh = trunk_mesh
	trunk.position.y = height * 0.28
	tree.add_child(trunk)

	if solid:
		_add_cylinder_body(tree, 0.32, height * 0.56, height * 0.28)

	for layer in range(3):
		var crown := MeshInstance3D.new()
		var crown_mesh := CylinderMesh.new()
		crown_mesh.top_radius = 0.05
		crown_mesh.bottom_radius = height * (0.22 - layer * 0.025)
		crown_mesh.height = height * 0.34
		crown_mesh.radial_segments = 9
		crown_mesh.material = crown_material
		crown.mesh = crown_mesh
		crown.position.y = height * (0.52 + layer * 0.16)
		tree.add_child(crown)

func _add_cylinder_body(parent: Node3D, radius: float, height: float, centre_y: float) -> void:
	var body := StaticBody3D.new()
	parent.add_child(body)
	var collision := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	collision.shape = shape
	collision.position.y = centre_y
	body.add_child(collision)

# --- The five places ---------------------------------------------------------

func _build_landmarks() -> void:
	for place in places:
		var anchor := Node3D.new()
		anchor.name = "%sLandmark" % place.name
		anchor.position = Vector3(place.global_position.x, 0.0, place.global_position.z)
		$Decor.add_child(anchor)
		match place.landmark:
			"oak":
				_build_old_oak(anchor)
			"wallow":
				_build_wallow(anchor)
			"beeches":
				_build_beech_hollow(anchor)
			"stones":
				_build_stone_circle(anchor)
			"ferns":
				_build_fern_bank(anchor)

## A single oak far taller than the conifers, so it shows over the canopy.
func _build_old_oak(anchor: Node3D) -> void:
	var oak := Node3D.new()
	oak.position = Vector3(3.5, 0.0, -2.5)
	anchor.add_child(oak)
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.75
	trunk_mesh.bottom_radius = 1.3
	trunk_mesh.height = 10.0
	trunk_mesh.radial_segments = 10
	trunk_mesh.material = _material(Color("#3a2a20"), 1.0)
	trunk.mesh = trunk_mesh
	trunk.position.y = 5.0
	oak.add_child(trunk)
	_add_cylinder_body(oak, 1.3, 10.0, 5.0)

	var leaves := _material(Color("#2f5a2a"), 0.9)
	var leaves_light := _material(Color("#46743a"), 0.9)
	var crowns := [
		Vector4(0.0, 12.5, 0.0, 5.2), Vector4(3.4, 11.0, 1.2, 3.8), Vector4(-3.2, 11.2, -0.8, 4.0),
		Vector4(0.8, 11.4, 3.2, 3.6), Vector4(-0.6, 14.6, -1.4, 3.4),
	]
	for index in crowns.size():
		var crown_spec: Vector4 = crowns[index]
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = crown_spec.w
		crown_mesh.height = crown_spec.w * 1.6
		crown_mesh.radial_segments = 12
		crown_mesh.rings = 6
		crown_mesh.material = leaves if index % 2 == 0 else leaves_light
		crown.mesh = crown_mesh
		crown.position = Vector3(crown_spec.x, crown_spec.y, crown_spec.z)
		oak.add_child(crown)

## A mud pool beside a small pond; the water's glint and a dead snag show it.
func _build_wallow(anchor: Node3D) -> void:
	var mud := MeshInstance3D.new()
	var mud_mesh := CylinderMesh.new()
	mud_mesh.top_radius = 4.0
	mud_mesh.bottom_radius = 4.0
	mud_mesh.height = 0.04
	mud_mesh.radial_segments = 20
	mud_mesh.material = _material(Color("#3b2a1c"), 0.35)
	mud.mesh = mud_mesh
	mud.position.y = 0.02
	mud.scale.z = 0.75
	anchor.add_child(mud)

	var water := MeshInstance3D.new()
	var water_mesh := CylinderMesh.new()
	water_mesh.top_radius = 2.6
	water_mesh.bottom_radius = 2.6
	water_mesh.height = 0.05
	water_mesh.radial_segments = 20
	var water_material := _material(Color("#4a6a78"), 0.04)
	water_material.metallic = 0.4
	water_mesh.material = water_material
	water.mesh = water_mesh
	water.position = Vector3(-4.2, 0.03, 2.2)
	anchor.add_child(water)

	var snag := MeshInstance3D.new()
	var snag_mesh := CylinderMesh.new()
	snag_mesh.top_radius = 0.08
	snag_mesh.bottom_radius = 0.4
	snag_mesh.height = 9.0
	snag_mesh.radial_segments = 7
	snag_mesh.material = _material(Color("#8a8378"), 1.0)
	snag.mesh = snag_mesh
	snag.position = Vector3(3.6, 4.5, -3.0)
	snag.rotation.z = 0.08
	anchor.add_child(snag)
	_add_cylinder_body(snag, 0.4, 9.0, 0.0)

	var rng := RandomNumberGenerator.new()
	rng.seed = 7711
	var reed_material := _material(Color("#6b7b3a"), 1.0)
	for index in range(40):
		var angle := rng.randf_range(0.0, TAU)
		var reed := MeshInstance3D.new()
		var reed_mesh := CylinderMesh.new()
		reed_mesh.top_radius = 0.0
		reed_mesh.bottom_radius = 0.04
		reed_mesh.height = rng.randf_range(1.1, 1.9)
		reed_mesh.radial_segments = 3
		reed_mesh.material = reed_material
		reed.mesh = reed_mesh
		reed.position = Vector3(-4.2 + cos(angle) * rng.randf_range(2.6, 3.4), reed_mesh.height * 0.5,
			2.2 + sin(angle) * rng.randf_range(2.6, 3.4))
		reed.rotation.x = rng.randf_range(-0.12, 0.12)
		anchor.add_child(reed)

## A ring of pale beeches with round, light crowns.
func _build_beech_hollow(anchor: Node3D) -> void:
	var bark := _material(Color("#b9b3a3"), 0.8)
	var leaves := _material(Color("#7fa04a"), 0.9)
	for index in range(8):
		var angle := TAU * float(index) / 8.0 + 0.2
		var beech := Node3D.new()
		beech.position = Vector3(cos(angle) * 5.5, 0.0, sin(angle) * 5.5)
		anchor.add_child(beech)
		var trunk := MeshInstance3D.new()
		var trunk_mesh := CylinderMesh.new()
		trunk_mesh.top_radius = 0.22
		trunk_mesh.bottom_radius = 0.36
		trunk_mesh.height = 7.5
		trunk_mesh.radial_segments = 8
		trunk_mesh.material = bark
		trunk.mesh = trunk_mesh
		trunk.position.y = 3.75
		beech.add_child(trunk)
		_add_cylinder_body(beech, 0.36, 7.5, 3.75)
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = 2.6
		crown_mesh.height = 4.0
		crown_mesh.radial_segments = 10
		crown_mesh.rings = 5
		crown_mesh.material = leaves
		crown.mesh = crown_mesh
		crown.position.y = 8.4
		beech.add_child(crown)

## Nine mossy standing stones around an open centre.
func _build_stone_circle(anchor: Node3D) -> void:
	var stone_material := _material(Color("#6f7a68"), 1.0)
	for index in range(9):
		var angle := TAU * float(index) / 9.0
		var stone := StaticBody3D.new()
		stone.position = Vector3(cos(angle) * 4.8, 1.2, sin(angle) * 4.8)
		stone.rotation.y = -angle
		anchor.add_child(stone)
		var mesh := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.55, 2.4 + 0.25 * float(index % 3), 0.95)
		box.material = stone_material
		mesh.mesh = box
		stone.add_child(mesh)
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = box.size
		collision.shape = shape
		stone.add_child(collision)

## A slope of tall ferns where the trail ends at the wood's edge.
func _build_fern_bank(anchor: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3141
	var frond_material := _material(Color("#4f7d2c"), 0.95)
	var frond_mesh := CylinderMesh.new()
	frond_mesh.top_radius = 0.0
	frond_mesh.bottom_radius = 0.28
	frond_mesh.height = 1.5
	frond_mesh.radial_segments = 4
	frond_mesh.material = frond_material

	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = frond_mesh
	multimesh.instance_count = 70 * 4
	var instance := 0
	for fern in range(70):
		var angle := rng.randf_range(0.0, TAU)
		var radius := rng.randf_range(1.8, 7.5)
		var base := Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
		var size := rng.randf_range(0.55, 0.95)
		for frond in range(4):
			var lean := Basis(Vector3.UP, TAU * float(frond) / 4.0 + rng.randf_range(0.0, 0.8))
			lean = lean * Basis(Vector3.RIGHT, 0.55)
			lean = lean.scaled(Vector3(size, size, size))
			var frond_position := base + lean * Vector3(0.0, 0.75, 0.0)
			multimesh.set_instance_transform(instance, Transform3D(lean, frond_position))
			instance += 1
	var ferns := MultiMeshInstance3D.new()
	ferns.multimesh = multimesh
	anchor.add_child(ferns)

# --- Ground cover ------------------------------------------------------------

func _build_path() -> void:
	var path_material := _material(Color("#786347"), 1.0)
	var z := TRAIL_START_Z
	var index := 0
	while z > TRAIL_END_Z:
		var patch := MeshInstance3D.new()
		var patch_mesh := CylinderMesh.new()
		patch_mesh.top_radius = 0.9 + sin(index * 2.4) * 0.16
		patch_mesh.bottom_radius = patch_mesh.top_radius
		patch_mesh.height = 0.025
		patch_mesh.radial_segments = 10
		patch_mesh.material = path_material
		patch.mesh = patch_mesh
		patch.position = Vector3(_trail_x(z), 0.012, z)
		patch.scale.z = 0.72
		patch.rotation.y = index * 0.31
		$Decor.add_child(patch)
		z -= 1.4
		index += 1

func _build_grass() -> void:
	_build_grass_layer(9127, Color("#506a31"), 3200, 0.75)
	_build_grass_layer(4381, Color("#71823b"), 2400, 0.55)

func _build_grass_layer(rng_seed: int, color: Color, count: int, size_multiplier: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed
	var grass_material := _material(color, 1.0)
	var blade_mesh := CylinderMesh.new()
	blade_mesh.top_radius = 0.0
	blade_mesh.bottom_radius = 0.055
	blade_mesh.height = 0.42
	blade_mesh.radial_segments = 3
	blade_mesh.material = grass_material

	var grass_multimesh := MultiMesh.new()
	grass_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	grass_multimesh.mesh = blade_mesh
	grass_multimesh.instance_count = count

	for index in range(count):
		var angle := rng.randf_range(0.0, TAU)
		var radius := sqrt(rng.randf()) * (BANK_CENTRE - BANK_TUBE - 1.0)
		var grass_position := Vector3(cos(angle) * radius, 0.21, sin(angle) * radius)
		if grass_position.z > TRAIL_END_Z and grass_position.z < TRAIL_START_Z + 1.0:
			var from_trail := grass_position.x - _trail_x(grass_position.z)
			if abs(from_trail) < 1.75:
				grass_position.x += 1.8 if from_trail >= 0.0 else -1.8
		var blade_scale := rng.randf_range(0.7, 1.25) * size_multiplier
		var blade_basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU))
		blade_basis = blade_basis.scaled(Vector3(blade_scale, blade_scale, blade_scale))
		grass_multimesh.set_instance_transform(index, Transform3D(blade_basis, grass_position))

	var grass_field := MultiMeshInstance3D.new()
	grass_field.multimesh = grass_multimesh
	grass_field.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	$Decor.add_child(grass_field)

func _material(color: Color, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material
