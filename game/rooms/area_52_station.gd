extends Room3D
## Area 52: Bahnhof im Fels (concept/area_52.md, „Bahnhof im Fels“), eine ägyptische Halle hoch in der Klippe. Links die Schleuse
## zum Zug, hinten der Posten im Glaskasten und darüber die Fahrtenanzeige (Nahansicht), daneben das Tor aufs Meer, rechts
## die Treppe zum Klippenweg. Der Posten sieht nur auf die Farbe der Karte.
## Maße wie in kyphi-assets/rooms3d/area_52_station/scene.py.

const GUARD := "res://assets/characters/guard3d/guard.glb"
const OUTSIDE_SHADER := preload("res://game/room3d/shaders/outside.gdshader")
const BIRDS := preload("res://assets/sounds/terns_rise.ogg")
## Mitte der Zugschleuse in der linken Wand (x, z)
const LOCK := Vector2(-7.5, 6.2)
const FLOORS: Array[String] = ["floor_1", "floor_2", "floor_3", "floor_4", "floor_gate"]
## Teile, die unter den Boden reichen: das Meer und der Austritt vor dem Tor
const OUTSIDE: Array[String] = ["sea", "ledge"]
## Lichtfläche im Treppenschacht: ihr Spiegelbild läge als heller Fleck neben der Treppe
const NO_MIRROR: Array[String] = ["daylight"]
const BOOTH := AABB(Vector3(-2.95, 0, 0.6), Vector3(2.1, 2.7, 1.9))
## Füße des Postens
const GUARD_AT := Vector3(-1.9, 0.08, 1.40)
const GLASS_ALPHA := 0.10
## Mitte der Treppe; so weit geht Martin hinauf, bevor der Raum wechselt
const STAIRS_X := 6.3
const STAIRS_GO := 4.6
const GATE := Vector3(2.2, 0, 0)
const GATE_HALF := 2.05
const GATE_HEIGHT := 4.6
## Nahansicht der Fahrtenanzeige: Kamera, Blickpunkt
const BOARD_VIEW := [Vector3(-2.25, 3.96, 2.75), Vector3(-2.25, 3.96, 0.0)]
## Weiter weg als das Rundumbild (60 m)
const FAR := 90.0

var guard: Npc3D
var _lock := TrainLock.new()
var _stairs := Stairs.new(8.0, 16, 5.5, 7.1)
var _birds := Seabirds.new()


func build() -> void:
	camera_box = AABB(Vector3(-6.8, 0.25, 0.6), Vector3(13.8, 5.0, 11.7))
	camera.max_dist = 9.0
	camera.min_pitch = -16.0
	camera.far = FAR
	camera.solids = [BOOTH]
	camera.view(-6.0, -2.0, 7.0)
	for part in ["pillar_1", "pillar_2"]:
		clear_from_inside(part)
	mirror_in_floor(FLOORS, 0.82, TrainLock.NOT_MIRRORED + OUTSIDE + NO_MIRROR)
	for part in OUTSIDE:
		_split_at_floor(_node(part), false)
	_split_at_floor(_with_mirror("sky")[1], true)
	_lock.setup(self, Vector3(LOCK.x, 0, LOCK.y), 90.0)
	# Halle, hinten bis an das Geländer im Tor, links zwischen den Säulen in die Schleuse, rechts auf die Treppe
	floor_poly = PackedVector2Array([
		Vector2(-2.9, 2.95), Vector2(-0.5, 2.95), Vector2(-0.5, 0.8), Vector2(0.5, 0.8), Vector2(0.5, -1.15), Vector2(3.9, -1.15),
		Vector2(3.9, 0.8), Vector2(4.95, 0.8), Vector2(4.95, 8.6), Vector2(5.8, 8.6), Vector2(5.8, STAIRS_GO), Vector2(6.8, STAIRS_GO),
		Vector2(6.8, 12.2), Vector2(-2.7, 12.2), Vector2(-2.7, 9.0), Vector2(-6.4, 9.0),
		_lock.floor_at(-2.2, 0.8), _lock.floor_at(-2.2, -0.85), _lock.floor_at(2.2, -0.85), _lock.floor_at(2.2, 0.8),
		Vector2(-6.4, 3.4), Vector2(-2.9, 3.4)])
	entries = {
		"": [Vector3(0.8, 0, 7.0), 180.0, ""],
		"train_cabin": [_lock.point(TrainLock.DOOR_X, 0.9), 90.0, ""],
		"area_52_cliff_path": [floor_point(Vector3(STAIRS_X, 0, STAIRS_GO)), 0.0, ""],
	}
	var platform := _lock.floor_at(TrainLock.DOOR_X, 0.5)
	# Am Glaskasten steht Martin seitlich, sonst verdeckt er den Posten
	walks = {"train": platform, "train_door": platform, "stairs": Vector2(STAIRS_X, STAIRS_GO), "booth": Vector2(-0.55, 3.1),
		"guard": Vector2(-0.55, 3.1), "board": Vector2(-1.4, 4.2), "railing": Vector2(2.2, -1.1)}
	# Tageslicht aus dem Tor, warmer Schein aus Zug und Glaskasten
	martin_light(Vector3(-50, 15, 0), 0.45, Color(0.86, 0.90, 1.0))
	martin_light(Vector3(-25, 160, 0), 0.35, Color(1.0, 0.94, 0.84))
	martin_lamp(GATE + Vector3(0, 2.6, -1.0), 2.0, 7.0, Color(0.90, 0.95, 1.0))
	martin_lamp(_lock.point(TrainLock.DOOR_X, -1.6) + Vector3(0, 1.7, 0), 1.3, 4.5, Color(1.0, 0.78, 0.45))
	martin_lamp(GUARD_AT + Vector3(0, 2.2, 0.35), 0.8, 2.2, Color(1.0, 0.84, 0.62))
	guard = add_npc3d("guard", GUARD, GUARD_AT, 0.0)
	guard.set_sitting(true)
	_birds.position = GATE
	add_child(_birds)
	for pane in _with_mirror("tool_glass"):
		var glass := pane.material_override as StandardMaterial3D
		glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		glass.cull_mode = BaseMaterial3D.CULL_DISABLED
		glass.albedo_color.a = GLASS_ALPHA

	hotspot("train", "Zug in der Schleuse", "none")
	hotspot("train_door", "Offene Zugtür", "none")
	hotspot("board", "Fahrtenanzeige", "none")
	hotspot("booth", "Glaskasten")
	hotspot("guard", "Posten", "none")
	hotspot("railing", "Tor aufs Meer", "none")
	hotspot("stairs", "Treppe nach oben", "none")
	add_parts("train_door", ["leaf_left", "leaf_right"])
	add_parts("booth", ["tool_glass"])
	set_verbs({"train": "go", "train_door": "go", "stairs": "go", "guard": "talk"})


## Durch den durchscheinenden Boden darf man nur das Spiegelbild sehen, draußen über dem Geländer nur das Meer
func _split_at_floor(mi: MeshInstance3D, mirrored: bool) -> void:
	var m := ShaderMaterial.new()
	m.shader = OUTSIDE_SHADER
	m.set_shader_parameter("mirrored", mirrored)
	m.set_shader_parameter("gate", Vector3(GATE.x - GATE_HALF, GATE.x + GATE_HALF, GATE_HEIGHT))
	m.set_shader_parameter("albedo", (mi.material_override as StandardMaterial3D).albedo_texture)
	mi.material_override = m


func ground(p: Vector2) -> float:
	return _stairs.ground(p) if _stairs.covers(p) else _lock.ground(p)


func ground_step(p: Vector2) -> float:
	return _stairs.ground_step(p) if _stairs.covers(p) else ground(p)


func ground_slope(p: Vector2) -> float:
	return _stairs.slope(p) if _stairs.covers(p) else ground(p)


func steps(p: Vector2) -> float:
	return _stairs.steps(p) if _stairs.covers(p) else NAN


func is_active(hid: String) -> bool:
	if in_close_up():
		return hid == "board"
	return super(hid)


func place_player(from: String, pos = null) -> void:
	super(from, pos)
	match from:
		"train_cabin":
			camera.view(72.0, -1.0, 5.5)      # zwischen den Säulen hindurch auf die Schleuse
			camera.snap()
		"area_52_cliff_path":
			camera.view(160.0, 12.0, 3.5)     # von oben in die Halle
			camera.snap()


func on_enter(from: String) -> void:
	if not Game.flag("a52_arrived"):
		Game.set_flag("a52_arrived")
		await _show_birds()
		await say("Tageslicht. Zum ersten Mal seit dem Museum.")
	elif from == "train_cabin" and Game.flag("hearing_done"):
		await Game.say("guard", "Purpur. Die Revision. Dann stehen Sie ab heute nicht mehr auf meiner Anzeige.")


## Erste Ankunft: Der Zug scheucht die Seeschwalben auf (daher Feddersens Störungen). Die Kamera schwenkt zum Tor und zurück.
func _show_birds() -> void:
	if Game.fast:
		return
	var aim := camera.aim()
	var gate := Node3D.new()
	gate.position = GATE + Vector3(0, 0.7, 0)
	add_child(gate)
	await Game.wait(0.8)
	camera.target = gate
	camera.view(-4.0, -6.0, 6.0)
	var sound := AudioStreamPlayer.new()
	sound.stream = BIRDS
	add_child(sound)
	await Game.wait(0.6)
	sound.play()
	_birds.rise()
	await Game.wait(6.0)
	camera.target = Game.main.player
	camera.view(aim.x, aim.y, 5.5)
	await Game.wait(0.8)
	gate.queue_free()


func look(hid: String) -> void:
	match hid:
		"train", "train_door":
			await say("Der Zug wartet.")
		"board":
			await look_board()
		"booth":
			await say("Ein Glaskasten für den Posten. Ein Stuhl, eine Thermoskanne, keine Zeitung.")
		"guard":
			await say("Der Posten. Er sieht aus, als hätte er heute schon tausend schwarze Karten gesehen.")
		"railing":
			await say("Ein Tor über dem Meer. Wind, Salz und Vögel.")
		"stairs":
			await say("Eine Felstreppe nach oben.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"train", "train_door":
			Game.set_flag("station", "area52")
			await Game.main.flush_gesture()
			if not Game.fast:
				await _lock.depart()
			await go("train_cabin")
		"board":
			await look_board()
		"booth":
			await say("Der Kasten gehört dem Posten.")
		"guard":
			await talk_guard()
		"railing":
			await say("Da geht es dreißig Meter hinunter. Nein.")
		"stairs":
			if not A52.has_card():
				await Game.say("guard", "Moment. Karte.")
				if Game.has("id_card"):
					await Game.say("guard", "Grau? Hier oben kommt nur Schwarz durch. Fahren Sie wieder.")
				else:
					await Game.say("guard", "Ohne Karte kommt hier keiner durch.")
				return
			if not Game.flag("guard_checked"):
				Game.set_flag("guard_checked")
				await Game.main.flush_gesture()
				await Game.say("guard", "Karte.")
				await Game.say("guard", "Schwarz. Weiter.")
				await Game.say("guard", "… 666? Für Sie hängt was im Gästehaus.")
			await go("area_52_cliff_path")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["guard", "id_card_black"], ["guard", "purple_card"], ["guard", "id_card"]:
			await talk_guard()
		["guard", "guarantee"]:
			await Game.say("guard", "Eine Bürgschaft. Ich lese keine Bürgschaften. Ich sehe auf Farben.")
		["board", _]:
			await say("Die Anzeige hängt zu hoch.")
		_:
			await super(hid, item)


## Nahansicht: Martin geht erst hin. In den Nächten zum 9. und zum 21. steht auf der Anzeige nichts.
func look_board() -> void:
	if not in_close_up():
		var player: Martin3D = Game.main.player
		if not await player.walk_to(find_hotspot("board")["walk"]):
			return
		await player.face(_things["board"]["center"])
		enter_close_up(Transform3D(Basis.IDENTITY, BOARD_VIEW[0]).looking_at(BOARD_VIEW[1]))
	if not Game.flag("trips_seen"):
		Game.set_flag("trips_seen")
		await say("Jede Fahrt mit Uhrzeit und Kartennummer. Die letzte bin ich: 14:10, an 666.")
	if Game.flag("logbook_seen"):
		await say("In den Nächten zum 9. und zum 21. ist kein Zug gefahren. Laut Anzeige.")


func talk_guard() -> void:
	while true:
		var opts := []
		if Game.flag("trips_seen") and not Game.flag("revision_unbooked"):
			opts.append("Fährt nachts manchmal etwas, das nicht auf der Anzeige steht?")
		opts.append_array(["Warum heißt das hier 52?", "Was steht auf der Anzeige?", "Schönen Tag noch."])
		var c: String = opts[await Game.choose(opts)]
		await say(c)
		match c:
			"Schönen Tag noch.":
				await Game.say("guard", "Hm.")
				return
			"Fährt nachts manchmal etwas, das nicht auf der Anzeige steht?":
				Game.set_flag("revision_unbooked")
				await Game.say("guard", "Auf der Anzeige steht alles. Jede Fahrt, jede Kartennummer.")
				await Game.say("guard", "Bis auf die Revision. Die bucht nicht.")
			"Warum heißt das hier 52?":
				await Game.say("guard", "Weil bei 51 alle hinsehen.")
			"Was steht auf der Anzeige?":
				await Game.say("guard", "Alle Fahrten der letzten sechzig Tage. Datum, Uhrzeit, Kartennummer. Ihre auch.")
