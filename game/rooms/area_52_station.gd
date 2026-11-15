extends Room
## Area 52: Bahnhof im Fels (concept/area_52.md, „Bahnhof im Fels“). Zwei Bildschirme, Martin klein. Links der Zug
## in der Vakuumröhre, in der Mitte der Glaskasten des Postens mit der Fahrtenanzeige darüber (Vollbild
## area_52_trip_board), rechts der Felsbogen ins Freie und die Treppe hinauf zum Klippenweg. Der Posten sieht nur
## auf die Farbe der Karte.

var guard: Npc


func _init() -> void:
	asset_dir = "area_52_station"


func build() -> void:
	tint = Color(0.92, 0.92, 0.95)
	guard = add_npc("guard")
	hotspot("tube", "Vakuumröhre")
	hotspot("train_door", "Offene Zugtür", "none")
	hotspot("board", "Fahrtenanzeige")
	hotspot("booth", "Glaskasten")
	hotspot("guard", "Posten", "none")
	hotspot("arch", "Felsbogen")
	hotspot("stairs", "Treppe nach oben", "none")
	set_verbs({"train_door": "go", "stairs": "go", "guard": "talk"})


func refresh() -> void:
	var hs = find_hotspot("guard")
	hs["area"] = Rect2(guard.position, guard.texture.get_size())


func on_enter(from: String) -> void:
	if not Game.flag("a52_arrived"):
		Game.set_flag("a52_arrived")
		# Schnitt auf den Felsbogen: die Seeschwalben fliegen auf (rechter Bildschirm des Bahnhofs)
		await Game.main.ui.play_video("res://assets/videos/area_52_arrival.ogv")
		Game.main.ui.fade.color.a = 0.0
		await say("Tageslicht. Zum ersten Mal seit dem Museum.")
	elif from == "train_cabin" and Game.flag("hearing_done"):
		await Game.say("guard", "Purpur. Die Revision. Dann stehen Sie ab heute nicht mehr auf meiner Anzeige.")


func look(hid: String) -> void:
	match hid:
		"tube":
			await say("Die Vakuumröhre. Überall dieselbe.")
		"train_door":
			await say("Der Zug wartet.")
		"board":
			await go("area_52_trip_board")
		"booth":
			await say("Ein Glaskasten für den Posten. Ein Stuhl, eine Thermoskanne, keine Zeitung.")
		"guard":
			await say("Der Posten. Er sieht aus, als hätte er heute schon tausend schwarze Karten gesehen.")
		"arch":
			await say("Ein Felsbogen über dem Meer. Wind, Salz und Vögel.")
		"stairs":
			await say("Eine Felstreppe nach oben.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"train_door":
			Game.set_flag("station", "area52")
			await Game.main.flush_gesture()
			await go("train_cabin")
		"tube":
			await refuse("Einsteigen geht nur durch die Tür.")
		"board":
			await go("area_52_trip_board")
		"booth":
			await refuse("Der Kasten gehört dem Posten.")
		"guard":
			await talk_guard()
		"arch":
			await refuse("Da geht es dreißig Meter hinunter. Nein.")
		"stairs":
			if not A52.has_card():
				await Game.main.flush_gesture()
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
			await refuse("Die Anzeige hängt zu hoch.")
		_:
			await super(hid, item)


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
