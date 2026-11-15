extends Room
## ABC GmbH: Materiallager (concept/abc_gmbh.md, „Materiallager“). Tür zur Werkstatt links, davor das Regal
## „Kleinteile“ mit der Kiste Sicherungen; die rechten zwei Drittel sind das Gitter mit Vorhängeschloss, dahinter
## Schlauchregal, Fass „HFC“ und die Palette Streusalz. Martin kommt nie hinter das Gitter; Schlauch (hose_taken)
## und Salz (salt_taken) holt Kowalke.


func _init() -> void:
	asset_dir = "abc_store"


func build() -> void:
	tint = Color(0.96, 0.96, 0.94)
	hotspot("door", "Tür zur Werkstatt", "none")
	hotspot("shelf", "Regal „Kleinteile“")
	hotspot("fuses", "Kiste mit Sicherungen")
	hotspot("grille", "Gitter")
	hotspot("padlock", "Vorhängeschloss")
	hotspot("hoses", "Schlauchregal")
	hotspot("barrel", "Fass „HFC“")
	hotspot("pallet", "Palette")
	set_verbs({"door": "go", "fuses": "take"})


func refresh() -> void:
	layers["hose_taken"].visible = Game.flag("hose_fetched")
	layers["salt_taken"].visible = Abc.rig() != "stuck"


func look(hid: String) -> void:
	match hid:
		"door":
			await say("Die Tür zur Werkstatt.")
		"shelf":
			await say("Kleinteile. Schrauben, Dübel, Kabelbinder, alles beschriftet.")
		"fuses":
			if Game.flag("fuse_measured"):
				await say("Sicherungen in allen Größen. Auch zehn mal achtunddreißig.")
			else:
				await say("Eine Kiste voller Sicherungen. Lauter verschiedene Größen.")
		"grille":
			await say("Ein Drahtgitter bis unter die Decke. Dahinter lagert das Wertvolle.")
		"padlock":
			await say("Ein Vorhängeschloss. Den Schlüssel hat bestimmt Kowalke.")
		"hoses":
			if Game.flag("hose_fetched"):
				await say("Ein Haken ist leer. Der Schlauch ist auf dem Weg nach unten.")
			else:
				await say("Hydraulikschläuche, aufgerollt. Neu nur gegen Materialschein, nehme ich an.")
		"barrel":
			Game.set_flag("hfc_seen")
			await say("Ein Fass „HFC“. Roter Anhänger: „LEER – Lieferung KW 47“.")
			if Game.flag("need_hose"):
				await say("Das ist die Flüssigkeit, die unten ausgelaufen ist.")
		"pallet":
			if Abc.rig() != "stuck":
				await say("Streusalz. Zwei Säcke fehlen. Die sind jetzt im Spültank.")
			else:
				await say("„Winterdienst – Streusalz“. Eine ganze Palette. Im Berg schneit es selten.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"door":
			await go("abc_workshop")
		"fuses":
			if Game.has("fuse") or Game.flag("gate_fuse_in"):
				await refuse("Eine Sicherung reicht mir.")
			elif not Game.flag("fuse_measured"):
				await refuse("Ich weiß nicht, welche. Ich müsste das Maß kennen.")
			else:
				await take("fuse", "Zehn mal achtunddreißig. Die passt in die Schleuse der Antarktis.")
		"shelf":
			await refuse("Kleinteile brauche ich gerade keine.")
		"grille", "padlock":
			await refuse("Abgeschlossen. Da komme ich nicht ran.")
		"hoses":
			await refuse("Dafür brauche ich einen Materialschein. Und jemanden mit Schlüssel.")
		"barrel":
			await refuse("Leer. Und hinter dem Gitter.")
		"pallet":
			await refuse("Da komme ich nicht ran.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["grille", "material_slip_signed"], ["padlock", "material_slip_signed"], ["hoses", "material_slip_signed"]:
			await refuse("Den Schein muss ich Kowalke geben. Er hat den Schlüssel.")
		["grille", "material_slip"], ["padlock", "material_slip"], ["hoses", "material_slip"]:
			await refuse("Ohne Unterschrift ist der Schein nichts wert. Und den Schlüssel hat Kowalke.")
		["fuses", "caliper"]:
			await refuse("Ich weiß nicht, welche Größe ich suche. Messen muss ich die Sicherung, die fehlt.")
		_:
			await super(hid, item)
