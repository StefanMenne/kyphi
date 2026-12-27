class_name A52
extends RefCounted
## Area 52 (concept/area_52.md): Zustand, den mehrere Räume brauchen, die Nacht und Feddersens Gespräch. Alles in
## Game-Flags:
##
## a52_arrived: erste Ankunft (Seeschwalben fliegen auf)
## trips_seen, logbook_seen: Fahrtenanzeige und Beobachtungsbuch gelesen; revision_unbooked: Posten gefragt
## summons_read: Vorladung gelesen
## medal_opened: Spatel in den Sprung der Medaille (Leinenstreifen); strip_developed: Schrift in der Sonne erschienen
## box12_open: Feddersen hat Kasten 12 geöffnet; tin_marked: Saft auf der Ringdose, Deckel wieder zu; lid_purple:
##   Saft auf den Deckel (Fehlversuch)
## shard_known: mit der Scherbe die richtige Schnecke erkannt
## mic_known: Rauchmelder als Mikrofon erkannt; bait_set: Köder diktiert
## plan_read: Lichtplan gelesen; beacon_placed: Zielbake an der Lichtöffnung
## a52_night_done: die Nacht ist vorbei (Dose weg); hearing: Schritt der Anhörung (0 = keine); hearing_done
## reader_green: Kartenleser am Hangartor hat die purpurne Karte angenommen

const NEST_LINE := "Sechs geholt für V. Fünf gegeben. Der sechste liegt bei der Sturmschwalbe, Kasten 12. Wenn ich falle, war es nicht der Wind. – 412"


static func martin(text: String) -> void:
	await Game.say("martin", text)


static func fed(text: String) -> void:
	await Game.say("feddersen", text)


static func has_card() -> bool:
	return Game.has("id_card_black") or Game.has("purple_card")


static func suspicion() -> bool:
	return Game.has("logbook_copy") or Game.flag("copy_given")


static func voss_here() -> bool:
	return not Game.flag("hearing_done") and int(Game.value("hearing", 0)) == 0


## Was zum Schlafengehen noch fehlt ("" = alles bereit)
static func missing_for_night() -> String:
	if not Game.flag("summons_read"):
		return "Zum Schlafen ist es zu früh. Unten am Schwarzen Brett hängt etwas. Das lese ich vorher."
	if not Game.has("guarantee"):
		return "Morgen darf ich dort nicht einmal den Mund aufmachen."
	if not Game.has("accident_report"):
		return "Morgen wird man fragen, was ich in Stollen 7 wollte. Mir fehlt Sieberts Unfallanzeige."
	if not Game.has("detonator_wire"):
		return "Ohne den Zünderdraht aus Stollen 7 glaubt mir morgen keiner die Sprengung."
	if not (Game.flag("tin_marked") and Game.flag("bait_set")):
		return "Ich habe nichts gegen V. in der Hand. Wenn ich mich jetzt hinlege, wache ich als Saboteur auf."
	if not Game.flag("beacon_placed"):
		return "Bei erstem Licht ist es im Saal kaum heller als jetzt hier."
	return ""


## Die Nacht: Uhr, Gestalt an den Nistkästen, Glocke; dann die Anhörung im Saal
static func night() -> void:
	var main = Game.main
	await main.flush_gesture()
	await martin("Gut. Dann schlafe ich jetzt. Oder versuche es.")
	await main.ui.fade_out(1.0)
	await main.ui.big_text("Nacht auf der Insel.\n1:30 Uhr", 2.2)
	Game.set_flag("a52_night_done")
	# An der Mauer: eine Gestalt öffnet Kasten 12, die Sturmschwalbe fliegt auf, die Dose fliegt über die Klippe
	await main.ui.play_video("res://assets/videos/area_52_night.ogv")
	await main.ui.big_text("Eine Glocke.\nErstes Licht.", 2.2)
	Game.set_flag("hearing", 1)
	main._load_room("area_52_hall", "area_52_room_6")
	await main.ui.fade_in(1.0)
	await main.room.on_enter("area_52_room_6")
	main.room.refresh()
	Game.save_game()


## Gespräch mit Feddersen an der Vogelwarte
static func talk_feddersen() -> void:
	if not Game.flag("feddersen_met"):
		Game.set_flag("feddersen_met")
		await martin("Guten Tag. Kessler.")
		await fed("Feddersen. Vogelwart. Ich war vor denen hier. Die haben die Insel gekauft und mich gleich mit.")
		await fed("Die Karte liegt in der Keksdose. Ich zähle Vögel, keine Kollegien.")
	while true:
		var opts := ["Was machen Sie hier?"]
		if Game.flag("logbook_seen") and not suspicion():
			opts.append("Was scheucht Ihre Seeschwalben auf?")
		if Game.flag("strip_developed") and not Game.flag("box12_open"):
			opts.append("Kannten Sie 412?")
		if Game.flag("box12_open") and not Game.flag("snail_hint"):
			opts.append("Welche Schnecke färbt?")
		opts.append_array(["Warum heißt das hier 52?", "Bis später."])
		var c: String = opts[await Game.choose(opts)]
		if c == "Bis später.":
			return
		await martin(c)
		match c:
			"Was machen Sie hier?":
				await fed("Vögel zählen. Vierzig Jahre, jeden Tag, mit Uhrzeit. Steht alles im Buch.")
				await fed("Und Wäsche zeichnen. Mit Schneckensaft, wie meine Großmutter. Fragen Sie meine Finger.")
			"Was scheucht Ihre Seeschwalben auf?":
				await scare_question()
			"Kannten Sie 412?":
				await fed("Novizen sind Nummern. Ich kenne keine Nummern.")
				await martin("Er hat Ihnen etwas hinterlassen. Auf Leinen, in Schneckensaft.")
				await show_strip()
			"Welche Schnecke färbt?":
				Game.set_flag("snail_hint")
				await fed("Unten in den Tümpeln. Ich melke sie und setze sie zurück. Welche? Die, die stinkt.")
				await fed("Was der Saft berührt, wird in der Sonne purpurn. Und das bleibt es dann, für immer.")
			"Warum heißt das hier 52?":
				await fed("Fragen Sie den Posten. Der hat einen Witz dafür. Einen.")


static func scare_question() -> void:
	await fed("Seit vierzig Jahren fliegt die Kolonie manchmal auf, alle auf einmal. Ich weiß bis heute nicht, warum.")
	await fed("Na? Was meinen Sie?")
	var opts := ["Die Falken.", "Das Licht.", "Der Leuchtturm.", "Der Zug."]
	var c := await Game.choose(opts)
	await martin(opts[c])
	match c:
		0:
			await fed("Die Falken. Hab ich geprüft. Bei Falken fliegt erst eine Ecke auf, dann der Rest. Hier fliegen alle zugleich.")
		1:
			await fed("Das Licht kommt selten. Die Kolonie fliegt dreimal die Woche.")
		2:
			await fed("Der Leuchtturm brennt seit zwanzig Jahren nicht mehr.")
		3:
			await fed("Der Zug. Unter der Felswand. Vierzig Jahre!")
			await fed("… Dann fährt bei Ihnen nachts aber einer, den es nicht gibt. Zweimal.")
			await martin("Können Sie mir die Einträge abschreiben?")
			await fed("Aus dem Buch reiße ich nichts. Abschreiben, ja.")
			await Game.main.flush_gesture()
			Game.add_item("logbook_copy")
			await Game.say("", "[Feddersen schreibt mit einem kurzen Bleistift vier Zeilen auf einen Zettel.]")
			if Game.flag("strip_developed") and Game.flag("summons_read"):
				await martin("Ein Vogelbuch und ein Fetzen Leinen. Damit überführt man keine Revisorin.")


static func show_strip() -> void:
	await Game.main.flush_gesture()
	Game.set_flag("feddersen_met")
	await fed("Zeigen Sie her.")
	await fed("… Das ist Mats' Schrift. Der Junge hat einen Sommer bei mir geholfen. Ich habe ihm das Zeichnen beigebracht.")
	await fed("Kasten 12. Die Sturmschwalbe brütet da. Der Vogel kennt mich. Kommen Sie.")
	await Game.main.ui.fade_out(0.6)
	Game.set_flag("box12_open")
	await Game.wait(0.5)
	await Game.main.ui.fade_in(0.6)
	await Game.say("", "[Feddersen klappt an der Mauer den Deckel von Kasten 12 auf und geht zurück zu seiner Bank.]")
	await fed("Ein Ei und eine Blechdose. Die Dose ist nicht vom Vogel.")
	await martin("V. weiß nicht, dass es den sechsten Zünder gibt. Wenn V. ihn holt, ist er weg, und ich kann nie beweisen, wer ihn geholt hat.")


## Gegenstand an Feddersen geben; true, wenn er etwas damit anfängt
static func give_feddersen(item: String) -> bool:
	match item:
		"linen_strip_written":
			if Game.flag("box12_open"):
				await fed("Den kenne ich schon. Kasten 12 ist offen.")
			else:
				await show_strip()
			return true
		"linen_strip":
			await fed("Ein Lappen. Hängen Sie den in die Sonne, wenn Sie wissen wollen, was drauf ist.")
			return true
		"medal":
			await fed("Eine Novizenmedaille. Die riecht nach Knoblauch. Wie mein Eimer.")
			return true
		"sea_snail":
			await fed("Die richtige. Setzen Sie sie zurück, wenn Sie fertig sind.")
			return true
		"shell_shard":
			await fed("Vom Hügel. Die Alten haben hier Purpur gemacht. Tausende Schnecken für ein Gramm.")
			return true
		"logbook_copy":
			await fed("Meine Schrift. Die gilt mehr als jede Anzeige.")
			return true
	return false
