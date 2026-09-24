class_name HeadGesture
extends SkeletonModifier3D
## A small head movement laid over whatever clip is playing: the boar's grunt
## (a dip), nudge (a push) and rest (a raised head), and the sow's ear flick (a
## quick twitch). It turns one bone, and everything below it, about that bone's
## own joint, after the clip has posed the skeleton.
##
## In the boar model's skeleton, forward is +Y, up is +Z and its right is +X,
## and a unit is a centimetre.

const SKELETON_FORWARD := Vector3(0.0, 1.0, 0.0)

## The bone to turn; "Neck" moves the whole head, "Head" only the head.
@export var bone_name: StringName = &"Neck"
## Up and down, in radians: positive raises the snout.
var pitch := 0.0
## A tilt to one side, in radians.
var roll := 0.0
## How far the bone moves forward, in the skeleton's units.
var push := 0.0

var _bone := -1


func _process_modification() -> void:
	var skeleton := get_skeleton()
	if skeleton == null:
		return
	if _bone < 0:
		_bone = skeleton.find_bone(bone_name)
		if _bone < 0:
			return
	if pitch == 0.0 and roll == 0.0 and push == 0.0:
		return
	var pose := skeleton.get_bone_global_pose(_bone)
	# The skeleton's forward is its +Y axis, so the roll turns about that.
	pose.basis = Basis(Vector3.RIGHT, pitch) * Basis(SKELETON_FORWARD, roll) * pose.basis
	pose.origin += SKELETON_FORWARD * push
	skeleton.set_bone_global_pose(_bone, pose)
