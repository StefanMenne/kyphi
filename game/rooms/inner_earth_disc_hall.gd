extends Room
## Innenerde: Scheibenhalle (concept/inner_earth.md, „Scheibenhalle“). Blick von oben in die Grube mit den
## Scheiben; Martin steht klein auf der Aussichtsplattform oben rechts. Rechts die Stahltür zurück zur
## Wetterschleuse, links die Front der Zeitkammer: großes Fenster (Blick hinein als Vollbild, Raum
## inner_earth_time_chamber) und die Holztür mit purpurnem Kartenleser, die vorerst zu bleibt (Teil 3).


func _init() -> void:
	asset_dir = "inner_earth_disc_hall"
	tint = Color(0.78, 0.84, 0.95)


func build() -> void:
	hotspot("exit_door", "Stahltür", "none")
	hotspot("window", "Fenster", "none")
	hotspot("chamber_door", "Holztür")
	hotspot("card_reader", "Kartenleser")
	hotspot("sigil", "Zeichen")
	hotspot("discs", "Scheiben")
	set_verbs({"exit_door": "go"})


func on_enter(_from: String) -> void:
	if not Game.flag("disc_hall_seen"):
		Game.set_flag("disc_hall_seen")
		await say("Scheiben. Groß wie Häuser. Und sie drehen sich.")


func look(hid: String) -> void:
	match hid:
		"exit_door":
			await say("Die Tür, durch die ich gekommen bin. Dahinter die Schleuse.")
		"window":
			await look_window()
		"chamber_door":
			await say("Eine Holztür. Wer baut in so eine Halle eine Holztür? Jemand mit Sinn für Feierlichkeit.")
		"card_reader":
			await say("Ein Kartenleser. Der Schlitz leuchtet purpur.")
		"sigil":
			await say("Dasselbe Zeichen wie überall hier. Nur mit Licht dahinter.")
		"discs":
			await say("Stahlscheiben auf einer Achse, dicht an dicht. Die Ränder flimmern blau.")
			await say("Ein Kreisel. Ein sehr großer Kreisel.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"exit_door":
			await go("inner_earth_station")
		"window":
			await look_window()
		"chamber_door":
			await refuse("Verschlossen. Ohne Karte rührt sich da nichts.")
		"card_reader":
			await refuse("Er will eine Karte.")
		"discs", "sigil":
			await refuse("Viel zu weit weg. Zum Glück.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["card_reader", "id_card"], ["chamber_door", "id_card"]:
			await refuse("Der Leser blinkt kurz und bleibt purpur. Grau ist hier zu wenig.")
		["card_reader", "id_card_black"], ["chamber_door", "id_card_black"]:
			await refuse("Nichts. Selbst Schwarz reicht hier nicht. Das Licht ist purpur.")
		_:
			await super(hid, item)


## Blick durchs Fenster als Vollbild (ein Klick schließt es)
func look_window() -> void:
	await go("inner_earth_time_chamber")
