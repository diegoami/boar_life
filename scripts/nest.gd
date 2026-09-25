class_name Nest
extends Node3D
## The sow's nest at the Wallow: a mound of grass and twigs built from
## primitives, like the wood, that grows in stages while she gathers. Before
## she begins it nothing shows; then a trampled bed, a low rim of grass with
## the first twigs, a higher rim with more, and last a loose heap of stalks
## and branches round the bed, where she rests.

## The stages, each shown once her gathering reaches its share: the bed at
## once, the others at a third, two thirds, and the end.
const STAGES := 4
## The bed's radius; the rim stands round it.
const BED_RADIUS := 1.0

var stages: Array[Node3D] = []
## How many stages show.
var shown := 0


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1150
	var straw := _material(Color("#8c7a47"))
	var grass := _material(Color("#7b7a3c"))
	var green := _material(Color("#5f7334"))
	var twig := _material(Color("#4f3a26"))
	for index in range(STAGES):
		var stage := Node3D.new()
		stage.name = "Stage%d" % (index + 1)
		stage.visible = false
		add_child(stage)
		stages.append(stage)

	# 1: the bed, trampled grass flat on the ground, and a few tufts.
	_add_disc(stages[0], BED_RADIUS, 0.03, straw)
	for index in range(8):
		_add_tuft(stages[0], rng, BED_RADIUS + rng.randf_range(0.0, 0.3), 0.22, grass)
	# 2: a low rim of grass round it, and the first twigs laid on it.
	_add_rim(stages[1], BED_RADIUS + 0.1, 0.22, 0.35, grass)
	for index in range(10):
		_add_twig(stages[1], rng, BED_RADIUS + 0.1, 0.12, twig)
	# 3: the rim built higher, more twigs, and grass standing in it.
	_add_rim(stages[2], BED_RADIUS + 0.2, 0.28, 0.75, straw)
	for index in range(12):
		_add_twig(stages[2], rng, BED_RADIUS + 0.2, 0.26, twig)
	for index in range(12):
		_add_tuft(stages[2], rng, BED_RADIUS + rng.randf_range(0.0, 0.4), 0.4, green)
	# 4: a loose heap of long stalks leaning in over the rim, and branches.
	for index in range(26):
		_add_stalk(stages[3], rng, grass if index % 2 == 0 else straw)
	for index in range(8):
		_add_twig(stages[3], rng, BED_RADIUS + 0.35, 0.45, twig, 1.3)


## Shows the stages her gathering has reached, `fraction` from 0 to 1: the
## bed as soon as she begins, then one stage for each third.
func set_progress(fraction: float) -> void:
	shown = clampi(1 + int(floorf(fraction * float(STAGES - 1) + 0.0001)), 1, STAGES)
	for index in range(STAGES):
		stages[index].visible = index < shown


func _add_disc(parent: Node3D, radius: float, height: float, material: Material) -> void:
	var disc := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 18
	mesh.material = material
	disc.mesh = mesh
	disc.position.y = height * 0.5
	parent.add_child(disc)


## A ring of heaped grass: a torus squashed to `flatten` of its round height.
func _add_rim(parent: Node3D, radius: float, tube: float, flatten: float, material: Material) -> void:
	var rim := MeshInstance3D.new()
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius - tube
	mesh.outer_radius = radius + tube
	mesh.rings = 24
	mesh.ring_segments = 8
	mesh.material = material
	rim.mesh = mesh
	rim.scale = Vector3(1.0, flatten, 1.0)
	rim.position.y = tube * flatten * 0.6
	parent.add_child(rim)


## A twig lying across the rim at `radius`, `up` above the ground.
func _add_twig(parent: Node3D, rng: RandomNumberGenerator, radius: float, up: float,
		material: Material, length_scale := 1.0) -> void:
	var twig := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.015
	mesh.bottom_radius = 0.025
	mesh.height = rng.randf_range(0.6, 1.0) * length_scale
	mesh.radial_segments = 5
	mesh.material = material
	twig.mesh = mesh
	var angle := rng.randf_range(0.0, TAU)
	twig.position = Vector3(cos(angle) * radius, up, sin(angle) * radius)
	# Lying along the rim, a little askew.
	twig.basis = Basis(Vector3.UP, -angle + rng.randf_range(-0.5, 0.5)) * Basis(Vector3.RIGHT, PI * 0.5 + rng.randf_range(-0.3, 0.3))
	parent.add_child(twig)


## A tuft of grass: a thin cone standing near the rim.
func _add_tuft(parent: Node3D, rng: RandomNumberGenerator, radius: float, height: float, material: Material) -> void:
	var tuft := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.0
	mesh.bottom_radius = 0.07
	mesh.height = height * rng.randf_range(0.7, 1.3)
	mesh.radial_segments = 4
	mesh.material = material
	tuft.mesh = mesh
	var angle := rng.randf_range(0.0, TAU)
	tuft.position = Vector3(cos(angle) * radius, mesh.height * 0.5, sin(angle) * radius)
	tuft.rotation = Vector3(rng.randf_range(-0.3, 0.3), 0.0, rng.randf_range(-0.3, 0.3))
	parent.add_child(tuft)


## A long stalk rooted outside the rim and leaning in over it.
func _add_stalk(parent: Node3D, rng: RandomNumberGenerator, material: Material) -> void:
	var stalk := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.0
	mesh.bottom_radius = 0.06
	mesh.height = rng.randf_range(0.8, 1.2)
	mesh.radial_segments = 4
	mesh.material = material
	stalk.mesh = mesh
	var angle := rng.randf_range(0.0, TAU)
	var root := Vector3(cos(angle), 0.0, sin(angle)) * (BED_RADIUS + rng.randf_range(0.3, 0.55))
	# Leaning in, towards the bed, by 40–60°.
	var lean := rng.randf_range(0.7, 1.05)
	var inward := -root.normalized()
	var axis := Vector3.UP.cross(inward).normalized()
	stalk.basis = Basis(axis, lean)
	stalk.position = root + stalk.basis * Vector3(0.0, mesh.height * 0.5, 0.0)
	parent.add_child(stalk)


func _material(colour: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = 1.0
	return material
