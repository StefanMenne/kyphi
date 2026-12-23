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

var target: Node3D
var box := AABB()
## Pfeiltasten wirken (nicht im Menü)
var keys := false
var _yaw := 14.0
var _pitch := 12.0
var _dist := 3.0


func _init() -> void:
	projection = PROJECTION_FRUSTUM
	near = 0.05
	far = 40.0
	size = SCREEN.y * near / FOCAL
	frustum_offset = Vector2(SCREEN.x / 2.0 - CENTER.x, CENTER.y - SCREEN.y / 2.0) * near / FOCAL


func orbit(rel: Vector2) -> void:
	_yaw -= rel.x * 0.3
	_pitch = clampf(_pitch + rel.y * 0.2, -5.0, 60.0)


func zoom(k: float) -> void:
	_dist = clampf(_dist * k, 1.2, 5.0)


func snap() -> void:
	transform = _goal()


func _goal() -> Transform3D:
	var b := Basis.from_euler(Vector3(deg_to_rad(-_pitch), deg_to_rad(_yaw), 0))
	var p := target.position + Vector3(0, LOOK_AT_Y, 0) + b.z * _dist
	return Transform3D(b, p.clamp(box.position, box.end))


func _process(dt: float) -> void:
	if target == null:
		return
	if keys:
		orbit(Input.get_vector("ui_right", "ui_left", "ui_down", "ui_up") * KEY_SPEED * dt)
	transform = transform.interpolate_with(_goal(), 1.0 - exp(-6.0 * dt))


## Sehstrahl durch einen Bildpunkt (project_ray_normal berücksichtigt frustum_offset nicht)
func ray(screen: Vector2) -> Vector3:
	var v := (screen - CENTER) / FOCAL
	return (global_basis * Vector3(v.x, -v.y, -1.0)).normalized()


func to_screen(p: Vector3) -> Vector2:
	var q := global_transform.affine_inverse() * p
	return CENTER + Vector2(q.x, -q.y) / maxf(-q.z, 0.01) * FOCAL
