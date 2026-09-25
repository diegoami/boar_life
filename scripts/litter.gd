class_name Litter
extends Node3D
## The sow's piglets. When she gives birth they appear at the nest, each the
## boar's model at about 0.3 of his size in a striped coat, and from then on
## they follow her in a loose line: each keeps to its place along the way she
## has come, a little behind the one before, swaying a little to either side.
## Following her own footsteps takes them round the trees she went round.

@export var sow: Sow
@export var boar: CharacterBody3D
## The boar's model, which each piglet is, scaled down.
@export var model: PackedScene
## Their coat: the boar's texture with pale bands along the body, laid over
## the model's one surface.
@export var coat: ShaderMaterial
## Each piglet is this share of the boar's size.
@export var size := 0.3
## The first keeps this far behind her along her way, and each next one this
## much farther; each sways this far to either side of her way.
@export var lead_gap := 1.5
@export var spacing := 0.8
@export var looseness := 0.3

## Her way is kept as a point every TRAIL_STEP, as far back as the last place
## needs and a little more.
const TRAIL_STEP := 0.25
## A jump this big in one frame is not a walk: the way begins again from there.
const TRAIL_JUMP := 2.0
## Places stay this near the wood's centre, inside the trees.
const PLACE_RADIUS := 44.0
## The boar's collision capsule and his model's height above his feet, scaled
## to a piglet's size in _spawn.
const BOAR_CAPSULE_RADIUS := 0.5
const BOAR_CAPSULE_HEIGHT := 1.7
const BOAR_CAPSULE_Y := 0.68
const BOAR_VISUAL_Y := 0.62
## The piglets' own physics layer (5).
const PIGLET_LAYER := 16

var piglets: Array[Piglet] = []
## Her way, oldest first, flat.
var trail: Array[Vector3] = []
var sway_phase := 0.0


func _ready() -> void:
	if sow != null:
		sow.piglets_born.connect(_on_piglets_born)


func _physics_process(delta: float) -> void:
	if piglets.is_empty():
		return
	# The sway goes on only while she walks, so they stand when she stands.
	sway_phase += delta * minf(_flat(sow.velocity).length(), 1.0)
	var at := _flat(sow.global_position)
	if trail.is_empty() or at.distance_to(trail[-1]) > TRAIL_JUMP:
		trail = [at]
	elif at.distance_to(trail[-1]) >= TRAIL_STEP:
		trail.append(at)
	# Only as far back as the last place needs.
	var keep := lead_gap + spacing * float(piglets.size()) + 2.0
	var length := 0.0
	for point_index in range(trail.size() - 1, 0, -1):
		length += trail[point_index].distance_to(trail[point_index - 1])
		if length > keep:
			trail = trail.slice(point_index - 1)
			break


## Where piglet `index` should be: that far back along her way, swayed a
## little to one side, and inside the wood.
func place_for(index: int) -> Vector3:
	var back := lead_gap + spacing * float(index)
	var here := _flat(sow.global_position)
	var along := _flat(sow.global_basis.z).normalized()
	var point := here
	var left := back
	var found := false
	var previous := here
	for point_index in range(trail.size() - 1, -1, -1):
		var next := trail[point_index]
		var step := previous.distance_to(next)
		if step > 0.001:
			along = (next - previous) / step
			if step >= left:
				point = previous + along * left
				found = true
				break
			left -= step
		previous = next
	if not found:
		# Her way is shorter than its place: on from its oldest point,
		# straight on the way it was going, or behind her.
		point = previous + along * left
	var sway := along.cross(Vector3.UP) * looseness * sin(sway_phase * 0.8 + float(index) * 2.1)
	point += sway
	if point.length() > PLACE_RADIUS:
		point = point.normalized() * PLACE_RADIUS
	return point


func _on_piglets_born(count: int) -> void:
	var nest_spot := _flat(sow.nest.global_position) if sow.nest != null else _flat(sow.global_position)
	for index in range(count):
		var angle := TAU * float(index) / float(count)
		_spawn(index, nest_spot + Vector3(cos(angle), 0.0, sin(angle)) * 0.6)
	trail = [_flat(sow.global_position)]
	# The coat's stripes follow the body: the shader is given the way from the
	# skeleton's space, where the skinned model is drawn, to the model's own
	# at rest, in metres. The skin places the model in the skeleton's space by
	# a bone's rest pose times its bind pose, the same for every bone, so the
	# way back is that undone; every piglet shares it.
	if not piglets.is_empty():
		var mesh := piglets[0].visual.find_child("Mesh", true, false) as MeshInstance3D
		var skeletons := piglets[0].visual.find_children("*", "Skeleton3D", true, false)
		if mesh != null and mesh.skin != null and not skeletons.is_empty():
			var skeleton: Skeleton3D = skeletons[0]
			var skin := mesh.skin
			var bone := skin.get_bind_bone(0)
			if bone < 0:
				bone = skeleton.find_bone(skin.get_bind_name(0))
			var placed := skeleton.get_bone_global_rest(bone) * skin.get_bind_pose(0)
			coat.set_shader_parameter(&"skeleton_to_body", Projection(placed.affine_inverse()))


func _spawn(index: int, spot: Vector3) -> void:
	var piglet := Piglet.new()
	piglet.name = "Piglet%d" % (index + 1)
	piglet.collision_layer = PIGLET_LAYER
	piglet.collision_mask = 1
	var shape := CapsuleShape3D.new()
	shape.radius = BOAR_CAPSULE_RADIUS * size
	shape.height = BOAR_CAPSULE_HEIGHT * size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = BOAR_CAPSULE_Y * size
	collision.rotation_degrees.x = 90.0
	piglet.add_child(collision)
	var visual: Node3D = model.instantiate()
	visual.name = "PigletVisual"
	visual.position.y = BOAR_VISUAL_Y * size
	visual.rotation_degrees.y = 180.0
	visual.scale = Vector3.ONE * size
	piglet.add_child(visual)
	var mesh := visual.find_child("Mesh", true, false) as MeshInstance3D
	if mesh != null and coat != null:
		mesh.set_surface_override_material(0, coat)
	piglet.boar = boar
	piglet.sow = sow
	piglet.litter = self
	piglet.index = index
	piglet.rng_seed = sow.rng.seed + index + 1 if sow.rng_seed != 0 else 0
	add_child(piglet)
	piglet.global_position = spot + Vector3.UP * 0.05
	piglet.rotation.y = sow.rotation.y
	piglets.append(piglet)


func _flat(vector: Vector3) -> Vector3:
	return Vector3(vector.x, 0.0, vector.z)
