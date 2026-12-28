extends Room3D
## Area 52: Zimmer 6 im Gästehaus (concept/area_52.md, „Zimmer 6“, „Der Köder“, „Die Nacht“). Links die Tür zur Stube und das
## Eisenbett, hinten das Fenster mit dem Leuchtturm, davor Tisch und Stuhl, rechts der Schrank, hoch über dem Bett der Rauchmelder
## (ein Mikrofon der Revision). Mit dem Diktiergerät legt Martin den Köder; im Bett beginnt die Nacht, sobald alles vorbereitet ist.
## Maße wie in kyphi-assets/rooms3d/area_52_room_6/scene.py.

const BED := AABB(Vector3(-1.8, 0, 0), Vector3(0.98, 0.85, 2.1))


func build() -> void:
	camera_box = AABB(Vector3(-1.75, 0.25, 0.35), Vector3(3.5, 1.95, 3.7))
	camera.max_dist = 3.0
	camera.solids = [BED]
	floor_poly = PackedVector2Array([Vector2(-1.6, 2.4), Vector2(-0.5, 2.4), Vector2(-0.5, 0.5), Vector2(-0.2, 0.5), Vector2(-0.2, 1.4),
		Vector2(1.05, 1.4), Vector2(1.05, 1.0), Vector2(1.6, 1.0), Vector2(1.6, 3.85), Vector2(-1.6, 3.85)])
	doors = {"door": -80.0}
	entries = {
		"": [Vector3(0.3, 0, 2.9), 180.0, ""],
		"area_52_guest_house": [Vector3(-1.5, 0, 3.10), 90.0, "door"],
	}
	walks = {"door": Vector2(-1.55, 3.10), "bed": Vector2(-0.5, 1.7), "window": Vector2(-0.2, 0.7), "table": Vector2(-0.2, 1.1),
		"wardrobe": Vector2(1.4, 1.0), "detector": Vector2(-0.45, 0.6)}
	_env.ambient_light_color = Color(0.92, 0.95, 1.0)
	martin_light(Vector3(-40, 180, 0), 0.45, Color(0.88, 0.94, 1.0))
	martin_light(Vector3(-40, -10, 0), 0.5, Color(1.0, 0.95, 0.87))
	hotspot("door", "Tür", "hip")
	hotspot("bed", "Bett")
	hotspot("window", "Fenster", "none")
	hotspot("table", "Tisch")
	hotspot("wardrobe", "Schrank")
	hotspot("detector", "Rauchmelder", "high")
	set_verbs({"door": "go"})
	add_parts("table", ["chair"])
	show_part("tool_detector_led", false)


## Am Rauchmelder blinkt das rote Licht, einmal
func _blink() -> void:
	if Game.fast:
		return
	show_part("tool_detector_led", true)
	await get_tree().create_timer(0.6).timeout
	show_part("tool_detector_led", false)


func on_enter(_from: String) -> void:
	if not Game.flag("room_6_seen"):
		Game.set_flag("room_6_seen")
		await say("Zimmer 6. Gerichtet, wie versprochen.")


func look(hid: String) -> void:
	match hid:
		"door":
			await say("Die Tür zur Stube.")
		"bed":
			await say("Ein schmales Eisenbett. Grau, sauber, unbequem.")
		"window":
			await say("Der Leuchtturm. Oben brennt kein Feuer mehr, sondern ein Leitstand.")
		"table":
			await say("Ein Tisch, ein Stuhl. Genug für Notizen.")
		"wardrobe":
			await say("Ein leerer Schrank. Bis auf drei Bügel.")
		"detector":
			Game.set_flag("mic_known")
			await say("Ein Rauchmelder. Der hat ein Loch zu viel.")
			await say("Das ist kein Melder. Das ist ein Mikrofon.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"door":
			await go("area_52_guest_house", hid)
		"bed":
			await use_bed()
		"wardrobe":
			await say("Ich habe nichts zum Aufhängen.")
		"table", "window":
			await say("Das bringt mir nichts.")
		"detector":
			await say("Den lasse ich in Ruhe. Er soll ruhig zuhören.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match item:
		"masking_tape":
			if hid == "detector":
				await say("Diesmal nicht. Wenn der verstummt, steht in zwei Minuten jemand in der Tür.")
				return
		"dictaphone":
			await dictate()
			return
	await super(hid, item)


func use_bed() -> void:
	if Game.flag("a52_night_done"):
		await say("Geschlafen habe ich. Mehr oder weniger.")
		return
	var missing := A52.missing_for_night()
	if missing != "":
		await say(missing)
		return
	await A52.night()


## Der Köder: Restaurierungsnotizen ins Diktiergerät, laut genug für den Melder
func dictate() -> void:
	if not Game.flag("dictaphone_powered"):
		await say("Die Batterien sind leer.")
		return
	if Game.flag("bait_set"):
		await say("Das habe ich schon diktiert. Einmal reicht, sonst klingt es nach Absicht.")
		return
	await Game.main.flush_gesture()
	if not A52.suspicion():
		await say("Notiz. Gästehaus, Zimmer 6. Wandvertäfelung, Leinölfarbe, gut erhalten.")
		await say("Ich wüsste nicht, wem ich hier etwas erzählen sollte.")
		return
	if not Game.flag("tin_marked"):
		await say("Notiz. Kalkputz über blaugrauer Vertäfelung. Nichts Besonderes.")
		await say("Wenn ich das mit Kasten 12 jetzt ausplaudere, ist der Zünder morgen weg, und ich habe nichts.")
		return
	if not Game.flag("mic_known"):
		await say("Notiz. Eisenbett, Anfang des Jahrhunderts. Rost an den Füßen.")
		await say("Wer soll mir hier eigentlich zuhören?")
		return
	Game.set_flag("bait_set")
	await say("Notiz. 412 hat einen sechsten Zünder versteckt. Vogelwarte, Nistkasten 12. Hole ihn morgen früh.")
	_blink()
	await narrate("[Am Rauchmelder blinkt das rote Licht. Einmal.]")
	await say("Jetzt hat es jemand gehört. Hoffentlich der Richtige.")
