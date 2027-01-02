class_name Npc3D
extends Node3D
## Figur, die in einem 3D-Raum an ihrem Platz steht (Pjotr, Frau Ackermann) oder sitzt (Gast der Kantine, Siebert, set_sitting):
## eigenes Modell an Martins Skelett, Bewegungen aus martin.glb. Beim Sprechen (talking) gestikuliert sie, turn_to()
## wendet sie jemandem zu, walk() lässt sie gehen. Anlegen mit Room3D.add_npc3d().
## Im GLB: Meshes <Name>, <Name>_Mouth (Mund-Aufkleber) und weitere Teile; freiwillig eine Animation, mit der der rechte
## Arm etwas hält: Sekunde 0 Ruhe, Sekunde 1 angehoben (Pjotr trinkt, Frau Ackermann zündet das Feuerzeug an),
## und die Animation „Type“: beide Hände arbeiten in Schleife (Siebert tippt, set_typing).

const IDLE := "Idle_Subtle"
const TALK := "Idle_Talking"
const TYPE := "Type"
const SIT_IDLE := "Sitting_Idle"
const SIT_TALK := "Sitting_Talking"
const SIT_DOWN := "Sitting_Enter"
const STAND_UP := "Sitting_Exit"
## s bis zur Endhaltung; danach springen die beiden Animationen wieder zurück
const SIT_TIMES := {SIT_DOWN: 1.3, STAND_UP: 1.04}
const TURN_SPEED := 4.0
## Höhe des Kopfs (m) für Untertitel: stehend, sitzend, am Boden
const TOP := 1.8
const SIT_TOP := 1.4
const REST_TOP := 0.95
const SIT_BACK := 0.22                      # m, der sitzende Körper ist hinter den Füßen
const LIFT_PAUSE := Vector2(9.0, 20.0)      # s zwischen zweimal Anheben

var talking := false
## Stelle der Haltungs-Animation (s), solange die Figur redet oder sich jemandem zugewandt hat (der Koch senkt die Kelle)
var talk_hold := 0.0
var lift_pause := LIFT_PAUSE
var sitting := false
## Animation, in der die Figur am Boden ruht, auch beim Reden (Mirko); leer: steht oder sitzt
var resting := ""
var meshes: Array[MeshInstance3D] = []
## Alle Teile des GLB: Name -> MeshInstance3D
var parts := {}

var _room: Room3D
## m über dem Boden des Raums (Stuhl auf einem Podest)
var _lift := 0.0
var _anim: AnimationPlayer
var _skel: Skeleton3D
var _mouth: Mouth3D
var _hold: ArmPose
var _typing: ArmPose
var _lift_in := 6.0
var _lifting: Tween
var _home := 0.0
var _want := 0.0
## geht gerade (walk)
var walking := false
## rutscht gerade (scoot)
var scooting := false
## steht auf, setzt sich oder geht: _process() wählt keine Animation
var _acting := false
var _shape: FigureShape


## size: Körpergröße im Vergleich zu Martins Skelett
func _init(glb: String, room: Room3D, size := 1.0) -> void:
	_room = room
	scale = Vector3.ONE * size
	var base := Martin3D.GLB.instantiate()
	add_child(base)
	var skel: Skeleton3D = base.find_children("*", "Skeleton3D", true, false)[0]
	for mi in base.find_children("*", "MeshInstance3D", true, false):
		mi.free()
	_skel = skel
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
	for a in own.get_animation_list() if own else PackedStringArray():
		var arm := ArmPose.new(own.get_animation(a))
		skel.add_child(arm)
		if a == TYPE:
			arm.loop = true
			arm.active = false
			_typing = arm
		else:
			_hold = arm
	figure.free()
	add_child(SoftShadow.new(skel, func(p: Vector2) -> float: return room.ground(p) + _lift, func(p: Vector2) -> Vector3: return room.ground_normal(p)))
	for a in [IDLE, TALK, SIT_IDLE, SIT_TALK, Martin3D.WALK]:
		_anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	for a: String in SIT_TIMES:
		_anim.get_animation(a).length = SIT_TIMES[a]
	_anim.play(IDLE)
	_shape = FigureShape.new(skel, meshes)


## Platz und Blickrichtung (Grad), zu der die Figur nach einem Gespräch zurückkehrt
func place(p: Vector3, yaw: float) -> void:
	position = p
	_lift = p.y - _room.ground(Vector2(p.x, p.z))
	_home = deg_to_rad(yaw)
	_want = _home
	rotation.y = _home


## Haltung über den Animationen (HandRest)
func attach_modifier(m: SkeletonModifier3D) -> void:
	_skel.add_child(m)


## Mitte der rechten Hand im Raum
func hand() -> Vector3:
	return _skel.global_transform * (_skel.get_bone_global_pose(_skel.find_bone("DEF-hand.R")) * Vector3(0, 0.08, 0))


## Klickflächen der Figur in der Nähe des Sehstrahls (FigureShape.boxes)
func click_boxes(from: Vector3, dir: Vector3, margin: float) -> Array[Array]:
	return _shape.boxes(from, dir, margin)


## Sitzen oder stehen; der Platz (place) ist beide Male der der Füße. animated: hinsetzen oder aufstehen (await)
func set_sitting(on: bool, animated := false) -> void:
	sitting = on
	if not animated or Game.fast:
		_anim.play(SIT_IDLE if on else IDLE)
		return
	_acting = true
	_anim.play(SIT_DOWN if on else STAND_UP, 0.25)
	await _anim.animation_finished
	_acting = false


## Am Boden ruhen: Animation anim statt Stehen und Reden
func set_resting(anim: String) -> void:
	resting = anim
	_anim.get_animation(anim).loop_mode = Animation.LOOP_LINEAR
	_anim.play(anim)


## Geht über die Punkte (x, z) auf dem Boden des Raums, bleibt dort mit Blickrichtung yaw (Grad) stehen; der neue Platz der Figur
func walk(points: PackedVector2Array, yaw: float) -> void:
	var at := Vector2(position.x, position.z)
	if Game.fast:
		at = points[-1]
		place(Vector3(at.x, _room.ground(at) + _lift, at.y), yaw)
		return
	_acting = true
	walking = true
	_anim.play(Martin3D.WALK, 0.3)
	var speed := Martin3D.walk_speed()
	for p in points:
		while at.distance_to(p) > 0.01:
			turn_to(Vector3(p.x, 0, p.y))
			var k := clampf(cos(angle_difference(rotation.y, _want)), 0.0, 1.0)
			at = at.move_toward(p, speed * k * get_process_delta_time())
			position = Vector3(at.x, _room.ground(at) + _lift, at.y)
			await get_tree().process_frame
	_home = deg_to_rad(yaw)
	_want = _home
	_acting = false
	walking = false


## Einmal-Bewegung aus martin.glb an Ort und Stelle; at_contact läuft, wenn die Hand am Ziel ist
func act(a: String, at_contact: Callable) -> void:
	if Game.fast:
		at_contact.call()
		return
	_acting = true
	_anim.play(a, 0.25)
	var length := _anim.get_animation(a).length
	await get_tree().create_timer(length * Martin3D.CONTACT).timeout
	at_contact.call()
	await get_tree().create_timer(length * (1.0 - Martin3D.CONTACT)).timeout
	_acting = false


## Im Sitzen bleibt die Figur, wie sie sitzt
func turn_to(p: Vector3) -> void:
	if not sitting and resting == "":
		_want = atan2(p.x - position.x, p.z - position.z)


func turn_back() -> void:
	_want = _home


## Bildschirmpunkt für Untertitel
func speech_anchor() -> Vector2:
	var top := Vector3(0, REST_TOP if resting != "" else (SIT_TOP if sitting else TOP), -SIT_BACK if sitting else 0.0)
	return _room.camera.to_screen(global_transform * top + Vector3(0, 0.1, 0))


func _process(dt: float) -> void:
	rotation.y = lerp_angle(rotation.y, _want, 1.0 - exp(-TURN_SPEED * dt))
	if not _acting:
		var a := (SIT_TALK if talking else SIT_IDLE) if sitting else (TALK if talking else IDLE)
		if resting != "":
			a = resting
		if _anim.current_animation != a:
			_anim.play(a, 0.4)
	if _mouth:
		_mouth.update(dt, talking)
	if _hold and _hold.active and resting == "":
		_update_hold(dt)


## Hält die Figur etwas in der Hand? Sonst bewegt sich der Arm wie der übrige Körper.
## time: s, in denen der Arm weich in die andere Haltung übergeht
func set_holding(on: bool, time := 0.0) -> void:
	_lift_in = maxf(_lift_in, 4.0)
	await _blend(_hold, on, time)


## Mit beiden Händen tippen (Animation „Type“)
func set_typing(on: bool, time := 0.5) -> void:
	await _blend(_typing, on, time)


func _blend(arm: ArmPose, on: bool, time: float) -> void:
	if time > 0.0:
		if on:
			arm.influence = 0.0
		arm.active = true
		await create_tween().tween_property(arm, "influence", 1.0 if on else 0.0, time).finished
	arm.influence = 1.0
	arm.active = on


## Am Boden sitzend rückwärts rutschen: dist (m) in pushes Schüben. Die Haltung hat bei Sekunde 1 Hände und einen Fuß um push (m) weiter
## vorn am Körper: Sie bleiben beim Schub am Platz und rücken danach nach.
func scoot(pushes: int, push: float) -> void:
	scooting = true
	for i in pushes:
		var back := position - global_basis.z.normalized() * push
		var t := create_tween().set_trans(Tween.TRANS_SINE)
		t.tween_property(self, "position", back, 0.55)
		t.parallel().tween_property(_hold, "time", 1.0, 0.55)
		t.tween_property(_hold, "time", 0.0, 0.35).set_delay(0.1)
		await t.finished
	scooting = false


## 0 Ruhe, 1 ganz angehoben
func lifted() -> float:
	return _hold.time


## Einmal in die angehobene Haltung und zurück (s); at_top läuft an der Umkehr
func lift_once(there: float, back: float, at_top: Callable) -> void:
	if _lifting:
		_lifting.kill()
	_lifting = create_tween().set_trans(Tween.TRANS_SINE)
	_lifting.tween_property(_hold, "time", 1.0, there)
	_lifting.tween_callback(at_top)
	_lifting.tween_interval(0.15)
	_lifting.tween_property(_hold, "time", 0.0, back)
	await _lifting.finished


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
		_lift_in = randf_range(lift_pause.x, lift_pause.y)
		_lifting = create_tween().set_trans(Tween.TRANS_SINE)
		_lifting.tween_property(_hold, "time", 1.0, 1.1)
		_lifting.tween_interval(1.0)
		_lifting.tween_property(_hold, "time", 0.0, 1.2)
