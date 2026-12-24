class_name Npc3D
extends Node3D
## Figur, die in einem 3D-Raum an ihrem Platz steht (Pjotr): eigenes Modell an Martins Skelett, Bewegungen aus
## martin.glb. Beim Sprechen (talking) gestikuliert sie, turn_to() wendet sie jemandem zu. Anlegen mit Room3D.add_npc3d().
## Im GLB: Meshes <Name>, <Name>_Mouth (Mund-Aufkleber) und weitere Teile; eine Animation Cup (Becher in der rechten
## Hand: Sekunde 0 halten, Sekunde 1 trinken) ist freiwillig.

const IDLE := "Idle_Subtle"
const TALK := "Idle_Talking"
const TURN_SPEED := 4.0
const BODY := Vector3(0.62, 1.8, 0.62)     # Klickfläche (m)
const DRINK_PAUSE := Vector2(9.0, 20.0)     # s zwischen zwei Schlucken

var talking := false
var meshes: Array[MeshInstance3D] = []
var body := StaticBody3D.new()

var _room: Room3D
var _anim: AnimationPlayer
var _mouth: Mouth3D
var _cup: ArmPose
var _drink_in := 6.0
var _drinking: Tween
var _home := 0.0
var _want := 0.0


func _init(glb: String, room: Room3D) -> void:
	_room = room
	var base := Martin3D.GLB.instantiate()
	add_child(base)
	var skel: Skeleton3D = base.find_children("*", "Skeleton3D", true, false)[0]
	for mi in base.find_children("*", "MeshInstance3D", true, false):
		mi.free()
	_anim = base.find_child("AnimationPlayer", true, false)
	var figure := (load(glb) as PackedScene).instantiate()
	var parts := FigureParts.attach(skel, figure)
	for n: String in parts:
		FigureParts.matte(parts[n])
		if n.ends_with("_Mouth"):
			_mouth = Mouth3D.new(parts[n])
		else:
			meshes.append(parts[n])
	var own: AnimationPlayer = figure.find_child("AnimationPlayer", true, false)
	if own and own.has_animation("Cup"):
		_cup = ArmPose.new(own.get_animation("Cup"))
		skel.add_child(_cup)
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
	return _room.camera.to_screen(position + Vector3(0, BODY.y + 0.1, 0))


func _process(dt: float) -> void:
	rotation.y = lerp_angle(rotation.y, _want, 1.0 - exp(-TURN_SPEED * dt))
	var a := TALK if talking else IDLE
	if _anim.current_animation != a:
		_anim.play(a, 0.4)
	if _mouth:
		_mouth.update(dt, talking)
	if _cup:
		_update_cup(dt)


## Ab und zu ein Schluck Kaffee, aber nicht beim Reden
func _update_cup(dt: float) -> void:
	if talking:
		if _drinking:
			_drinking.kill()
			_drinking = null
		_cup.time = move_toward(_cup.time, 0.0, dt * 1.5)
		_drink_in = maxf(_drink_in, 4.0)
		return
	_drink_in -= dt
	if _drink_in <= 0.0:
		_drink_in = randf_range(DRINK_PAUSE.x, DRINK_PAUSE.y)
		_drinking = create_tween().set_trans(Tween.TRANS_SINE)
		_drinking.tween_property(_cup, "time", 1.0, 1.1)
		_drinking.tween_interval(1.0)
		_drinking.tween_property(_cup, "time", 0.0, 1.2)
