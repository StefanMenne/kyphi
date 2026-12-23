class_name Martin3D
extends Node3D
## Martin in einem 3D-Raum (Room3D): gehen, drehen, Gesten, Mund, Schatten; in Metern. Gleiche Aufrufe wie Player3D,
## das ihn in den gemalten Räumen zeigt: walk_to, stop, face, gesture, set_suit, update_scale, head_screen_pos,
## talking, room, suit.

const GLB := preload("res://assets/characters/martin3d/martin.glb")
const INFO := "res://assets/characters/martin3d/martin.json"
const HEIGHT := 1.8
const IDLE := "Idle_Subtle"
const WALK := "Walk"
const TURN_SPEED := 10.0
const MOUTH_FRAMES := 5
## Zeitpunkt des Zugreifens, Anteil der Geste
const CONTACT := 0.45

var room: Room3D
var suit := false
var talking := false
var hand := BoneAttachment3D.new()

var _speed: float
var _anim: AnimationPlayer
var _mouth: StandardMaterial3D
var _mouth_next := 0.0
var _want_yaw := 0.0
var _goal := Vector3.ZERO
var _walking := false
var _token := 0


func _init() -> void:
	_speed = JSON.parse_string(FileAccess.get_file_as_string(INFO))[WALK]["speed"]
	var body := GLB.instantiate()
	add_child(body)
	for mi: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		_setup_material(mi)
	var skel: Skeleton3D = body.find_children("*", "Skeleton3D", true, false)[0]
	skel.add_child(hand)
	hand.bone_name = "DEF-hand.R"
	_anim = body.find_child("AnimationPlayer", true, false)
	for a in [IDLE, WALK]:
		_anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	_anim.play(IDLE)
	add_child(SoftShadow.new(skel))


## Das GLB leuchtet selbst (für Betrachter ohne Licht); hier soll das Licht des Raums gelten.
func _setup_material(mi: MeshInstance3D) -> void:
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for s in mi.mesh.get_surface_count():
		var m := mi.mesh.surface_get_material(s).duplicate() as StandardMaterial3D
		m.emission_enabled = false
		m.metallic = 0.0
		m.roughness = 0.85
		m.metallic_specular = 0.0
		mi.set_surface_override_material(s, m)
		if mi.name == "Martin_Mouth":
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.render_priority = 1
			_mouth = m


func _process(dt: float) -> void:
	if _walking:
		var way := _goal - position
		_want_yaw = atan2(way.x, way.z)
		# erst drehen, dann gehen
		var k := clampf(cos(angle_difference(rotation.y, _want_yaw)), 0.0, 1.0)
		position = position.move_toward(_goal, _speed * k * dt)
		_walking = position.distance_to(_goal) > 0.01
	rotation.y = lerp_angle(rotation.y, _want_yaw, 1.0 - exp(-TURN_SPEED * dt))
	_update_mouth(dt)


## Geht zu p; false, wenn ein neuer Weg oder stop() diesen abgelöst hat
func walk_to(p: Vector3) -> bool:
	_token += 1
	var my := _token
	_goal = room.floor_point(p)
	if Game.fast:
		position = _goal
		await get_tree().process_frame
		return my == _token
	if position.distance_to(_goal) > 0.01:
		if not _walking:
			_anim.play(WALK, 0.2)
		_walking = true
	while _walking and my == _token:
		await get_tree().process_frame
	if my != _token:
		return false
	_anim.play(IDLE, 0.3)
	return true


func stop() -> void:
	_token += 1
	if _walking:
		_walking = false
		_want_yaw = rotation.y
		_anim.play(IDLE, 0.3)


func set_yaw(deg: float) -> void:
	_want_yaw = deg_to_rad(deg)
	rotation.y = _want_yaw


## Dreht sich zu einem Punkt im Raum; kehrt sofort zurück, wenn etwas anderes die Richtung ändert.
func face(p: Vector3, instant := false) -> void:
	var want := atan2(p.x - position.x, p.z - position.z)
	_want_yaw = want
	if instant or Game.fast:
		rotation.y = want
		return
	while is_inside_tree() and _want_yaw == want and absf(angle_difference(rotation.y, want)) > 0.05:
		await get_tree().process_frame


## Geste in der Höhe kind ("low", "hip", "high"); at_contact wird beim Zugreifen aufgerufen. Endet im Idle.
func gesture(kind: String, at_contact := Callable()) -> void:
	if Game.fast or not Player3D.GESTURES.has(kind):
		return
	var a: String = Player3D.GESTURES[kind]
	_anim.play(a, 0.25)
	await get_tree().create_timer(_anim.get_animation(a).length * CONTACT).timeout
	if at_contact.is_valid():
		at_contact.call()
	while is_inside_tree() and _anim.is_playing() and _anim.current_animation == a:
		await get_tree().process_frame
	_anim.play(IDLE, 0.4)


## Kälteanzug: gibt es in 3D noch nicht
func set_suit(on: bool) -> void:
	suit = on


## Nur in gemalten Räumen nötig (Player3D)
func update_scale() -> void:
	pass


func head_screen_pos() -> Vector2:
	return room.camera.to_screen(position + Vector3(0, HEIGHT + 0.1, 0))


## Platzhalter für Lippensynchronisation: zufällige Mundformen beim Sprechen
func _update_mouth(dt: float) -> void:
	if not talking:
		_mouth.uv1_offset.x = 0.0
		return
	_mouth_next -= dt
	if _mouth_next <= 0.0:
		_mouth.uv1_offset.x = float(randi() % MOUTH_FRAMES) / MOUTH_FRAMES
		_mouth_next = randf_range(0.07, 0.14)
