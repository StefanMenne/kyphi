class_name FootIK
extends SkeletonModifier3D
## Setzt Martins Füße auf Treppen auf die Stufen. Die Laufanimation ist für ebenen Boden gemacht: Hier bekommt jeder
## Fuß die Höhe der Stufe unter ihm, kürzere Schritte (stride) und ein Bein, das dazu passt (Zwei-Knochen-IK in der
## Beinebene). Auf ebenem Boden ändert sich nichts.

const SIDES := ["L", "R"]
const PLANTED := 0.035       # Zehenhöhe (m) in der Animation, bis zu der der Fuß steht
const SWING_RATE := 22.0     # Angleichen der Höhe je Sekunde, Fuß in der Luft
const PLANT_RATE := 30.0

## Höhe der Stufe an (x, z) im Raum
var ground: Callable
## Schrittlänge gegenüber der Animation
var stride := 1.0

var _bones: Array[Dictionary] = []
var _height: Array[float] = [0.0, 0.0]


func _init(ground_step: Callable) -> void:
	ground = ground_step


func _process_modification_with_delta(dt: float) -> void:
	var skel := get_skeleton()
	if _bones.is_empty():
		for s in SIDES:
			var b := {}
			for n in ["thigh", "shin", "foot", "toe"]:
				b[n] = skel.find_bone("DEF-%s.%s" % [n, s])
			_bones.append(b)
	var base := skel.global_transform
	for i in 2:
		var b := _bones[i]
		var ankle := skel.get_bone_global_pose(b["foot"]).origin
		var toe := skel.get_bone_global_pose(b["toe"]).origin
		var planted := toe.y < PLANTED
		var shift := Vector3(0, 0, ankle.z * (stride - 1.0))
		var heel_at := base * (ankle + shift)
		var toe_at := base * (toe + shift)
		var mid := (heel_at + toe_at) / 2.0
		var want: float = ground.call(Vector2(mid.x, mid.z))
		if not planted:
			# in der Luft rechtzeitig über die nächste Stufenkante
			var ahead := toe_at + (toe_at - heel_at) * 0.5
			for p: Vector3 in [heel_at, ahead]:
				want = maxf(want, ground.call(Vector2(p.x, p.z)))
		if absf(_height[i] - want) > 0.5:      # Raumwechsel, Sprung zu einer Tür
			_height[i] = want
		_height[i] = lerpf(_height[i], want, 1.0 - exp(-(PLANT_RATE if planted else SWING_RATE) * dt))
		var target := ankle + shift + Vector3(0, _height[i] - base.origin.y, 0)
		if target.distance_to(ankle) > 0.003:
			# in der Luft die Fußspitze anheben, sonst streift sie die nächste Kante
			var flat := smoothstep(0.015, 0.07, toe.y) * clampf((1.0 - stride) * 2.0, 0.0, 0.85)
			_solve(skel, b, target, flat)


## Beugt das Knie auf den nötigen Abstand und dreht das Bein zum Ziel. flat: wie weit der Fuß waagerecht steht (0 wie
## in der Animation, 1 wie beim Stehen).
func _solve(skel: Skeleton3D, b: Dictionary, target: Vector3, flat: float) -> void:
	var foot_pose := skel.get_bone_global_pose(b["foot"])
	var thigh := skel.get_bone_global_pose(b["thigh"])
	var shin := skel.get_bone_global_pose(b["shin"])
	var upper := shin.origin - thigh.origin
	var lower := foot_pose.origin - shin.origin
	var l1 := upper.length()
	var l2 := lower.length()
	var d := clampf(thigh.origin.distance_to(target), absf(l1 - l2) + 0.05, (l1 + l2) * 0.998)
	# das Knie beugt nach hinten: Achse zur Seite
	var axis := upper.cross(lower)
	axis = axis.normalized() if axis.length() > 0.01 and axis.x > 0.0 else Vector3.RIGHT
	var now := upper.signed_angle_to(lower, axis)
	var bend := acos(clampf((d * d - l1 * l1 - l2 * l2) / (2.0 * l1 * l2), -1.0, 1.0))
	var knee := Basis(axis, bend - now)
	lower = knee * lower
	var turn := Basis(Quaternion((upper + lower).normalized(), (target - thigh.origin).normalized()))
	skel.set_bone_global_pose(b["thigh"], Transform3D(turn * thigh.basis, thigh.origin))
	shin = Transform3D(turn * knee * shin.basis, thigh.origin + turn * upper)
	skel.set_bone_global_pose(b["shin"], shin)
	foot_pose = Transform3D(foot_pose.basis.orthonormalized().slerp(
		skel.get_bone_global_rest(b["foot"]).basis.orthonormalized(), flat), shin.origin + turn * lower)
	skel.set_bone_global_pose(b["foot"], foot_pose)
