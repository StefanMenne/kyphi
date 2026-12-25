class_name Npc3D
extends Node3D
## Figur, die in einem 3D-Raum an ihrem Platz steht (Pjotr, Frau Ackermann): eigenes Modell an Martins Skelett,
## Bewegungen aus martin.glb. Beim Sprechen (talking) gestikuliert sie, turn_to() wendet sie jemandem zu. Anlegen mit
## Room3D.add_npc3d().
## Im GLB: Meshes <Name>, <Name>_Mouth (Mund-Aufkleber) und weitere Teile; freiwillig eine Animation, mit der der rechte
## Arm etwas hält: Sekunde 0 Ruhe, Sekunde 1 angehoben (Pjotr trinkt, Frau Ackermann zündet das Feuerzeug an).

const IDLE := "Idle_Subtle"
const TALK := "Idle_Talking"
const TURN_SPEED := 4.0
const BODY := Vector3(0.62, 1.8, 0.62)     # Klickfläche (m)
const LIFT_PAUSE := Vector2(9.0, 20.0)      # s zwischen zweimal Anheben

var talking := false
## Stelle der Haltungs-Animation (s), solange die Figur redet oder sich jemandem zugewandt hat (der Koch senkt die Kelle)
var talk_hold := 0.0
var meshes: Array[MeshInstance3D] = []
## Alle Teile des GLB: Name -> MeshInstance3D
var parts := {}
var body := StaticBody3D.new()

var _room: Room3D
var _anim: AnimationPlayer
var _mouth: Mouth3D
var _hold: ArmPose
var _lift_in := 6.0
var _lifting: Tween
var _home := 0.0
var _want := 0.0


## size: Körpergröße im Vergleich zu Martins Skelett
func _init(glb: String, room: Room3D, size := 1.0) -> void:
	_room = room
	scale = Vector3.ONE * size
	var base := Martin3D.GLB.instantiate()
	add_child(base)
	var skel: Skeleton3D = base.find_children("*", "Skeleton3D", true, false)[0]
	for mi in base.find_children("*", "MeshInstance3D", true, false):
		mi.free()
	_anim = base.find_child("AnimationPlayer", true, false)
	var figure := (load(glb) as PackedScene).instantiate()
	parts = FigureParts.attach(skel, figure)
	for n: String in parts:
		FigureParts.matte(parts[n])
		if n.ends_with("_Mouth"):
			_mouth = Mouth3D.new(parts[n])
		else:
			meshes.append(parts[n])
	var own: AnimationPlayer = figure.find_child("AnimationPlayer", true, false)
	if own and not own.get_animation_list().is_empty():
		_hold = ArmPose.new(own.get_animation(own.get_animation_list()[0]))
		skel.add_child(_hold)
	figure.free()
	add_child(SoftShadow.new(skel, func(_p: Vector2) -> float: return position.y))
	for a in [IDLE, TALK]:
		_anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	_anim.play(IDLE)
	var box := BoxShape3D.new()
	box.size = BODY
	var shape := CollisionShape3D.new()
	shape.shape = box
	shape.position.y = BODY.y / 2.0
	body.add_child(shape)
	add_child(body)


## Platz und Blickrichtung (Grad), zu der die Figur nach einem Gespräch zurückkehrt
func place(p: Vector3, yaw: float) -> void:
	position = p
	_home = deg_to_rad(yaw)
	_want = _home
	rotation.y = _home


func turn_to(p: Vector3) -> void:
	_want = atan2(p.x - position.x, p.z - position.z)


func turn_back() -> void:
	_want = _home


## Bildschirmpunkt für Untertitel
func speech_anchor() -> Vector2:
	return _room.camera.to_screen(position + Vector3(0, BODY.y * scale.y + 0.1, 0))


func _process(dt: float) -> void:
	rotation.y = lerp_angle(rotation.y, _want, 1.0 - exp(-TURN_SPEED * dt))
	var a := TALK if talking else IDLE
	if _anim.current_animation != a:
		_anim.play(a, 0.4)
	if _mouth:
		_mouth.update(dt, talking)
	if _hold and _hold.active:
		_update_hold(dt)


## Hält die Figur etwas in der Hand? Sonst bewegt sich der Arm wie der übrige Körper.
func set_holding(on: bool) -> void:
	_hold.active = on


## 0 Ruhe, 1 ganz angehoben
func lifted() -> float:
	return _hold.time


## Ab und zu anheben, aber nicht beim Reden
func _update_hold(dt: float) -> void:
	if talking or (talk_hold > 0.0 and _want != _home):
		if _lifting:
			_lifting.kill()
			_lifting = null
		_hold.time = move_toward(_hold.time, talk_hold, dt * 1.5)
		_lift_in = maxf(_lift_in, 4.0)
		return
	if _lifting == null or not _lifting.is_valid():
		_hold.time = move_toward(_hold.time, 0.0, dt * 1.5)
	_lift_in -= dt
	if _lift_in <= 0.0:
		_lift_in = randf_range(LIFT_PAUSE.x, LIFT_PAUSE.y)
		_lifting = create_tween().set_trans(Tween.TRANS_SINE)
		_lifting.tween_property(_hold, "time", 1.0, 1.1)
		_lifting.tween_interval(1.0)
		_lifting.tween_property(_hold, "time", 0.0, 1.2)
