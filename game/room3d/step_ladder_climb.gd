class_name StepLadderClimb
extends LadderClimb
## Die aufgeklappte Malerleiter: Martin steigt vier Stufen hinauf, hält sich an den Holmen und arbeitet oben mit der
## rechten Hand über Kopf. Maße wie ladder() in kyphi-assets/rooms3d/altar_room/scene.py.

const REACH_TIME := 0.55                # s bis die Hand oben ist
const HOLD_TIME := 0.5                  # s die Hand oben arbeitet
const TOP := 3                          # Stufe, auf der er stehen bleibt
const FLOOR_Z := 0.47                   # Fußballen am Boden vor der Leiter
const START_AT := Vector3(0, 0, FLOOR_Z + BODY_BACK)     # Standort, wie start()
const FINGERS := 0.17                   # Fingerspitzen vor dem Handgelenk

## Stelle im Raum, an der er oben arbeitet, und wie weit die Hand dort ist (0 bis 1)
var work := Vector3.ZERO
var reach := 0.0


func _init(ladder: Vector3) -> void:
	super(ladder)
	moves = [[0, -1, 0], [1, -1, 1], [0, 0, 2], [1, 1, 3], [0, 2, 3]]


## Greift nach oben an die Stelle p (Fingerspitzen), ruft dort contact auf und nimmt die Hand wieder herunter
func touch(p: Vector3, contact: Callable) -> void:
	work = p
	var t := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(self, "reach", 1.0, REACH_TIME)
	t.tween_interval(HOLD_TIME)
	await Game.main.ui.until_or_skip(t.finished)
	t.kill()
	reach = 1.0
	contact.call()
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(self, "reach", 0.0, REACH_TIME)


func _rung(i: int) -> Vector3:
	if i < 0:
		return Vector3(0, 0, FLOOR_Z)
	var y := 0.24 + i * 0.235
	return Vector3(0, y + 0.014, 0.36 - 0.2463 * y)


## Holm in der Höhe y, rechts (side 1) oder links (-1)
static func _rail(side: float, y: float) -> Vector3:
	return Vector3(side * (0.235 - 0.0522 * y), y, 0.36 - 0.2463 * y)


func _top() -> Vector3:
	return _rung(TOP)


func _hip_back() -> float:
	return 0.06 * _ease(-0.6, 0.6, at) * (1.0 - _ease(4.0, 5.0, at))


## Vorbeugen zu den Holmen, oben leicht zur Arbeit; Blick nach oben
func _torso() -> Vector2:
	return Vector2(14.0 * _ease(-1.0, 0.0, at) + 10.0 * _ease(1.0, 3.0, at) - 22.0 * _ease(3.4, 4.8, at) + 9.0 * reach,
		8.0 * _ease(-1.0, 0.0, at) + 14.0 * _ease(3.5, 5.0, at) + 20.0 * reach)


func _bend_more(skel: Skeleton3D) -> void:
	_turn(skel, _bones["shoulderR"], Quaternion(Vector3.BACK, -deg_to_rad(14.0 * reach)))


func _hand(side: int) -> Array:
	var out := 1.0 if side == 1 else -1.0
	if side == 1 and reach > 0.0:
		# vor dem Körper hinauf, nicht seitlich ausholen
		var up := Vector3(-0.15, 1, -0.2).normalized()
		var rise := _ease(0.15, 1.0, reach)
		var chest := _player.position - _foot_of + Vector3(0.20, 1.20, -0.34)
		return [chest.lerp(work - _foot_of - up * (FINGERS - PALM), rise) + Vector3(0, 0, -0.12 * sin(PI * rise)),
			Vector3(-0.1, 0.6, -0.8).slerp(up, rise), Vector3(0.9, 0.3, 0.1).slerp(Vector3(0.5, 0.1, 0.8), rise), _ease(0.0, 0.4, reach), 0.35]
	var dir := Vector3(-0.25 * out, 0.35, -0.9)
	var back := Vector3(out, 0.1, -0.2)
	if side == 0:
		var y := lerpf(1.13, 1.30, _ease(1.0, 1.6, at))
		return [_rail(out, y), dir, back, _ease(-0.9, -0.1, at) * (1.0 - _ease(3.0, 3.9, at)), 1.0]
	var over := _ease(2.0, 2.7, at)
	var top := Vector3(0.15, 1.40, 0.03)
	return [_rail(out, lerpf(1.17, 1.32, _ease(0.9, 1.8, at))).lerp(top, over) + Vector3(0, 0.06 * sin(PI * over), 0), dir.lerp(Vector3(-0.2, -0.2, -1), over),
		back.lerp(Vector3(0.1, 1, -0.1), over), _ease(-0.8, 0.0, at) * (1.0 - _ease(3.3, 4.2, at)), 1.0]
