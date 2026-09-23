extends Node3D

@onready var boar: CharacterBody3D = $Boar
@onready var camera: Camera3D = $Camera3D

var camera_distance := 5.8
var orbit_yaw := 0.0
var orbit_pitch := 0.46
var mouse_sensitivity := 0.003
var controller_look_speed := 2.2
var controller_deadzone := 0.16

func _ready() -> void:
	_build_forest_edge()
	_build_path()
	_build_grass()
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	elif event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		orbit_yaw -= event.relative.x * mouse_sensitivity
		orbit_pitch = clamp(orbit_pitch - event.relative.y * mouse_sensitivity, 0.14, 0.82)

func _process(delta: float) -> void:
	var controller_look := _get_controller_look()
	orbit_yaw -= controller_look.x * controller_look_speed * delta
	orbit_pitch = clamp(orbit_pitch - controller_look.y * controller_look_speed * delta, 0.14, 0.82)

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

func _get_controller_look() -> Vector2:
	var controllers := Input.get_connected_joypads()
	if controllers.is_empty():
		return Vector2.ZERO
	var device_id: int = controllers[0]
	var value := Vector2(
		Input.get_joy_axis(device_id, JOY_AXIS_RIGHT_X),
		Input.get_joy_axis(device_id, JOY_AXIS_RIGHT_Y)
	)
	if value.length() < controller_deadzone:
		return Vector2.ZERO
	return value.limit_length(1.0)

func _build_forest_edge() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20260920
	var bark := _material(Color("#4b3025"), 0.95)
	var needles := _material(Color("#254d32"), 0.9)
	var needles_light := _material(Color("#3b6840"), 0.9)
	var rock_mat := _material(Color("#69706a"), 1.0)

	for index in range(34):
		var angle := TAU * float(index) / 34.0 + rng.randf_range(-0.07, 0.07)
		var radius := rng.randf_range(13.0, 22.0)
		var tree_position := Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
		var height := rng.randf_range(3.8, 7.5)
		var tree := Node3D.new()
		tree.position = tree_position
		tree.rotation.y = rng.randf_range(0.0, TAU)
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
		trunk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		tree.add_child(trunk)

		var trunk_body := StaticBody3D.new()
		trunk_body.name = "TrunkBody"
		tree.add_child(trunk_body)

		var trunk_collision := CollisionShape3D.new()
		trunk_collision.name = "TrunkCollision"
		var trunk_shape := CylinderShape3D.new()
		trunk_shape.radius = 0.32
		trunk_shape.height = height * 0.56
		trunk_collision.shape = trunk_shape
		trunk_collision.position.y = height * 0.28
		trunk_body.add_child(trunk_collision)

		for layer in range(3):
			var crown := MeshInstance3D.new()
			var crown_mesh := CylinderMesh.new()
			var width := height * (0.22 - layer * 0.025)
			crown_mesh.top_radius = 0.05
			crown_mesh.bottom_radius = width
			crown_mesh.height = height * 0.34
			crown_mesh.radial_segments = 9
			crown_mesh.material = needles if (index + layer) % 2 == 0 else needles_light
			crown.mesh = crown_mesh
			crown.position.y = height * (0.52 + layer * 0.16)
			crown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			tree.add_child(crown)

	for index in range(22):
		var angle := rng.randf_range(0.0, TAU)
		var radius := rng.randf_range(7.0, 19.0)
		var rock := MeshInstance3D.new()
		var rock_mesh := SphereMesh.new()
		rock_mesh.radius = rng.randf_range(0.16, 0.42)
		rock_mesh.height = rock_mesh.radius * rng.randf_range(1.2, 1.8)
		rock_mesh.radial_segments = 8
		rock_mesh.rings = 4
		rock_mesh.material = rock_mat
		rock.mesh = rock_mesh
		rock.position = Vector3(cos(angle) * radius, rock_mesh.radius * 0.35, sin(angle) * radius)
		rock.scale = Vector3(rng.randf_range(0.8, 1.4), rng.randf_range(0.55, 0.9), rng.randf_range(0.8, 1.4))
		rock.rotation.y = rng.randf_range(0.0, TAU)
		$Decor.add_child(rock)

func _build_path() -> void:
	var path_material := _material(Color("#786347"), 1.0)
	for index in range(18):
		var patch := MeshInstance3D.new()
		var patch_mesh := CylinderMesh.new()
		patch_mesh.top_radius = 0.9 + sin(index * 2.4) * 0.16
		patch_mesh.bottom_radius = patch_mesh.top_radius
		patch_mesh.height = 0.025
		patch_mesh.radial_segments = 10
		patch_mesh.material = path_material
		patch.mesh = patch_mesh
		patch.position = Vector3(sin(index * 0.65) * 1.2, 0.012, -12.0 + index * 1.4)
		patch.scale.z = 0.72
		patch.rotation.y = index * 0.31
		$Decor.add_child(patch)

func _build_grass() -> void:
	_build_grass_layer(9127, Color("#506a31"), 300, 0.75)
	_build_grass_layer(4381, Color("#71823b"), 220, 0.55)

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
		var radius := sqrt(rng.randf()) * 12.8
		var grass_position := Vector3(cos(angle) * radius, 0.21, sin(angle) * radius)
		if abs(grass_position.x) < 1.75 and grass_position.z > -13.0 and grass_position.z < 12.0:
			grass_position.x += 1.8 if grass_position.x >= 0.0 else -1.8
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
