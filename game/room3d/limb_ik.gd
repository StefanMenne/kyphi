class_name LimbIK
extends SkeletonModifier3D
## Setzt Martins Arme und Beine auf Stellen im Raum, während der Rest des Körpers seine Animation spielt
## (Zwei-Knochen-IK). Grundlage für LadderClimb und CarryPlate; eingehängt mit Martin3D.attach_modifier().

const PALM := 0.085                     # Handteller vor dem Handgelenk
const GRIP := "Climb_Ladder"            # ihre Finger greifen zu

## Animation GRIP, setzt Martin3D
var grip: Animation

var _bones := {}
var _fingers: Array[Dictionary] = [{}, {}]      # Knochen -> Drehung beim Greifen


func _find_bones(skel: Skeleton3D) -> void:
	if not _bones.is_empty():
		return
	for s in ["L", "R"]:
		for n in ["thigh", "shin", "foot", "toe", "upper_arm", "forearm", "forearm.R.001", "hand", "shoulder"]:
			var bone: String = "DEF-forearm.%s.001" % s if n == "forearm.R.001" else "DEF-%s.%s" % [n, s]
			_bones[("roll" if n == "forearm.R.001" else n) + s] = skel.find_bone(bone)
	for t in grip.get_track_count():
		if grip.track_get_type(t) != Animation.TYPE_ROTATION_3D:
			continue
		var bone := String(grip.track_get_path(t).get_concatenated_subnames())
		if bone.contains("f_") or bone.contains("thumb"):
			_fingers[0 if bone.contains(".L") else 1][skel.find_bone(bone)] = grip.rotation_track_interpolate(t, 0.0)


## Handteller auf palm, Finger nach fingers, Handrücken nach back (Achsen des Skeletts); side 0 links, 1 rechts;
## curl: wie weit die Finger zugreifen
func _arm(skel: Skeleton3D, side: int, palm: Vector3, fingers: Vector3, back: Vector3, weight: float, curl: float) -> void:
	var s := "LR"[side]
	var out := 1.0 if side == 0 else -1.0       # im Skelett liegt links bei +x
	var keep := _rotations(skel, ["upper_arm" + s, "forearm" + s, "roll" + s, "hand" + s])
	var dir := fingers.normalized()
	var up := (back - dir * back.dot(dir)).normalized()
	_bend(skel, _bones["upper_arm" + s], _bones["forearm" + s], _bones["hand" + s], palm - dir * PALM, Vector3(0.7 * out, -0.6, -0.3))
	var wrist := skel.get_bone_global_pose(_bones["hand" + s])
	var axis := (wrist.origin - skel.get_bone_global_pose(_bones["forearm" + s]).origin).normalized()
	# in der Ruhehaltung zeigt die Hand waagerecht nach außen, der Handrücken nach oben
	var rest := Basis(Vector3(out, 0, 0), Vector3.UP, Vector3(out, 0, 0).cross(Vector3.UP))
	var hand := Basis(dir, up, dir.cross(up)) * rest.transposed() * skel.get_bone_global_rest(_bones["hand" + s]).basis.orthonormalized()
	var turn := (hand * wrist.basis.orthonormalized().transposed()).get_rotation_quaternion()
	# die Drehung zur Hälfte im Unterarm, sonst verdreht sich das Handgelenk
	_turn(skel, _bones["roll" + s], Quaternion(axis, wrapf(2.0 * atan2(Vector3(turn.x, turn.y, turn.z).dot(axis), turn.w), -PI, PI) / 2.0))
	skel.set_bone_global_pose(_bones["hand" + s], Transform3D(hand, skel.get_bone_global_pose(_bones["hand" + s]).origin))
	_blend(skel, keep, weight)
	for b: int in _fingers[side]:
		var bent := skel.get_bone_rest(b).basis.get_rotation_quaternion().slerp(_fingers[side][b], curl)
		skel.set_bone_pose_rotation(b, skel.get_bone_pose_rotation(b).slerp(bent, weight))


## Beugt upper und lower so, dass end auf target liegt; das Gelenk dazwischen zeigt nach pole
func _bend(skel: Skeleton3D, upper: int, lower: int, end: int, target: Vector3, pole: Vector3) -> void:
	var a := skel.get_bone_global_pose(upper).origin
	var b := skel.get_bone_global_pose(lower).origin
	var c := skel.get_bone_global_pose(end).origin
	var l1 := a.distance_to(b)
	var l2 := b.distance_to(c)
	var way := target - a
	var d := clampf(way.length(), absf(l1 - l2) + 0.02, (l1 + l2) * 0.998)
	way = way.normalized()
	var along := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	var side := (pole - way * pole.dot(way)).normalized()
	var joint := a + way * along + side * sqrt(maxf(l1 * l1 - along * along, 0.0))
	_turn(skel, upper, Quaternion((b - a).normalized(), (joint - a).normalized()))
	b = skel.get_bone_global_pose(lower).origin
	_turn(skel, lower, Quaternion((skel.get_bone_global_pose(end).origin - b).normalized(), (a + way * d - b).normalized()))


func _rotations(skel: Skeleton3D, names: Array) -> Dictionary:
	var r := {}
	for n: String in names:
		r[_bones[n]] = skel.get_bone_pose_rotation(_bones[n])
	return r


func _blend(skel: Skeleton3D, before: Dictionary, weight: float) -> void:
	for b: int in before:
		skel.set_bone_pose_rotation(b, (before[b] as Quaternion).slerp(skel.get_bone_pose_rotation(b), weight))


## Dreht einen Knochen um seinen Anfang (Achsen des Skeletts)
func _turn(skel: Skeleton3D, bone: int, q: Quaternion) -> void:
	var pose := skel.get_bone_global_pose(bone)
	skel.set_bone_global_pose(bone, Transform3D(Basis(q) * pose.basis, pose.origin))
