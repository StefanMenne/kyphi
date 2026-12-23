extends Room3D
## Bahnhof unter dem Museum (Teil 2): Ankunft mit dem Aufzug aus dem Altarraum, der Zug steht in der Schleuse.
## Durch die offene Zugtür steigt Martin ein, dann schließt das Schott und der Zug fährt ab.
## Der Aufzug fährt zurück in den Altarraum. Maße wie in kyphi-assets/rooms3d/museum_station/scene.py.

const DOOR_X := -1.1
const TRAIN_FLOOR := 0.1
## Weg eines Türblatts des Zugs, eines Aufzugtürblatts und des Schotts
const LEAF := 0.50
const LIFT_LEAF := 0.71
const SHUTTER := 3.2
## Marken im Ton der Abfahrt (s)
const SHUTTER_FROM := 1.25
const SHUTTER_TO := 4.0
const DEPARTURE_END := 7.2
## Spiegelt sich nicht im polierten Boden: er selbst und was unter ihn reicht
const NOT_MIRRORED: Array[String] = ["floor_1", "floor_2", "floor_3", "floor_4", "chamber", "chassis"]

var _mirror: Node3D
var _steam := CPUParticles3D.new()
var _sound := AudioStreamPlayer.new()


func build() -> void:
	var right := PackedVector2Array([Vector2(2.2, -0.85), Vector2(2.2, 0.8), Vector2(5.9, 0.8), Vector2(5.9, 2.6),
		Vector2(2.6, 2.6), Vector2(2.6, 4.6), Vector2(5.6, 4.6), Vector2(5.6, 7.6), Vector2(2.6, 7.6), Vector2(2.6, 9.6),
		Vector2(5.2, 9.6), Vector2(5.2, 12.6)])
	floor_poly = right.duplicate()
	for i in range(right.size() - 1, -1, -1):
		floor_poly.append(Vector2(-right[i].x, right[i].y))
	camera_box = AABB(Vector3(-6.1, 0.25, 0.5), Vector3(12.2, 4.9, 12.5))
	camera.max_dist = 8.0
	camera.min_pitch = -12.0
	camera.view(0.0, 3.0, 5.5)
	for i in 4:
		clear_from_inside("pillar_%d" % (i + 1))
	entries = {
		"": [Vector3(-4.6, 0, 11.2), 90.0, ""],
		"altar_room": [Vector3(-4.6, 0, 11.2), 90.0, ""],
		"train_cabin": [Vector3(DOOR_X, 0, -0.7), 0.0, ""],
	}
	# kaltes Licht von oben, warmer Schein der Reliefs von beiden Seiten
	martin_light(Vector3(-60, 10, 0), 0.35, Color(0.7, 0.82, 1.0))
	for x in [-5.8, 5.8]:
		martin_lamp(Vector3(x, 0.8, 6.1), 1.6, 7.0, Color(1.0, 0.7, 0.4))
	martin_lamp(Vector3(DOOR_X, 1.7, -2.0), 1.2, 4.0, Color(1.0, 0.8, 0.5))
	_setup_mirror()
	_slide(["tool_shutter"], Vector3(0, SHUTTER, 0), 0.0)
	_setup_steam()
	_sound.stream = preload("res://assets/sounds/train_departure.ogg")
	add_child(_sound)

	hotspot("reliefs", "Reliefs")
	hotspot("reliefs2", "Reliefs")
	hotspot("reliefs3", "Reliefs")
	hotspot("elevator", "Aufzug", "none")
	hotspot("side_door", "Panzertor")
	hotspot("train", "Zug in der Schleuse")
	hotspot("train_door", "Offene Zugtür", "none")
	set_verbs({"train_door": "go"})


func ground(p: Vector2) -> float:
	return TRAIN_FLOOR if p.y < -1.2 else 0.0


## Zweites Modell, am Boden gespiegelt; der Boden darüber ist etwas durchsichtig
func _setup_mirror() -> void:
	_mirror = _model.duplicate()
	_mirror.scale.y = -1.0
	add_child(_mirror)
	for mi: MeshInstance3D in _mirror.find_children("*", "MeshInstance3D", true, false):
		if mi.name in NOT_MIRRORED:
			mi.free()
	for i in 4:
		var m := _node("floor_%d" % (i + 1)).material_override as StandardMaterial3D
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color.a = 0.8
		m.render_priority = -1      # vor Martins Schatten


## Verschiebt Teile samt Spiegelbild um by
func _slide(names: Array, by: Vector3, time: float) -> void:
	for n: String in names:
		for model: Node3D in [_model, _mirror]:
			var node := model.find_child(n, true, false) as Node3D
			if time == 0.0:
				node.position += by
			else:
				create_tween().set_trans(Tween.TRANS_SINE).tween_property(node, "position", node.position + by, time)


func _slide_lift(open: bool, time: float) -> void:
	var by := LIFT_LEAF if open else -LIFT_LEAF
	_slide(["lift_1"], Vector3(0, 0, -by), time)
	_slide(["lift_2"], Vector3(0, 0, by), time)


## Dampf, der nach dem Schließen unter dem Schott austritt
func _setup_steam() -> void:
	_steam.position = Vector3(0, 0.1, 0.15)
	_steam.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_steam.emission_box_extents = Vector3(2.5, 0.05, 0.05)
	_steam.amount = 90
	_steam.lifetime = 2.2
	_steam.direction = Vector3(0, 0.25, 1)
	_steam.spread = 25.0
	_steam.gravity = Vector3(0, 0.25, 0)
	_steam.initial_velocity_min = 0.5
	_steam.initial_velocity_max = 1.4
	_steam.damping_min = 0.5
	_steam.damping_max = 0.8
	_steam.scale_amount_min = 0.7
	_steam.scale_amount_max = 1.8
	_steam.emitting = false
	var g := Gradient.new()
	g.offsets = [0.0, 0.15, 1.0]
	g.colors = [Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0)]
	_steam.color_ramp = g
	var puff := QuadMesh.new()
	puff.size = Vector2(0.8, 0.8)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.vertex_color_use_as_albedo = true
	m.albedo_color = Color(0.78, 0.83, 0.9, 0.5)
	m.albedo_texture = SoftShadow._blob_texture()
	puff.material = m
	_steam.mesh = puff
	add_child(_steam)


func place_player(from: String, pos = null) -> void:
	super(from, pos)
	if from == "altar_room":
		_slide_lift(true, 0.0)
		camera.view(38.0, 4.0, 5.5)      # Aufzug links, dahinter die Halle
		camera.snap()


func close_entry_door(from: String) -> void:
	if from == "altar_room":
		_slide_lift(false, 1.2)


func on_enter(from: String) -> void:
	if from == "altar_room" and not Game.flag("station_seen"):
		Game.set_flag("station_seen")
		await say("Ein Bahnhof. Unter dem Museum.")
		await say("Daher kommt also das Rauschen.")


func look(hid: String) -> void:
	match hid:
		"reliefs", "reliefs2", "reliefs3":
			await say("Ägyptische Reliefs, in den Fels gehauen. Sauber gearbeitet, aber höchstens zwanzig Jahre alt.")
		"elevator":
			await say("Der Aufzug zurück nach oben in den Altarraum.")
		"side_door":
			await say("Ein Panzertor, dick wie bei einem Tresor.")
		"train":
			await say("Ein Hochgeschwindigkeitszug, zwei Kilometer unter dem Museum. Den hat bestimmt nicht der Förderverein bezahlt.")
		"train_door":
			await say("Die Tür steht offen. Drinnen brennt Licht.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"elevator":
			if not Game.fast:
				_slide_lift(true, 0.9)
				await Game.wait(1.0)
			await go("altar_room")
		"side_door":
			await refuse("Rührt sich keinen Millimeter.")
		"train":
			await refuse("Der Zug steht in einer Schleuse. Rein komme ich nur durch die offene Tür.")
		"train_door":
			await board()
		_:
			await super(hid)


func board() -> void:
	if not Game.flag("departed"):
		await say("Na dann. Einsteigen, bitte.")
	Game.set_flag("departed")
	Game.set_flag("station", "museum")
	if not Game.fast:
		await _departure()
	await Game.main.change_room("train_cabin", id)


## Martin steigt ein, die Kamera zeigt die ganze Schleuse: Türen zu, Schott herunter, Dampf (passend zum Ton)
func _departure() -> void:
	var player: Martin3D = Game.main.player
	floor_poly = PackedVector2Array([Vector2(DOOR_X - 0.1, 0), Vector2(DOOR_X + 0.1, 0), Vector2(DOOR_X + 0.1, -2.3),
		Vector2(DOOR_X - 0.1, -2.3)])
	await player.walk_to(Vector3(DOOR_X, 0, -2.3))
	var overview := Node3D.new()
	overview.position = Vector3(0, 0, 4.5)
	add_child(overview)
	camera.target = overview
	camera.view(0.0, 1.0, 6.5)
	await Game.wait(0.6)
	_sound.play()
	_slide(["leaf_left"], Vector3(LEAF, 0, 0), 0.7)
	_slide(["leaf_right"], Vector3(-LEAF, 0, 0), 0.7)
	_blink()
	await Game.wait(SHUTTER_FROM)
	player.hide()
	_slide(["tool_shutter"], Vector3(0, -SHUTTER, 0), SHUTTER_TO - SHUTTER_FROM)
	await Game.wait(SHUTTER_TO - SHUTTER_FROM)
	_steam.emitting = true
	await Game.wait(1.6)
	_steam.emitting = false
	await Game.wait(DEPARTURE_END - SHUTTER_TO - 1.6)


func _blink() -> void:
	var m := _node("signals").material_override as StandardMaterial3D
	var t := create_tween().set_loops()
	t.tween_property(m, "albedo_color", Color(0.25, 0.25, 0.25), 0.25)
	t.tween_property(m, "albedo_color", Color.WHITE, 0.25)
