extends Room
## Area 52: Saalordnung auf der Steintafel im Saal (Vollbild ohne Martin), die Spielregel des Ortes. Den Text setzt das
## Spiel als Notiz. Klick führt zurück in den Saal.

const RULES := "Saalordnung\n\n1. Gesprochen wird im Licht, die Hand auf dem Stein.\n2. Ein Novize hat keine Stimme, es sei denn, ein Purpurträger leiht ihm seine.\n3. Wer im Licht lügt, verliert Rang und Karte an den, der ihn überführt.\n4. Wer ohne Beweis anklagt, verliert den eigenen Rang."


func _init() -> void:
	asset_dir = "area_52_hall_rules"
	show_player = false


func build() -> void:
	hotspot("back", "Zurück", "none")
	hotspot("slab", "Steintafel", "none")
	set_verbs({"back": "go"})


func on_enter(_from: String) -> void:
	await read()


func read() -> void:
	await Game.note(RULES)
	if not Game.flag("hall_rules_read"):
		Game.set_flag("hall_rules_read")
		await say("Regel drei ist interessant. Regel vier weniger.")


func look(hid: String) -> void:
	match hid:
		"slab":
			await read()
		"back":
			await go("area_52_hall")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"slab":
			await read()
		"back":
			await go("area_52_hall")
		_:
			await super(hid)
