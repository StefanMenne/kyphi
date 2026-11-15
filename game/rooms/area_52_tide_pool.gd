extends Room
## Area 52: Gezeitentümpel in der Bucht (Nahansicht von oben, ohne Martin). Fünf Gruppen: Napfschnecken,
## Miesmuscheln, Strandschnecken, Kreiselschnecken und die Purpurschnecken (dicke helle Schale mit Knoten,
## Mündung orangerot). Ohne Schalenscherbe weiß Martin nicht, welche; mit der Pinzette nimmt er die richtige.


func _init() -> void:
	asset_dir = "area_52_tide_pool"
	show_player = false


func build() -> void:
	hotspot("back", "Zurück", "none")
	hotspot("pool", "Gezeitentümpel", "none")
	hotspot("limpets", "Napfschnecken", "none")
	hotspot("mussels", "Miesmuscheln", "none")
	hotspot("periwinkles", "Strandschnecken", "none")
	hotspot("top_shells", "Kreiselschnecken", "none")
	hotspot("murex", "Schnecken mit Knotenschale", "none")
	set_verbs({"back": "go"})


func display_name(hs: Dictionary) -> String:
	if hs["id"] == "murex" and Game.flag("shard_known"):
		return "Purpurschnecken"
	return hs["name"]


func on_enter(_from: String) -> void:
	if not Game.flag("tide_pool_seen"):
		Game.set_flag("tide_pool_seen")
		await say("Dutzende Schnecken und Muscheln. Ich weiß nicht, welche.")


func look(hid: String) -> void:
	match hid:
		"back":
			await go("area_52_bay")
		"pool":
			await say("Klares Wasser, Tang, und alles, was eine Schale hat.")
		"limpets":
			await say("Napfschnecken. Flach wie Hütchen.")
		"mussels":
			await say("Miesmuscheln.")
		"periwinkles":
			await say("Strandschnecken. Klein, rund, dunkel.")
		"top_shells":
			await say("Kreiselschnecken, gestreift.")
		"murex":
			if Game.flag("shard_known"):
				await say("Dicke Schale, Knotenreihen, die Mündung innen orangerot. Die färbt.")
			else:
				await say("Größere Schnecken mit Knoten auf der Schale.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"back":
			await go("area_52_bay")
		"pool", "limpets", "mussels", "periwinkles", "top_shells":
			if not Game.flag("shard_known"):
				await refuse("Ich weiß nicht, welche.")
			else:
				await refuse("Die färbt nicht. Ich brauche die mit den Knoten.")
		"murex":
			if not Game.flag("shard_known"):
				await refuse("Ich weiß nicht, welche.")
			else:
				await refuse("Mit bloßer Hand? Kontamination. Nein. Und die hier färbt.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	if item == "shell_shard":
		await Game.main.flush_gesture()
		Game.set_flag("shard_known")
		await say("Dicke Schale, Knotenreihen, die Mündung innen orangerot. Die da.")
		await say("Der Hügel ist der Abfall der antiken Färber. Also liegt dort genau die Art, die färbt.")
		return
	if item == "tweezers":
		if not Game.flag("shard_known"):
			await refuse("Ich weiß nicht, welche.")
		elif hid != "murex":
			await refuse("Die färbt nicht. Ich brauche die mit den Knoten.")
		elif Game.has("sea_snail"):
			await refuse("Eine reicht mir.")
		else:
			await Game.main.flush_gesture()
			Game.add_item("sea_snail")
			await say("Mit der Pinzette. Sie riecht nach Knoblauch.")
		return
	if item == "sea_snail":
		await Game.main.flush_gesture()
		Game.remove_item("sea_snail")
		await say("Zurück in den Tümpel.")
		return
	await super(hid, item)
