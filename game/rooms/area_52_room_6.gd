extends Room
## Area 52: Zimmer 6 im Gästehaus (concept/area_52.md, „Zimmer 6“, „Der Köder“, „Die Nacht“). Ein Bildschirm: Tür
## links, Bett, Fenster mit dem Leuchtturm, Tisch, Schrank, der Rauchmelder mitten an der Decke (ein Mikrofon der
## Revision). Mit dem Diktiergerät legt Martin den Köder; im Bett beginnt die Nacht, sobald alles vorbereitet ist.


func _init() -> void:
	asset_dir = "area_52_room_6"


func build() -> void:
	tint = Color(1.0, 0.99, 0.97)
	hotspot("door", "Tür", "none")
	hotspot("bed", "Bett")
	hotspot("window", "Fenster")
	hotspot("table", "Tisch")
	hotspot("wardrobe", "Schrank")
	hotspot("detector", "Rauchmelder", "high")
	set_verbs({"door": "go"})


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
			Game.set_flag("detector_seen")
			await say("Ein Rauchmelder. Der hat ein Loch zu viel.")
			await say("Das ist kein Melder. Das ist ein Mikrofon.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"door":
			await go("area_52_guest_house")
		"bed":
			await use_bed()
		"wardrobe":
			await refuse("Ich habe nichts zum Aufhängen.")
		"table", "window":
			await refuse("Das bringt mir nichts.")
		"detector":
			await refuse("Den lasse ich in Ruhe. Er soll ruhig zuhören.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match item:
		"masking_tape":
			if hid == "detector":
				await refuse("Diesmal nicht. Wenn der verstummt, steht in zwei Minuten jemand in der Tür.")
				return
		"dictaphone":
			await dictate()
			return
	await super(hid, item)


func use_bed() -> void:
	if Game.flag("a52_night_done"):
		await refuse("Geschlafen habe ich. Mehr oder weniger.")
		return
	var missing := A52.missing_for_night()
	if missing != "":
		await refuse(missing)
		return
	await A52.night()


## Der Köder: Restaurierungsnotizen ins Diktiergerät, laut genug für den Melder
func dictate() -> void:
	if not Game.flag("dictaphone_powered"):
		await refuse("Die Batterien sind leer.")
		return
	if Game.flag("bait_set"):
		await refuse("Das habe ich schon diktiert. Einmal reicht, sonst klingt es nach Absicht.")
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
	if not Game.flag("detector_seen"):
		await say("Notiz. Eisenbett, Anfang des Jahrhunderts. Rost an den Füßen.")
		await say("Wer soll mir hier eigentlich zuhören?")
		return
	Game.set_flag("bait_set")
	await say("Notiz. 412 hat einen sechsten Zünder versteckt. Vogelwarte, Nistkasten 12. Hole ihn morgen vor der Anhörung.")
	await narrate("[Am Rauchmelder blinkt das rote Licht. Einmal.]")
	await say("Jetzt hat es jemand gehört. Hoffentlich der Richtige.")
