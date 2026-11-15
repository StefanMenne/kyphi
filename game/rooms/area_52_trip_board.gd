extends Room
## Area 52: Fahrtenanzeige am Bahnhof (Vollbild ohne Martin). Die Zeilen setzt das Spiel als Notiz: alle Fahrten der
## letzten 60 Tage, die letzte ist Martins Ankunft. In den Nächten zum 9. und zum 21. steht nichts. Klick führt zurück.

const TRIPS := "Fahrten zur Insel (Auszug)\n\n 5.   07:20   an   311\n 7.   16:45   an   207\n12.   09:05   an   311\n14.   13:30   an   540\n19.   18:10   an   207\n23.   08:50   an   311\n27.   11:15   an   540\n 2.   14:10   an   666"


func _init() -> void:
	asset_dir = "area_52_trip_board"
	show_player = false


func build() -> void:
	hotspot("back", "Zurück", "none")
	hotspot("board", "Fahrtenanzeige", "none")
	set_verbs({"back": "go"})


func on_enter(_from: String) -> void:
	await read_board()


func read_board() -> void:
	await Game.note(TRIPS)
	if not Game.flag("trips_seen"):
		Game.set_flag("trips_seen")
		await say("Jede Fahrt mit Uhrzeit und Kartennummer. Die letzte bin ich: 14:10, an 666.")
	if Game.flag("logbook_seen"):
		await say("In den Nächten zum 9. und zum 21. ist kein Zug gefahren. Laut Anzeige.")


func look(hid: String) -> void:
	match hid:
		"board":
			await read_board()
		"back":
			await go("area_52_station")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"board":
			await read_board()
		"back":
			await go("area_52_station")
		_:
			await super(hid)
