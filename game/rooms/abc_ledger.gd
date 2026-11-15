extends Room
## ABC GmbH: Sprengstoffbuch an der Kette unter der Ausgabeluke (Nahansicht ohne Martin). Die Einträge setzt das
## Spiel als Text (Notiz). Mit dem Zünderdraht findet Martin den Eintrag „6 Zünder Stufe 0, 412“: Der Novize von der
## Antenne hat sechs Wochen vor dem Einsturz sechs Momentzünder geholt. Ein Klick neben das Buch führt zurück.


func _init() -> void:
	asset_dir = "abc_ledger"
	show_player = false


func build() -> void:
	hotspot("back", "Zurück", "none")
	hotspot("book", "Sprengstoffbuch", "none")
	set_verbs({"back": "go"})


func look(hid: String) -> void:
	match hid:
		"book":
			await Game.note("Ausgabe Sprengmittel – Stollen 5, 6, 7\n\n04.08.  Gelatine-Donarit 25 kg  –  Kowalke\n04.08.  Zünder St. 1–6, 24 St.  –  Kowalke\n18.08.  Sprengschnur 50 m  –  Brenner\n…")
			await say("Ausgaben, Mengen, Unterschriften. Seitenweise.")
			if Game.has("detonator_wire"):
				await say("Wenn ich wüsste, wonach ich suche …")
		"back":
			await go("abc_station")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"book":
			await look("book")
		"back":
			await go("abc_station")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	if hid == "book" and item == "detonator_wire":
		await check_wire()
		return
	await super(hid, item)


## Zünderdraht mit Stufenschild im Buch nachschlagen
func check_wire() -> void:
	await Game.main.flush_gesture()
	await say("Stufe 0. Ein Momentzünder. Mal sehen, wer so etwas geholt hat …")
	await Game.note("02.10.  Zünder St. 0, 6 St.  –  Unterschrift: „412“")
	Game.set_flag("ledger_412")
	await say("412. Der Novize von der Antenne. Sechs Wochen vor dem Einsturz holt er sechs Zünder, die in keinem Sprengplan stehen.")
	await say("Wer sie vor elf Tagen gezündet hat, steht hier nicht.")
	await say("Der Einsturz war kein Ereignis. Er war gesprengt.")
