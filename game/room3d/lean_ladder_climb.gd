class_name LeanLadderClimb
extends LadderClimb
## Die auseinandergezogene Malerleiter, angelehnt: Martin greift Sprosse um Sprosse, Hand und Fuß über Kreuz. Maße wie
## ladder() in kyphi-assets/rooms3d/antarctica_antenna/scene.py.

const LEAN := 15.6                      # Neigung zur Wand (Grad)
const FIRST := 0.26                     # unterste Sprosse und Abstand der Sprossen, auf der Leiter gemessen (m)
const STEP := 0.29
const LAST_FOOT := 6                    # Sprosse, auf der er oben steht
const HANDS := 4                        # so viele Sprossen über dem neu gesetzten Fuß greift die Hand der anderen Seite
const FLOOR_Z := 0.14                   # Fußballen am Boden vor der Leiter


func _init(ladder: Vector3) -> void:
	super(ladder)
	phase = 0.6
	foot_x = 0.085
	for i in LAST_FOOT + 1:
		moves.append([i % 2, maxi(i - 2, -1), i])


func _rung(i: int) -> Vector3:
	return Vector3(0, 0, FLOOR_Z) if i < 0 else _bar(i) + Vector3(0, 0.012, 0.01)


## Mitte der Sprosse i
func _bar(i: int) -> Vector3:
	var up := FIRST + i * STEP
	return Vector3(0, up * cos(deg_to_rad(LEAN)), -up * sin(deg_to_rad(LEAN)))


func _hip_back() -> float:
	return 0.10 * _ease(0.4, 2.0, at)


func _torso() -> Vector2:
	# am Boden ist die Sprosse weiter weg
	return Vector2(22.0 - 8.0 * _ease(0.8, 2.0, at), 20.0) * _ease(-1.0, -0.1, at)


func _hand(side: int) -> Array:
	# side greift, während der Fuß der anderen Seite steigt; am Boden fassen beide dieselbe
	var rung := HANDS - 1
	var p := _hold(rung, side)
	for i in moves.size():
		if moves[i][0] == side or at <= i:
			continue
		var t := _ease(0.05, 0.75, at - i)
		p = _hold(rung, side).lerp(_hold(i + HANDS, side), t) + Vector3(0, 0, 0.07 * sin(PI * t))
		rung = i + HANDS
	return [p, Vector3(0, 0.45, -0.9), Vector3(0, 0.9, 0.45), _ease(-0.9, -0.1, at), 1.0]


## Handteller auf der Sprosse i
func _hold(i: int, side: int) -> Vector3:
	return _bar(i) + Vector3(0.11 * (1.0 if side == 1 else -1.0), 0.03, 0.01)
