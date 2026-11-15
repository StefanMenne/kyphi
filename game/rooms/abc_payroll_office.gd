extends Room
## ABC GmbH: Lohnbüro (concept/abc_gmbh.md, „Lohnbüro“). Tür zum Werkstor links, Schwarzes Brett mit der
## Beitragsliste und der einzelne Aushang, Sieberts Schreibtisch (Vordergrund vor Siebert), Regal mit Ordnern,
## rechts die gepolsterte Tür „Betriebsleitung“ (erst nach der Rettung offen).

var siebert: Npc


func _init() -> void:
	asset_dir = "abc_payroll_office"


func build() -> void:
	tint = Color(1.0, 0.95, 0.88)
	siebert = add_npc("siebert")
	layers["desk"].visible = true
	hotspot("door", "Tür zum Werkstor", "none")
	hotspot("board", "Beitragsliste")
	hotspot("notice", "Aushang")
	hotspot("binders", "Ordner")
	hotspot("typewriter", "Schreibmaschine")
	hotspot("siebert", "Siebert", "none")
	hotspot("manager_door", "Gepolsterte Tür „Betriebsleitung“", "none")
	hotspot("plant", "Gummibaum")
	set_verbs({"door": "go", "manager_door": "go", "siebert": "talk"})


func refresh() -> void:
	var hs = find_hotspot("siebert")
	hs["area"] = Rect2(siebert.position, Vector2(siebert.texture.get_width(), 120))


func on_enter(_from: String) -> void:
	if not Game.flag("payroll_seen"):
		Game.set_flag("payroll_seen")
		await Game.say("siebert", "Sie sind nicht auf meiner Liste.")
		await say("Ich bin auch nicht auf Ihrer Lohnliste.")
		await Game.say("siebert", "Dann sind Sie mir ein Rätsel. Siebert, Lohnbuchhaltung. Was wollen Sie?")


func look(hid: String) -> void:
	match hid:
		"door":
			await say("Die Tür zum Werkstor.")
		"board":
			await Game.note("Beitragsliste\n\n…\n663 – bezahlt\n664 – bezahlt\n665 – bezahlt\n666 – Rückstand 26 Monate\n667 – bezahlt\n…")
			await say("666. Das ist die Nummer auf meiner Karte.")
			if not Game.flag("dues_gag"):
				Game.set_flag("dues_gag")
				await Game.say("siebert", "Sie sind 666? Dann schulden Sie sechsundzwanzig Monatsbeiträge.")
				await say("Ich habe die Karte gefunden.")
				await Game.say("siebert", "Wer die Karte hat, hat die Beiträge. So steht es in der Satzung.")
		"notice":
			await Game.note("Rundschreiben der Zentrale\n\nVerschüttetsein: Arbeitszeit oder Bereitschaft?\nDie Klärung ist eingeleitet.")
			await say("Für Brenner und Mirko hoffe ich auf Arbeitszeit.")
		"binders":
			await say("Ordner, nach Jahren. Der älteste ist von 1974.")
		"typewriter":
			await say("Eine Schreibmaschine. Sie ist warm.")
		"siebert":
			await say("Herr Siebert. Ärmelschoner, Brille, Bleistift. Der Mann ist eine Buchhaltung.")
		"manager_door":
			if Abc.rescued():
				await say("Die Tür zur Betriebsleitung. Brenner ist wieder da.")
			else:
				await say("Die Betriebsleitung. Gepolstert, damit keiner hört, was drinnen gesagt wird.")
		"plant":
			await say("Ein Gummibaum. Unter Tage. Er sieht besser aus als ich.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"door":
			await go("abc_station")
		"manager_door":
			if Abc.rescued():
				await go("abc_manager_office")
			else:
				await refuse("Abgeschlossen. Der Betriebsleiter ist nicht da.")
				if not Game.flag("manager_door_gag"):
					Game.set_flag("manager_door_gag")
					await Game.say("siebert", "Herr Brenner ist zur Zeit unter Tage. Ich notiere gern einen Termin.")
		"siebert":
			await talk_siebert()
		"board", "notice":
			await refuse("Das bleibt hängen.")
		"binders":
			await refuse("Die sind Sieberts Heiligtum.")
		"typewriter":
			await refuse("Lieber nicht. Siebert sieht zu.")
		"plant":
			await refuse("Der hat es schwer genug.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["siebert", "material_slip"]:
			await Game.say("siebert", "Ausgestellt ist er. Fehlt die Unterschrift des Betriebsleiters.")
		["siebert", "material_slip_signed"]:
			await Game.say("siebert", "Ordnungsgemäß. Den geben Sie Kowalke, nicht mir.")
		["siebert", "id_card"], ["siebert", "id_card_black"]:
			await Game.say("siebert", "666. Sechsundzwanzig Monate Rückstand. Barzahlung ist auch möglich.")
		["siebert", _]:
			await Game.say("siebert", "Das kann ich nicht verbuchen.")
		_:
			await super(hid, item)


func talk_siebert() -> void:
	while true:
		var opts := []
		if Game.flag("need_hose") and not Game.flag("slip_issued"):
			opts.append("Ich brauche einen Materialschein.")
		if Game.flag("report_ordered") and not Game.flag("report_given"):
			opts.append("Herr Brenner sagt, Sie schreiben eine Unfallanzeige.")
		if not Abc.rescued():
			opts.append("Was ist mit Brenner und Mirko?")
		opts.append_array(["Wofür steht eigentlich ABC?", "Auf Wiedersehen."])
		var c: String = opts[await Game.choose(opts)]
		if c == "Auf Wiedersehen.":
			return
		await say(c)
		match c:
			"Ich brauche einen Materialschein.":
				await Game.say("siebert", "Wofür?")
				await say("Für einen Hydraulikschlauch. Für Brenner. Unten.")
				await Game.main.flush_gesture()
				Game.set_flag("slip_issued")
				Game.add_item("material_slip")
				await Game.say("siebert", "Bitte sehr. Unterschrift Betriebsleiter. Vorschrift ist Vorschrift.")
				await say("Der Betriebsleiter liegt 58 Meter unter uns.")
				await Game.say("siebert", "Dann wird er da unten ja wohl einen Stift haben.")
			"Herr Brenner sagt, Sie schreiben eine Unfallanzeige.":
				await Game.main.flush_gesture()
				Game.set_flag("report_given")
				Game.add_item("accident_report")
				await Game.say("siebert", "Schon geschrieben. Die erste seit 4.012 Tagen. Sie als Retter, Herr Mirko als Zeuge.")
				await Game.say("siebert", "Ein Durchschlag für Sie. Für die Ablage.")
			"Was ist mit Brenner und Mirko?":
				await Game.say("siebert", "Offiziell ist das kein Unfall, sondern ein Ereignis. Die Zentrale prüft noch, ob Verschüttetsein Arbeitszeit ist.")
				await Game.say("siebert", "Bis dahin stempelt Kowalke für die beiden. Damit die Liste stimmt.")
			"Wofür steht eigentlich ABC?":
				await Game.say("siebert", "Das steht in der Gründungsurkunde.")
				await say("Und wo ist die?")
				await Game.say("siebert", "Im Archiv. Das Archiv war in Stollen 7.")
