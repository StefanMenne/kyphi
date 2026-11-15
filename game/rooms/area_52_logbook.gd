extends Room
## Area 52: Feddersens Beobachtungsbuch auf der Bank (Vollbild ohne Martin). Vierzig Jahre Einträge; die Seite mit
## den Störungen der letzten Wochen setzt das Spiel als Notiz. Jeder Zug der Fahrtenanzeige steht hier zur selben
## Minute als Störung, dazu vier Störungen ohne Zug (Nacht zum 9., Nacht zum 21. und der Vormittag danach).

const PAGE := "Störung: Kolonie fliegt auf\n\n 5.   07:20\n 7.   16:45\n 9.   00:40   ?\n 9.   05:10   ?\n12.   09:05\n14.   13:30\n19.   18:10\n21.   01:15   ?\n21.   11:50   ?\n23.   08:50\n27.   11:15\n 2.   14:10\n\nAm Rand: „Ursache? Die Falken sind es nicht.“"


func _init() -> void:
	asset_dir = "area_52_logbook"
	show_player = false


func build() -> void:
	hotspot("back", "Zurück", "none")
	hotspot("book", "Beobachtungsbuch", "none")
	set_verbs({"back": "go"})


func on_enter(_from: String) -> void:
	await read_book()


func read_book() -> void:
	await Game.note(PAGE)
	if not Game.flag("logbook_seen"):
		Game.set_flag("logbook_seen")
		await say("Vierzig Jahre, jeden Tag mit Uhrzeit. Und eine Spalte nur für Störungen.")
	if Game.flag("trips_seen") and not Game.flag("logbook_compared"):
		Game.set_flag("logbook_compared")
		await say("Jeder Zug auf der Anzeige steht hier zur selben Minute. Auch meiner, um 14:10.")
		await say("Und vier Störungen ohne Zug. In der Nacht zum 9. und in der Nacht zum 21.")
		if Game.flag("summons_read"):
			await say("Am 9. ist 412 gestürzt. Am 21. ist Stollen 7 eingebrochen.")


func look(hid: String) -> void:
	match hid:
		"book":
			await read_book()
		"back":
			await go("area_52_bird_station")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"book":
			await refuse("Aus dem Buch reißt Feddersen nichts heraus. Ich auch nicht.")
		"back":
			await go("area_52_bird_station")
		_:
			await super(hid)
