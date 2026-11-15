extends Room
## Area 52: die Vorladung am Schwarzen Brett des Gästehauses (Vollbild ohne Martin). Den Text setzt das Spiel als
## Notiz. Klick führt zurück.

const TEXT := "Novize 666 wird gehört in Sachen:\n\nAbsturz des Novizen 412 (Antarktis, am 9.)\nund Einsturz Stollen 7 (ABC GmbH, am 21.).\n\nAnhörung im Saal bei erstem Licht nach Ihrer Ankunft.\nZimmer 6 ist gerichtet.\n\n– Die Revision, Dr. Voss"


func _init() -> void:
	asset_dir = "area_52_summons"
	show_player = false


func build() -> void:
	hotspot("back", "Zurück", "none")
	hotspot("sheet", "Vorladung", "none")
	set_verbs({"back": "go"})


func on_enter(_from: String) -> void:
	await read()


func read() -> void:
	await Game.note(TEXT)
	if not Game.flag("summons_read"):
		Game.set_flag("summons_read")
		await say("Eine Vorladung. Für mich.")
		await say("Niemand hält mich hier für einen Fremden. Man hält mich für den Saboteur.")


func look(hid: String) -> void:
	match hid:
		"sheet":
			await read()
		"back":
			await go("area_52_guest_house")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"sheet":
			await refuse("Die bleibt hängen. Sie ist ja für alle gedacht.")
		"back":
			await go("area_52_guest_house")
		_:
			await super(hid)
