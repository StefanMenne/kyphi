class_name FootIK
extends SkeletonModifier3D
## Setzt Martins Füße auf Treppen auf die Stufen. Die Laufanimation ist für ebenen Boden gemacht: Hier bekommt jeder
## Fuß die Höhe der Stufe unter ihm, kürzere Schritte (stride) und ein Bein, das dazu passt (Zwei-Knochen-IK in der
## Beinebene). In der Luft folgt der Fuß statt den Stufen der Schräge durch ihre Mitten, das ist ein gleichmäßiger Zug
## ohne Sprung an den Kanten, dazu ein Bogen (ARC) über die Kanten. Auf ebenem Boden ändert sich nichts.

const SIDES := ["L", "R"]
const HEEL := -0.05          # Enden der Sohle vor Knöchel und Zehengelenk (m)
const TIP := 0.08
const IN_AIR := 0.9          # m/s: Ab diesem Tempo nach vorn (gegenüber dem Körper) ist der Fuß ganz in der Luft
const BACK := -0.40          # Knöchel gegenüber dem Körper (m) beim Abheben und Aufsetzen in der Laufanimation
const FRONT := 0.22
const FLAT := 0.7            # Anteil des Schwungs, bis zu dem sich die Fußspitze zur Waagerechten hebt
const RATE := 40.0           # Angleichen der Höhe je Sekunde
# Bogen über der Schräge: Höhe in Stufenhöhen, Anteil des Schwungs, bis zu dem er steigt und ab dem er fällt.
# Aufwärts muss die Spitze gleich über die Kante vor ihr, abwärts die Ferse zuletzt über die Kante hinter ihr.
const ARC_UP := [0.8, 0.12, 0.12]
const ARC_DOWN := [0.5, 0.9, 0.9]

## Ein Fuß setzt auf
signal landed

## Höhe der Stufe und der Schräge an (x, z) im Raum
var ground: Callable
var slope: Callable
## Schrittlänge gegenüber der Animation
var stride := 1.0
## Tempo, mit dem die Animation läuft
var tempo := 1.0

var _bones: Array[Dictionary] = []
var _height: Array[float] = [0.0, 0.0]
var _ankle: Array[float] = [0.0, 0.0]      # vor dem Körper, im Bild davor
var _air: Array[float] = [0.0, 0.0]
var _up: Array[bool] = [false, false]      # Fuß war seit dem letzten Aufsetzen in der Luft


func _init(ground_step: Callable, ground_slope: Callable) -> void:
	ground = ground_step
	slope = ground_slope


func _process_modification_with_delta(dt: float) -> void:
	var skel := get_skeleton()
	if _bones.is_empty():
		_find_bones(skel)
	var base := skel.global_transform
	dt *= tempo        # alles in der Zeit der Animation
	for i in 2:
		var b := _bones[i]
		var foot := skel.get_bone_global_pose(b["foot"])
		var toe := skel.get_bone_global_pose(b["toe"])
		var ankle := foot.origin
		var shift := Vector3(0, 0, ankle.z * (stride - 1.0))
		if dt > 0.0:
			_air[i] = smoothstep(0.0, IN_AIR, (ankle.z - _ankle[i]) / dt)
		_ankle[i] = ankle.z
		var air := _air[i]
		if air > 0.8:
			_up[i] = true
		elif air < 0.1 and _up[i]:
			_up[i] = false
			landed.emit()
		var swing := clampf(inverse_lerp(BACK, FRONT, ankle.z), 0.0, 1.0)
		var want := _want(base * (ankle + shift), base * (toe.origin + shift), air, swing)
		if absf(_height[i] - want) > 0.5:      # Raumwechsel, Sprung zu einer Tür
			_height[i] = want
		_height[i] = lerpf(_height[i], want, 1.0 - exp(-RATE * dt))
		var target := ankle + shift + Vector3(0, _height[i] - base.origin.y, 0)
		if target.distance_to(ankle) > 0.003:
			# in der Luft die Fußspitze anheben, sonst streift sie die nächste Kante
			_solve(skel, b, target, air * smoothstep(0.0, FLAT, swing) * clampf((1.0 - stride) * 2.0, 0.0, 0.85))


## Höhe unter einem Fuß. air: wie weit er in der Luft ist, swing: wie weit er nach vorn geschwungen ist (beides 0 bis 1).
func _want(heel: Vector3, toe: Vector3, air: float, swing: float) -> float:
	var mid := Vector2(heel.x + toe.x, heel.z + toe.z) / 2.0
	var ahead := Vector2(toe.x - heel.x, toe.z - heel.z).normalized() * Stairs.TREAD / 2.0
	var line: float = slope.call(mid)
	var rise: float = slope.call(mid + ahead) - slope.call(mid - ahead)
	var arc: Array = ARC_UP if rise > 0.0 else ARC_DOWN
	var over: float = arc[0] * absf(rise) * smoothstep(0.0, arc[1], swing) * (1.0 - smoothstep(arc[2], 1.0, swing))
	return lerpf(ground.call(mid), line + over, air)


func _find_bones(skel: Skeleton3D) -> void:
	for s: String in SIDES:
		var b := {}
		for n in ["thigh", "shin", "foot", "toe"]:
			b[n] = skel.find_bone("DEF-%s.%s" % [n, s])
		# Enden der Sohle im Raum ihrer Knochen
		var foot := skel.get_bone_global_rest(b["foot"])
		var toe := skel.get_bone_global_rest(b["toe"])
		b["heel"] = foot.affine_inverse() * Vector3(foot.origin.x, 0, foot.origin.z + HEEL)
		b["tip"] = toe.affine_inverse() * Vector3(toe.origin.x, 0, toe.origin.z + TIP)
		_bones.append(b)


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
