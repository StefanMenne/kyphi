extends Room
## Innenerde: Blick durch das Fenster der Zeitkammer (concept/inner_earth.md, „Zeitkammer“). Vollbild ohne
## Martin: das Foucault-Pendel über dem Zifferblatt und die Anzeige „Tageslänge +00:00:47“. Ein Klick irgendwohin
## führt zurück auf die Plattform der Scheibenhalle. Hinein kommt Martin erst mit der purpurnen Karte (Teil 3).


func _init() -> void:
	asset_dir = "inner_earth_time_chamber"
	show_player = false


func build() -> void:
	hotspot("back", "Zurück", "none")
	set_verbs({"back": "go"})


func on_enter(_from: String) -> void:
	if not Game.flag("time_chamber_seen"):
		Game.set_flag("time_chamber_seen")
		await say("Ein Foucault-Pendel. Es zeigt, wie sich die Erde unter ihm dreht.")
		await say("„Tageslänge plus siebenundvierzig Sekunden.“ Plus? Seit wann werden Tage länger?")


func look(hid: String) -> void:
	if hid == "back":
		await go("inner_earth_disc_hall")
	else:
		await super(hid)


func use(hid: String) -> void:
	if hid == "back":
		await go("inner_earth_disc_hall")
	else:
		await super(hid)
