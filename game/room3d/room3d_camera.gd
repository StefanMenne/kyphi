class_name Room3DCamera
extends Camera3D
## Kamera der 3D-Räume: folgt Martin weich und kreist um ihn (Pfeiltasten oder mittlere Maustaste ziehen, Mausrad:
## Abstand), bleibt im Raum. Lochkamera mit Shift: Die Bildmitte liegt über der Mitte des Fensters, weil unten die
## Inventarleiste ist.

const SCREEN := Vector2(1344, 864)       # Spielbild 768 + Inventarleiste 96
const CENTER := Vector2(672, 297)
const FOCAL := 900.0                     # Brennweite in Pixeln
const KEY_SPEED := 250.0                 # Pfeiltasten, entspricht Mausweg in Pixeln je Sekunde
const LOOK_AT_Y := 1.15                  # Höhe des Blickpunkts an Martin
const ABOVE_GROUND := 0.45               # m, im Freien
const LIFT_TIME := 0.8                   # s bis der Blickpunkt in einer lifts-Zone oben ist

var target: Node3D
var box := AABB()
## Körper, die nicht zwischen Kamera und Martin geraten sollen (Podest, Treppe): die Kamera rückt davor. Säulen nicht:
## Martin darf kurz verdeckt sein, das stört weniger als ein Sprung der Kamera
var solids: Array[AABB] = []
## Dachschrägen (Normale zeigt nach außen): die Kamera bleibt darunter
var slopes: Array[Plane] = []
## Bereiche am Boden, in denen die Kamera über Martins Kopf hinweg nach oben blickt: [Rect2 (x, z), Höhe des
## Blickpunkts, höchste Neigung beim Betreten]
var lifts: Array = []
## Höhe des Geländes an (x, z), im Freien: die Kamera bleibt darüber
var ground := Callable()
var max_dist := 5.0
var min_pitch := -5.0
var max_pitch := 60.0
## Blick aus target heraus, ohne Abstand: Pfeiltasten und Ziehen drehen den Kopf, statt um target zu kreisen
var first_person := false
## Pfeiltasten wirken (nicht im Menü)
var keys := false
var _yaw := 14.0
var _pitch := 12.0
var _dist := 3.0
var _look_y := LOOK_AT_Y
var _lifted := false
var _hold: Variant = null        # fester Blickpunkt (Vector3), solange hold() gilt
var _before := []               # Ansicht vor hold()


func _init() -> void:
	projection = PROJECTION_FRUSTUM
	near = 0.05
	far = 40.0
	size = SCREEN.y * near / FOCAL
	frustum_offset = Vector2(SCREEN.x / 2.0 - CENTER.x, CENTER.y - SCREEN.y / 2.0) * near / FOCAL


func orbit(rel: Vector2) -> void:
	var way := -1.0 if first_person else 1.0
	_yaw -= rel.x * 0.3 * way
	_pitch = clampf(_pitch + rel.y * 0.2 * way, min_pitch, max_pitch)


func zoom(k: float) -> void:
	_dist = clampf(_dist * k, 1.2, max_dist)


## Anfangsansicht des Raums (Grad, Meter)
func view(yaw: float, pitch: float, dist: float) -> void:
	_yaw = yaw
	_pitch = pitch
	_dist = dist


## Blickrichtung (Grad): Drehung und Neigung wie in view()
func aim() -> Vector2:
	return Vector2(_yaw, _pitch)


## Blickt auf look statt auf target, bis release(): etwas geschieht, das größer ist als Martin (Leiter)
func hold(look: Vector3, yaw: float, pitch: float, dist: float) -> void:
	_before = [_yaw, _pitch, _dist]
	_hold = look
	view(yaw, pitch, dist)


## Wieder target, mit der Ansicht von vorher
func release() -> void:
	_hold = null
	view(_before[0], _before[1], _before[2])


## Zone, in der Martin steht: Blickpunkt heben; die Neigung nur beim Betreten, danach darf der Spieler sie ändern
func _update_lift(dt: float) -> void:
	var want := LOOK_AT_Y
	var inside := false
	for l in lifts:
		if (l[0] as Rect2).has_point(Vector2(target.position.x, target.position.z)):
			inside = true
			want = l[1]
			if not _lifted:
				_pitch = minf(_pitch, l[2])
	_lifted = inside
	_look_y = move_toward(_look_y, want, absf(want - _look_y) * minf(dt / LIFT_TIME * 3.0, 1.0))


func snap() -> void:
	_update_lift(INF)
	transform = _goal()


func _goal() -> Transform3D:
	var b := Basis.from_euler(Vector3(deg_to_rad(-_pitch), deg_to_rad(_yaw), 0))
	var look: Vector3 = target.position + Vector3(0, _look_y, 0) if _hold == null else _hold
	var p := (look + b.z * (0.0 if first_person else _dist)).clamp(box.position, box.end)
	if ground.is_valid():
		p.y = maxf(p.y, ground.call(Vector2(p.x, p.z)) + ABOVE_GROUND)
	for s in slopes:
		p -= s.normal * maxf(s.distance_to(p), 0.0)
	for s in solids:
		var hit = s.intersects_segment(look, p)
		if hit != null:
			p = look + (p - look).limit_length(maxf(look.distance_to(hit) - 0.15, 0.6))
	return Transform3D(b, p)


func _process(dt: float) -> void:
	if target == null:
		return
	if keys:
		orbit(Input.get_vector("ui_right", "ui_left", "ui_down", "ui_up") * KEY_SPEED * dt)
	_update_lift(dt)
	transform = transform.interpolate_with(_goal(), 1.0 - exp(-6.0 * dt))


## Sehstrahl durch einen Bildpunkt (project_ray_normal berücksichtigt frustum_offset nicht)
func ray(screen: Vector2) -> Vector3:
	var v := (screen - CENTER) / FOCAL
	return (global_basis * Vector3(v.x, -v.y, -1.0)).normalized()


func to_screen(p: Vector3) -> Vector2:
	var q := global_transform.affine_inverse() * p
	return CENTER + Vector2(q.x, -q.y) / maxf(-q.z, 0.01) * FOCAL
