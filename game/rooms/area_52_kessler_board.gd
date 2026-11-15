extends Room
## Area 52: Tafel „Tage ohne Kessler-Ereignis: 1.204“ im Leitstand (Nahansicht ohne Martin), das Gegenstück zur Tafel
## „Unfallfrei“ am Werkstor der ABC GmbH. Ebene zero für Teil 3. Klick führt zurück.


func _init() -> void:
	asset_dir = "area_52_kessler_board"
	show_player = false


func build() -> void:
	hotspot("back", "Zurück", "none")
	hotspot("counter", "Zählwerk", "none")
	set_verbs({"back": "go"})


func refresh() -> void:
	layers["zero"].visible = Game.flag("kessler_zero")


func on_enter(_from: String) -> void:
	if not Game.flag("kessler_board_seen"):
		Game.set_flag("kessler_board_seen")
		await say("„Tage ohne Kessler-Ereignis: 1.204.“")
		await say("Kessler. Das bin doch ich.")


func look(hid: String) -> void:
	match hid:
		"counter":
			await say("Ein Zählwerk mit Klappziffern. Wie am Werkstor der ABC GmbH.")
		"back":
			await go("area_52_control_room")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"counter":
			await refuse("Das lasse ich lieber, wie es ist.")
		"back":
			await go("area_52_control_room")
		_:
			await super(hid)
