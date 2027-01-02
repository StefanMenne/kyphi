class_name LadderClimb
extends SkeletonModifier3D
## Martin steigt eine Leiter hinauf und rückwärts wieder herunter. Füße und Hände werden auf Stufen und Holme gesetzt
## (Zwei-Knochen-IK), der Rest des Körpers spielt seine Stehanimation. Die Leitern selbst sind Unterklassen
## (StepLadderClimb, LeanLadderClimb): Maße, Schritte, Griffe. Achsen der Leiter: Ursprung am Boden, er steht vor ihr bei
## +z und blickt nach -z. Ablauf: Martin3D.mount_ladder(), up(), down(), Martin3D.leave_ladder().

const START := -1.0                     # davor greift er an die Leiter
const BODY_BACK := 0.08                 # Körpermitte hinter den Fußballen, am Boden
const ANKLE := Vector3(0, 0.07, -0.15)  # Knöchel gegenüber dem Fußballen, flacher Fuß
const SOLE := 0.02                      # Fußballen (Gelenk) über der Sohle
const PALM := 0.085                     # Handteller vor dem Handgelenk
const GRIP := "Climb_Ladder"            # ihre Finger greifen zu

## Ablauf: START am Boden, 0 Hände an der Leiter, moves.size() oben
var at := START
## Schritte: Fuß (0 links, 1 rechts), von Stufe, auf Stufe (-1 = Boden)
var moves := []
var phase := 0.52                       # s je Schritt
var foot_x := 0.10

var _player: Martin3D
var _foot_of: Vector3                   # Fuß der Leiter im Raum
var _bones := {}
var _fingers: Array[Dictionary] = [{}, {}]      # Knochen -> Drehung beim Greifen
var _grip: Animation


func _init(ladder: Vector3) -> void:
	_foot_of = ladder


func setup(player: Martin3D, grip: Animation) -> void:
	_player = player
	_grip = grip


## Standort vor der Leiter
func start() -> Vector3:
	return _foot_of + _rung(-1) + Vector3(0, 0, BODY_BACK)


func up() -> void:
	await _go(float(moves.size()))


func down() -> void:
	await _go(START)


## Ohne Bewegung an eine Stelle des Ablaufs
func jump(to: float) -> void:
	_set_at(to)


func _go(to: float) -> void:
	var t := create_tween()
	t.tween_method(_set_at, at, to, absf(to - at) * phase)
	await Game.main.ui.until_or_skip(t.finished)      # ein Klick überspringt
	t.kill()
	_set_at(to)


func _set_at(v: float) -> void:
	var before := at
	at = v
	# ein Fuß setzt auf: aufwärts am Ende, abwärts am Anfang seines Schritts
	if floorf(before) != floorf(at) and at > 0.0 and absf(at - before) < 0.5:
		Game.main.sounds.rung()
	_player.position = _foot_of + _body()


# Was die Leiter ausmacht

## Stelle des Fußballens auf der Stufe i, -1 = Boden davor
func _rung(_i: int) -> Vector3:
	return Vector3.ZERO


## Hand side (0 links, 1 rechts): [Stelle, Richtung der Finger, Handrücken, Gewicht, wie weit sie zugreift] in den
## Achsen der Leiter
func _hand(_side: int) -> Array:
	return [Vector3.ZERO, Vector3.FORWARD, Vector3.UP, 0.0, 1.0]


## Vorbeugen und Kopf heben (Grad)
func _torso() -> Vector2:
	return Vector2.ZERO


## Hüfte weiter zurück als am Boden, Platz für die Knie (m)
func _hip_back() -> float:
	return 0.0


# Ablauf

static func _ease(a: float, b: float, v: float) -> float:
	return smoothstep(a, b, v)


## Körpermitte am Boden unter ihm: folgt dem Fuß, auf dem er steht
func _body() -> Vector3:
	var keys: Array[Vector3] = [_rung(-1)]
	for i in range(moves.size() - 1):
		keys.append(_rung(i - 1).lerp(_rung(i), 0.3))
	keys.append(_top())
	var v := clampf(at, 0.0, float(moves.size()))
	var i := mini(int(v), moves.size() - 1)
	var p := keys[i].lerp(keys[i + 1], _ease(0.0, 1.0, v - i))
	# beim Steigen die Hüfte über den tragenden Fuß
	var sway := sin(PI * (v - i)) * 0.035 * (1.0 if moves[i][0] == 0 else -1.0)
	return p + Vector3(sway * _ease(-0.6, 0.6, at), 0, BODY_BACK + _hip_back())


## Körpermitte nach dem letzten Schritt
func _top() -> Vector3:
	var n := moves.size() - 1
	return _rung(n - 1).lerp(_rung(n), 0.3)


## Fußballen im Ablauf
func _ball(foot: int) -> Vector3:
	var p := _rung(-1)
	for i in moves.size():
		if moves[i][0] != foot or at <= i:
			continue
		var t := clampf(at - i, 0.0, 1.0)
		var a := _rung(moves[i][1])
		var b := _rung(moves[i][2])
		t = _ease(0.12, 0.92, t)
		# erst heben, mit Abstand an den Stufen vorbei, dann vor
		p = Vector3(0, lerpf(a.y, b.y, _ease(0.0, 0.85, t)) + 0.05 * sin(PI * t), lerpf(a.z, b.z, _ease(0.35, 1.0, t)) + 0.10 * sin(PI * t))
	p.x = foot_x * (1.0 if foot == 1 else -1.0)
	return p


# Knochen

func _find_bones(skel: Skeleton3D) -> void:
	for s in ["L", "R"]:
		for n in ["thigh", "shin", "foot", "toe", "upper_arm", "forearm", "forearm.R.001", "hand", "shoulder"]:
			var bone: String = "DEF-forearm.%s.001" % s if n == "forearm.R.001" else "DEF-%s.%s" % [n, s]
			_bones[("roll" if n == "forearm.R.001" else n) + s] = skel.find_bone(bone)
	for t in _grip.get_track_count():
		if _grip.track_get_type(t) != Animation.TYPE_ROTATION_3D:
			continue
		var bone := String(_grip.track_get_path(t).get_concatenated_subnames())
		if bone.contains("f_") or bone.contains("thumb"):
			_fingers[0 if bone.contains(".L") else 1][skel.find_bone(bone)] = _grip.rotation_track_interpolate(t, 0.0)


func _process_modification_with_delta(_dt: float) -> void:
	var skel := get_skeleton()
	if _bones.is_empty():
		_find_bones(skel)
	var to_skel := skel.global_transform.affine_inverse() * Transform3D(Basis.IDENTITY, _foot_of)
	var torso := _torso()
	for n in ["DEF-spine.001", "DEF-spine.002", "DEF-spine.003"]:
		_turn(skel, skel.find_bone(n), Quaternion(Vector3.RIGHT, deg_to_rad(torso.x / 3.0)))
	for n in ["DEF-spine.005", "DEF-spine.006"]:
		_turn(skel, skel.find_bone(n), Quaternion(Vector3.RIGHT, -deg_to_rad(torso.y / 2.0)))
	_bend_more(skel)
	var stand := _ease(START, START + 0.6, at)      # aus dem Stehen in die Fußstellung vor der Leiter
	for foot in 2:
		_leg(skel, "LR"[foot], to_skel * _ball(foot), stand)
	for side in 2:
		var h := _hand(side)
		if h[3] > 0.001:
			_arm(skel, side, to_skel * (h[0] as Vector3), to_skel.basis * (h[1] as Vector3), to_skel.basis * (h[2] as Vector3), h[3], h[4])


## Weitere Knochen vor Armen und Beinen
func _bend_more(_skel: Skeleton3D) -> void:
	pass


## ball: Fußballen auf der Stufe (Sohle). Reicht das Bein nicht, hebt sich die Ferse.
func _leg(skel: Skeleton3D, s: String, ball: Vector3, weight: float) -> void:
	var thigh := skel.get_bone_global_pose(_bones["thigh" + s])
	var shin := skel.get_bone_global_pose(_bones["shin" + s])
	var foot := skel.get_bone_global_pose(_bones["foot" + s])
	var joint := ball + Vector3(0, SOLE, 0)
	var l1 := thigh.origin.distance_to(shin.origin)
	var l2 := shin.origin.distance_to(foot.origin)
	var pitch := 0.0
	var ankle := joint + ANKLE
	while pitch < 1.0 and ankle.distance_to(thigh.origin) > (l1 + l2) * 0.99:
		pitch += 0.04
		ankle = joint + Basis(Vector3.RIGHT, pitch) * ANKLE
	var out := 1.0 if s == "L" else -1.0
	var keep := _rotations(skel, ["thigh" + s, "shin" + s, "foot" + s, "toe" + s])
	_bend(skel, _bones["thigh" + s], _bones["shin" + s], _bones["foot" + s], ankle, Vector3(0.25 * out, 0.1, 1.0))
	var at_foot := skel.get_bone_global_pose(_bones["foot" + s]).origin
	skel.set_bone_global_pose(_bones["foot" + s], Transform3D(
		Basis(Vector3.RIGHT, pitch) * skel.get_bone_global_rest(_bones["foot" + s]).basis.orthonormalized(), at_foot))
	var at_toe := skel.get_bone_global_pose(_bones["toe" + s]).origin
	skel.set_bone_global_pose(_bones["toe" + s], Transform3D(skel.get_bone_global_rest(_bones["toe" + s]).basis.orthonormalized(), at_toe))
	_blend(skel, keep, weight)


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
		var grip := skel.get_bone_rest(b).basis.get_rotation_quaternion().slerp(_fingers[side][b], curl)
		skel.set_bone_pose_rotation(b, skel.get_bone_pose_rotation(b).slerp(grip, weight))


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
