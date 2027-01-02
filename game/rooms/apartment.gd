extends Room3D
## Martins Wohnung unter dem Dach: Prolog, Diktiergerät, Fernbedienung (Batterien: ItemLogic), Nacht und Abhören der Aufnahme.
## Maße wie in kyphi-assets/rooms3d/apartment/scene.py.

## Leuchtdiode des Anrufbeantworters: Lage auf dem Gerät (m), Blinken bis zum Abhören der Nachricht (s je Wechsel)
const LED := Vector3(0.078, 0.050, -0.030)
const BLINK := 0.5
## Kamera beim Abhören der Nachricht: Ort und Blickpunkt (m), Fahrzeit (s)
const PHONE_VIEW := [Vector3(-1.52, 1.2, 1.0), Vector3(-1.64, 0.84, 0.47)]
const PHONE_TIME := 1.1
## Näher kommt die Kamera Martin auf der Fahrt nicht, ohne dass er ausgeblendet wird (m, waagerecht)
const PHONE_CLEAR := 0.7
## Pegel der Geräusche auf der nächtlichen Aufnahme und ihres Rauschens (dB); die Stimmen sind auf dem Band sehr leise
const TAPE_DB := -16.0
const TAPE_ROOM_DB := -28.0

var _led := MeshInstance3D.new()
## Nachricht im Prolog noch nicht abgehört
var _new_message := false
## Kamera ist am Telefon oder auf dem Weg dorthin oder zurück
var _phone_shot := false


func build() -> void:
	# frei zwischen Schreibtisch, Regal, Sofa, Schrank und Arbeitstisch; links nur, soweit Martin unter die Schräge passt
	floor_poly = PackedVector2Array([
		Vector2(-1.2, 1.05), Vector2(0.4, 1.05), Vector2(0.4, 0.4), Vector2(2.85, 0.4), Vector2(2.85, 1.3), Vector2(2.3, 1.3),
		Vector2(2.3, 3.2), Vector2(2.45, 3.6), Vector2(2.45, 5.25), Vector2(-1.5, 5.25), Vector2(-1.5, 3.15), Vector2(-2.3, 3.15),
		Vector2(-2.3, 1.85), Vector2(-1.2, 1.85)])
	camera_box = AABB(Vector3(-3.1, 0.25, 0.3), Vector3(6.1, 2.6, 5.15))
	# Dachschrägen, 15 cm Abstand für die Balken
	camera.slopes = [Plane(Vector3(-1, 1, 0).normalized(), Vector3(-1.1, 2.9, 0)), Plane(Vector3(1.1, 1.3, 0).normalized(), Vector3(1.9, 2.9, 0))]
	camera.min_pitch = -20.0
	camera.view(20.0, 10.0, 3.0)
	doors = {"door": -80.0}
	entries = {
		"": [Vector3(0.75, 0, 2.2), -125.0, ""],
		# mit Abstand zur Tür, damit der nächste Klick nicht gleich wieder hinausführt
		"lobby": [Vector3(1.2, 0, 1.9), -30.0, "door"],
	}
	walks = {"door": Vector2(1.6, 0.5), "bookshelf": Vector2(-2.3, 2.4), "poster": Vector2(-1.7, 3.15),
		"remote": Vector2(-1.45, 4.35)}
	# graues Tageslicht aus dem Dachfenster, dazu Streulicht; Schein der Schreibtisch- und der Stehlampe
	martin_light(Vector3(-35, -75, 0), 0.55, Color(0.88, 0.94, 1.0))
	martin_light(Vector3(-50, 25, 0), 0.3, Color(1.0, 0.96, 0.9))
	martin_lamp(Vector3(-1.75, 1.2, 0.4), 0.8, 1.8, Color(1.0, 0.78, 0.5))
	martin_lamp(Vector3(-1.72, 1.4, 6.0), 0.6, 2.2, Color(1.0, 0.78, 0.5))
	_add_led()

	hotspot("window", "Fenster")
	hotspot("bookshelf", "Bücherregal")
	hotspot("bookshelf2", "Bücherregal")
	hotspot("poster", "Filmplakat")
	hotspot("poster2", "Filmplakat")
	hotspot("plant", "Zimmerpflanze")
	hotspot("sofa", "Sofa")
	hotspot("tv", "Fernseher")
	hotspot("desk", "Schreibtisch")
	hotspot("answering_machine", "Anrufbeantworter")
	hotspot("laptop", "Laptop")
	hotspot("dictaphone", "Diktiergerät")
	hotspot("remote", "Fernbedienung")
	hotspot("door", "Wohnungstür", "hip")
	add_parts("desk", ["desk_papers"])
	add_parts("door", ["door_frame"])
	for hid in ["bookshelf", "bookshelf2"]:
		add_niche(hid)
	set_verbs({"door": "go", "dictaphone": "take", "remote": "take"})


func refresh() -> void:
	show_thing("dictaphone", not Game.flag("took_dictaphone"))
	show_thing("remote", _remote_here())


## In älteren Spielständen kamen die Batterien direkt vom Sofa ins Inventar, ohne die Fernbedienung
func _remote_here() -> bool:
	return not Game.flag("took_remote") and not Game.flag("took_batteries")


func _add_led() -> void:
	var ball := SphereMesh.new()
	ball.radius = 0.009
	ball.height = 0.018
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(1.0, 0.12, 0.06)
	ball.material = m
	_led.mesh = ball
	_led.position = LED
	_node("answering_machine").add_child(_led)


func _process(dt: float) -> void:
	super(dt)
	if _phone_shot:
		var d: Vector3 = camera.global_position - Game.main.player.position
		Game.main.player.visible = Vector2(d.x, d.z).length() > PHONE_CLEAR
	_led.visible = _new_message and fmod(Time.get_ticks_msec() / 1000.0, 2.0 * BLINK) < BLINK


func on_enter(_from: String) -> void:
	if not Game.flag("intro_done"):
		Game.set_flag("intro_done")
		_new_message = true
		Game.main.ui.show_hint("Linksklick: gehen, Aktionsmenü  ·  Rechtsklick: ansehen  ·  Pfeiltasten: umsehen  ·  Gegenstand benutzen, dann auf etwas anderes klicken: kombinieren")
		await Game.wait(0.8)
		await message(true)
		await say("Dreck. An meinem Altar. Das sehe ich mir an.")
	elif Game.flag("dictaphone_hidden") and not Game.flag("night_done"):
		Game.set_flag("night_done")
		await Game.main.night_cut()
		await say("Mal sehen, ob das Diktiergerät etwas gehört hat.")


## Nachricht von Frau Ackermann; die Kamera zeigt dabei das Telefon, damit klar ist, woher die Stimme kommt
func message(announce := false) -> void:
	var back := camera.global_transform
	camera.target = null      # folgt Martin so lange nicht
	_phone_shot = true
	await _move_camera(Transform3D(Basis.IDENTITY, PHONE_VIEW[0]).looking_at(PHONE_VIEW[1]))
	if announce:
		await narrate("[Der Anrufbeantworter blinkt. Eine neue Nachricht.]")
	Game.main.sounds.event("answering")
	await Game.wait(1.6)
	await Game.say("ackermann", "Herr Kessler, Ackermann hier. Im Altarraum … da ist Dreck. Auf Ihrem Altar. Asche oder so was. Ich hab nichts angefasst. Kommen Sie bitte. Ordnung muss sein.", "ackermann/answering_machine_phone")
	_new_message = false
	await _move_camera(back)
	_phone_shot = false
	Game.main.player.show()
	camera.target = Game.main.player


func _move_camera(to: Transform3D) -> void:
	if Game.fast:
		return
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(camera, "global_transform", to, PHONE_TIME)
	await t.finished


func look(hid: String) -> void:
	match hid:
		"window":
			await say("Ein grauer Morgen. Passt zum Altar.")
		"bookshelf", "bookshelf2":
			await say("Fachliteratur. Ägyptische Steinmetzkunst, Schellack, Pigmente. Spannender als jeder Krimi.")
		"poster", "poster2":
			await say("Billige Abenteuerromantik. Ich mag es trotzdem.")
		"plant":
			await say("Sie lebt. Das ist mehr, als man von meinen anderen Projekten sagen kann.")
		"sofa":
			await say("Mein Sofa. Die Fernbedienung liegt darauf." if _remote_here() else "Keine Zeit. Der Altar wartet.")
		"tv":
			await say("Fernsehen wird ohnehin überschätzt.", "martin/tv_overrated")
		"desk":
			await say("Mein Schreibtisch, mit Laptop und Anrufbeantworter.")
		"answering_machine":
			await say("Der Anrufbeantworter. Eine Nachricht von Frau Ackermann.")
		"laptop":
			await say("Mein Laptop. Darauf höre ich sonst meine Restaurierungsnotizen ab.")
		"dictaphone":
			await say("Mein Diktiergerät, für Restaurierungsnotizen.")
		"remote":
			await say("Die Fernbedienung. Da stecken zwei AA-Batterien drin.")
		"door":
			await say("Die Wohnungstür. Von hier geht es direkt in die Lobby des Museums.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"answering_machine":
			await Game.main.flush_gesture()
			await message()
		"laptop":
			await laptop()
		"dictaphone":
			await take("dictaphone")
			if Game.flag("dictaphone_powered"):
				return
			await say("Die Batterien sind leer.")
		"remote":
			await take("remote")
			await say("Fernsehen wird ohnehin überschätzt.", "martin/tv_overrated")
		"door":
			await go("lobby", "door")
		"sofa":
			await say("Keine Zeit. Der Altar wartet.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	if hid == "laptop" and item == "dictaphone":
		await laptop()
	else:
		await super(hid, item)


func laptop() -> void:
	if Game.flag("recording_heard"):
		await say("Ich habe die Aufnahme oft genug gehört. Hollmanns Kiste steht im Depot.")
	elif Game.flag("dictaphone_retrieved") and Game.has("dictaphone"):
		await Game.main.flush_gesture()
		await recording()
	else:
		await say("Mein Laptop. Darauf höre ich sonst meine Restaurierungsnotizen ab.")


## Kapitel 3: Die Aufnahme.
func recording() -> void:
	Game.set_flag("recording_heard")
	var room_tone := _play_tape("night_room", TAPE_ROOM_DB)
	await _tape("night_arrive", "[Aufnahme, 3:02 Uhr. Eine Tür – dumpf, wie Holz. Schritte, mehrere Personen.]")
	await Game.say("cult1", "Der Melder ist frei.", "cult1/detector_free_recorder")
	await Game.say("cult2", "… Jemand war hier.", "cult2/someone_was_here_recorder")
	await Game.say("cult1", "Dann heute ohne Räucherwerk. Nur das Gebet. Und lasst ihn so. Wenn er morgen wieder zu ist, weiß er, dass wir es wissen.", "cult1/only_prayer_recorder")
	await _tape("night_prayer", "[Ein leises, gleichmäßiges Gebet auf Altägyptisch, alle zusammen. Martin versteht nur einzelne Wörter.]")
	await _tape("night_leave", "[Schritte entfernen sich.]")
	await Game.say("elder", "… Hollmanns Kiste steht immer noch unten im Depot. Im Frühjahr ist Inventur. Holt sie raus, bevor der Neue sie findet.", "elder/hollmanns_box_recorder")
	await _tape("night_close", "[Eine Tür fällt zu.]")
	room_tone.queue_free()
	await say("Der Neue. … Das bin ich.", "martin/the_new_one")
	await say("Frau Ackermann hat den Depotschlüssel.")


## Geräusch der Aufnahme mit Untertitel, bis es zu Ende ist; ein Klick überspringt
func _tape(sound: String, text: String) -> void:
	if Game.fast:
		await narrate(text)
		return
	var p := _play_tape(sound, TAPE_DB)
	Game.main.ui.show_line(text, Color.WHITE, Game.main.room.speaker_anchor(""))
	await Game.main.ui.until_or_skip(p.finished)
	Game.main.ui.hide_line()
	p.queue_free()


func _play_tape(sound: String, db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.volume_db = db
	add_child(p)
	if not Game.fast:
		p.stream = load("res://assets/sounds/%s.ogg" % sound)
		p.stream.loop = sound == "night_room"
		p.play()
	return p
