extends Room
## ABC GmbH: Tafel „Unfallfrei seit 4.012 Tagen“ über den Türen am Werkstor (Nahansicht ohne Martin). Nach der
## Rettung lässt Brenner sie auf 0 stellen (Ebene zero). Ein Klick führt zurück.


func _init() -> void:
	asset_dir = "abc_safety_board"
	show_player = false


func build() -> void:
	hotspot("counter", "Zählwerk", "none")
	hotspot("back", "Zurück", "none")
	set_verbs({"back": "go"})


func refresh() -> void:
	layers["zero"].visible = Game.flag("board_zero")


func on_enter(_from: String) -> void:
	if Game.flag("board_zero"):
		if not Game.flag("board_zero_seen"):
			Game.set_flag("board_zero_seen")
			await say("Unfallfrei seit null Tagen. Ehrlicher war die Tafel nie.")
	elif not Game.flag("board_seen"):
		Game.set_flag("board_seen")
		await say("„Unfallfrei seit 4.012 Tagen.“ Seit elf Tagen liegen zwei Leute im Berg, und die Tafel zählt weiter.")


func look(hid: String) -> void:
	match hid:
		"counter":
			if Game.flag("board_zero"):
				await say("Null.")
			else:
				await say("4.012. Ein Zählwerk mit Klappziffern. Offiziell war es ja kein Unfall, sondern ein Ereignis.")
		"back":
			await go("abc_station")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"counter":
			if Game.flag("board_zero"):
				await refuse("Die bleibt jetzt so.")
			else:
				await refuse("Die Ziffern zurückdrehen? Das ist nicht meine Aufgabe. Noch nicht.")
		"back":
			await go("abc_station")
		_:
			await super(hid)
