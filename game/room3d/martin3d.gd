class_name Martin3D
extends Node3D
## Martin: gehen, drehen, Gesten, Mund, Schatten; in Metern. Modell aus dem Repo kyphi-3d. Frühere Fassungen liegen in
## den Git-Tags martin2d (Sprites) und painted_rooms (Player3D in gemalten Räumen).

const GLB := preload("res://assets/characters/martin3d/martin.glb")
## Kälteanzug: gleiches Skelett, Teile Martin_Suit, Martin_Suit_Tape (Gewebeband), Martin_Suit_Head (ohne Material)
const SUIT := "res://assets/characters/martin3d/suit.glb"
const INFO := "res://assets/characters/martin3d/martin.json"
const HEIGHT := 1.8
const IDLE := "Idle_Subtle"
const WALK := "Walk"
## Geste je Höhe; "heavy": eine Last mit beiden Händen vom Boden heben
const GESTURES := {"low": PickSmall.NAME, "heavy": "Pick_Up", "hip": "Interact", "high": "PickUp_Table"}
const TURN_SPEED := 10.0
## Anteil des Laufzyklus, bei dem der Körper auf der Treppe über der Stufenmitte ist, wenn der linke Fuß mitten auf
## ihr steht (gemessen: die Fußmitte liegt bei 0.22 rund 5 cm vor dem Körper)
const LEFT_STANCE := 0.29
## Abwärts setzt der Fuß um so viele Stufentiefen weiter vorn auf, sonst streift die Ferse die Kante hinter ihr
const DOWN_AHEAD := 0.12
## Gehtempo als Vielfaches der Laufanimation (0,78 m/s): normal und zügig (Doppelklick). Die Schritte werden mit schneller.
const NORMAL := 1.35
const HURRY := 2.2
## Zeitpunkt des Zugreifens, Anteil der Geste
const CONTACT := 0.45

var room: Room3D
var suit := false
var talking := false
var hand := BoneAttachment3D.new()
var _left_hand := BoneAttachment3D.new()

var _speed: float
var _skel: Skeleton3D
var _body: MeshInstance3D
var _suit := {}
var _anim: AnimationPlayer
var _legs: FootIK
var _mouth: Mouth3D
var _want_yaw := 0.0
## restliche Wegpunkte (x, z)
var _path := PackedVector2Array()
var _walking := false
var _hurry := false
var _token := 0


func _init() -> void:
	_speed = walk_speed()
	var body := GLB.instantiate()
	add_child(body)
	for mi: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		FigureParts.matte(mi)
	_body = body.find_child("Martin", true, false)
	_mouth = Mouth3D.new(body.find_child("Martin_Mouth", true, false))
	_skel = body.find_children("*", "Skeleton3D", true, false)[0]
	_skel.add_child(hand)
	hand.bone_name = "DEF-hand.R"
	_skel.add_child(_left_hand)
	_left_hand.bone_name = "DEF-hand.L"
	_anim = body.find_child("AnimationPlayer", true, false)
	PickSmall.add_to(_anim)
	for a in [IDLE, WALK]:
		_anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	_anim.play(IDLE)
	var step := func(p: Vector2) -> float: return room.ground_step(p) if room else 0.0
	var slope := func(p: Vector2) -> float: return room.ground_slope(p) if room else 0.0
	_legs = FootIK.new(step, slope)
	_skel.add_child(_legs)
	_legs.landed.connect(func(): if _walking: Game.main.sounds.step(room.id))
	add_child(SoftShadow.new(_skel, step, func(p: Vector2) -> Vector3: return room.ground_normal(p) if room else Vector3.UP))


## Haltung über den Animationen (HandRest, LimbIK)
func attach_modifier(m: SkeletonModifier3D) -> void:
	if m is LimbIK:
		m.grip = _anim.get_animation(LimbIK.GRIP)
	_skel.add_child(m)


## Setzt Füße und Hände an die Leiter, bis leave_ladder(). Martin steht dafür an climb.start().
func mount_ladder(climb: LadderClimb) -> void:
	climb.setup(self)
	_legs.active = false
	attach_modifier(climb)


func leave_ladder(climb: LadderClimb) -> void:
	climb.queue_free()
	_legs.active = true


## Tempo der Laufanimation (m/s)
static func walk_speed() -> float:
	return JSON.parse_string(FileAccess.get_file_as_string(INFO))[WALK]["speed"]


func _process(dt: float) -> void:
	if _walking:
		var way := _path[0] - Vector2(position.x, position.z)
		_want_yaw = atan2(way.x, way.y)
		# erst drehen, dann gehen
		var k := clampf(cos(angle_difference(rotation.y, _want_yaw)), 0.0, 1.0)
		_climb(way.normalized(), dt)
		_place(Vector2(position.x, position.z).move_toward(_path[0], _speed * _legs.stride * _anim.speed_scale * k * dt))
		if Vector2(position.x, position.z).distance_to(_path[0]) <= 0.01:
			_path.remove_at(0)
			_walking = not _path.is_empty()
	else:
		_anim.speed_scale = 1.0
		_legs.tempo = 1.0
		_legs.stride = move_toward(_legs.stride, 1.0, dt)
	rotation.y = lerp_angle(rotation.y, _want_yaw, 1.0 - exp(-TURN_SPEED * dt))
	_mouth.update(dt, talking)


## Geht zu p, mit hurry zügig, mit exact auch knapp neben die Lauffläche (Room3D.stand); false, wenn ein neuer Weg oder stop() diesen abgelöst hat
func walk_to(p: Vector3, hurry := false, exact := false) -> bool:
	_token += 1
	_hurry = hurry
	var my := _token
	var goal := p if exact else room.floor_point(p)
	if Game.fast:
		position = goal
		await get_tree().process_frame
		return my == _token
	if position.distance_to(goal) > 0.01:
		_path = room.way(Vector2(position.x, position.z), Vector2(goal.x, goal.z))
		if not _walking:
			_anim.play(WALK, 0.2)
		_walking = true
	while _walking and my == _token:
		await get_tree().process_frame
	if my != _token:
		return false
	_anim.play(IDLE, 0.3)
	return true


## Auf der Treppe: ein Schritt je Stufe, und das Tempo so nachregeln, dass die Füße mitten auf den Stufen landen
func _climb(dir: Vector2, dt: float) -> void:
	var here := Vector2(position.x, position.z)
	var s := room.steps(here)
	var rate := (room.steps(here + dir * 0.02) - s) / 0.02    # Stufen je Meter Weg, abwärts negativ
	var stride := 1.0
	var tempo := HURRY if _hurry else NORMAL
	if not is_nan(rate) and absf(rate) > 0.5:
		var cycle := _speed * _anim.get_animation(WALK).length
		stride = minf(1.0, 2.0 / (absf(rate) * cycle))
		if stride < 1.0 and _anim.current_animation == WALK:
			var phase := _anim.current_animation_position / _anim.current_animation_length
			var off := (s - 0.5) * signf(rate) - 2.0 * (phase - LEFT_STANCE)
			if rate < 0.0:
				off -= DOWN_AHEAD
			off -= roundf(off)
			# zu weit gegenüber der Animation: Schritte etwas kürzer, sonst länger
			stride *= 1.0 - clampf(off * 1.2, -0.25, 0.25)
			tempo *= 1.1
	_legs.stride = lerpf(_legs.stride, stride, 1.0 - exp(-10.0 * _anim.speed_scale * dt))
	_anim.speed_scale = lerpf(_anim.speed_scale, tempo, 1.0 - exp(-10.0 * dt))
	_legs.tempo = _anim.speed_scale


func _place(p: Vector2) -> void:
	position = Vector3(p.x, room.ground(p), p.y)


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


## Geste kind (GESTURES); at_contact wird beim Zugreifen aufgerufen. Endet im Idle.
func gesture(kind: String, at_contact := Callable()) -> void:
	if Game.fast or not GESTURES.has(kind):
		return
	var a: String = GESTURES[kind]
	_anim.play(a, 0.25)
	await get_tree().create_timer(_anim.get_animation(a).length * CONTACT).timeout
	if at_contact.is_valid():
		at_contact.call()
	while is_inside_tree() and _anim.is_playing() and _anim.current_animation == a:
		await get_tree().process_frame
	_anim.play(IDLE, 0.4)


## Bricht die Geste ab, wenn niemand hinsieht (Bild dunkel)
func end_gesture() -> void:
	_anim.play(IDLE)


## Hand, mit der er bei der Geste zugreift
func grabbing_hand(kind: String) -> BoneAttachment3D:
	return hand if kind in ["low", "heavy"] else _left_hand


## Spielt eine Bewegung aus martin.glb, mit seconds so lange in Schleife. Endet im Idle.
func act(a: String, seconds := 0.0) -> void:
	if Game.fast:
		return
	var anim := _anim.get_animation(a)
	anim.loop_mode = Animation.LOOP_LINEAR if seconds > 0.0 else Animation.LOOP_NONE
	_anim.play(a, 0.3)
	await get_tree().create_timer(seconds if seconds > 0.0 else anim.length).timeout
	if _anim.current_animation in [a, ""]:
		_anim.play(IDLE, 0.4)


## Kälteanzug an oder aus; mit Gewebeband, sobald er abgebunden ist. Der Körper darunter ist ausgeblendet.
func set_suit(on: bool) -> void:
	suit = on
	if on and _suit.is_empty():
		_load_suit()
	_body.visible = not on
	for part: String in _suit:
		_suit[part].visible = on and (part != "Martin_Suit_Tape" or Game.flag("suit_taped"))


func _load_suit() -> void:
	var glb := (load(SUIT) as PackedScene).instantiate()
	_suit = FigureParts.attach(_skel, glb)
	glb.free()
	for part: String in _suit:
		var mi: MeshInstance3D = _suit[part]
		if part == "Martin_Suit_Head":
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.set_surface_override_material(0, _body.get_surface_override_material(0))
		else:
			FigureParts.matte(mi)


func head_screen_pos() -> Vector2:
	return room.camera.to_screen(position + Vector3(0, HEIGHT + 0.1, 0))
