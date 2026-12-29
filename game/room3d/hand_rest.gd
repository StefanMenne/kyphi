class_name HandRest
extends SkeletonModifier3D
## Legt die rechte Hand flach auf eine feste Stelle im Raum, während der Körper seine Animation spielt (die Hände auf dem
## Lichtstein). Ein- und Ausblenden: influence. Das Gegenstück beim Bauen der Figuren ist hold.reach in kyphi-3d.

const TIME := 0.6
## Der Handteller liegt so weit vor und unter dem Handgelenk (m)
const PALM := Vector2(0.075, 0.03)

## Handteller und Richtung der Finger im Raum; der Handrücken zeigt nach oben
var palm := Vector3.ZERO
var fingers := Vector3.LEFT

var _upper := -1
var _fore: int
var _roll: int
var _hand: int
var _finger_bones: Array[int] = []


func _init(palm_at: Vector3, finger_dir: Vector3) -> void:
	palm = palm_at
	fingers = finger_dir.normalized()


## Hand auflegen oder wegnehmen
func rest(on: bool) -> void:
	if Game.fast:
		influence = 1.0 if on else 0.0
		return
	await create_tween().set_trans(Tween.TRANS_SINE).tween_property(self, "influence", 1.0 if on else 0.0, TIME).finished


func _find_bones(skel: Skeleton3D) -> void:
	_upper = skel.find_bone("DEF-upper_arm.R")
	_fore = skel.find_bone("DEF-forearm.R")
	_roll = skel.find_bone("DEF-forearm.R.001")
	_hand = skel.find_bone("DEF-hand.R")
	var next := Array(skel.get_bone_children(_hand))
	while not next.is_empty():
		var b: int = next.pop_back()
		_finger_bones.append(b)
		next.append_array(skel.get_bone_children(b))


func _process_modification_with_delta(_dt: float) -> void:
	var skel := get_skeleton()
	if _upper < 0:
		_find_bones(skel)
	var to_skel := skel.global_transform.affine_inverse()
	var dir := (to_skel.basis * fingers).normalized()
	var up := (to_skel.basis * Vector3.UP).normalized()
	var wrist := to_skel * palm - dir * PALM.x + up * PALM.y
	var shoulder := skel.get_bone_global_pose(_upper).origin
	var elbow := skel.get_bone_global_pose(_fore).origin
	var l1 := shoulder.distance_to(elbow)
	var l2 := elbow.distance_to(skel.get_bone_global_pose(_hand).origin)
	var way := wrist - shoulder
	var d := clampf(way.length(), absf(l1 - l2) + 0.02, (l1 + l2) * 0.998)
	way = way.normalized()
	var along := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	# der Ellbogen zeigt nach hinten außen
	var side := Vector3(-0.5, -0.3, -0.8)
	side = (side - way * side.dot(way)).normalized()
	var bend := shoulder + way * along + side * sqrt(maxf(l1 * l1 - along * along, 0.0))
	_turn(skel, _upper, Quaternion((elbow - shoulder).normalized(), (bend - shoulder).normalized()))
	elbow = skel.get_bone_global_pose(_fore).origin
	var lower := (skel.get_bone_global_pose(_hand).origin - elbow).normalized()
	var goal_axis := (shoulder + way * d - elbow).normalized()
	_turn(skel, _fore, Quaternion(lower, goal_axis))
	# in der Ruhehaltung zeigt die Hand waagerecht nach außen (-x), der Handrücken nach oben
	var rest_frame := Basis(Vector3.LEFT, Vector3.UP, Vector3.LEFT.cross(Vector3.UP))
	var hand := Basis(dir, up, dir.cross(up)) * rest_frame.transposed() * skel.get_bone_global_rest(_hand).basis.orthonormalized()
	var turn := (hand * skel.get_bone_global_pose(_hand).basis.orthonormalized().transposed()).get_rotation_quaternion()
	# die Drehung zur Hälfte im Unterarm, sonst verdreht sich das Handgelenk
	var twist := wrapf(2.0 * atan2(Vector3(turn.x, turn.y, turn.z).dot(goal_axis), turn.w), -PI, PI)
	_turn(skel, _roll, Quaternion(goal_axis, twist / 2.0))
	skel.set_bone_global_pose(_hand, Transform3D(hand, skel.get_bone_global_pose(_hand).origin))
	for b in _finger_bones:
		skel.set_bone_pose_rotation(b, skel.get_bone_rest(b).basis.get_rotation_quaternion())


## Dreht einen Knochen um seinen Anfang (Achsen des Skeletts)
func _turn(skel: Skeleton3D, bone: int, q: Quaternion) -> void:
	var pose := skel.get_bone_global_pose(bone)
	skel.set_bone_global_pose(bone, Transform3D(Basis(q) * pose.basis, pose.origin))
