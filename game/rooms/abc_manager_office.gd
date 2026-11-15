extends Room
## ABC GmbH: Brenners Büro (concept/abc_gmbh.md, „Brenners Büro“), erst nach der Rettung. Gepolsterte Tür zum
## Lohnbüro links, Foto an der Wand (Nahansicht abc_photo), Grubenbild hinter dem Schreibtisch (Vordergrund vor Brenner), Garderobe mit
## weißem Helm, Ledersofa. Brenner gibt die Bürgschaft und lässt Siebert die Unfallanzeige schreiben.

var brenner: Npc


func _init() -> void:
	asset_dir = "abc_manager_office"


func build() -> void:
	tint = Color(0.95, 0.9, 0.82)
	brenner = add_npc("brenner", [], "brenner_office")
	layers["desk"].visible = true
	hotspot("door", "Tür zum Lohnbüro", "none")
	hotspot("photo", "Foto")
	hotspot("mine_map", "Grubenbild")
	hotspot("phone", "Telefon")
	hotspot("coat_rack", "Garderobe")
	hotspot("sofa", "Ledersofa")
	hotspot("brenner", "Brenner", "none")
	set_verbs({"door": "go", "brenner": "talk"})


func refresh() -> void:
	var hs = find_hotspot("brenner")
	hs["area"] = Rect2(brenner.position, Vector2(brenner.texture.get_width(), 130))


func on_enter(_from: String) -> void:
	if not Game.flag("manager_office_seen"):
		Game.set_flag("manager_office_seen")
		await Game.say("brenner", "Kessler. Kommen Sie rein. Setzen Sie sich, wenn Sie wollen. Ich bleibe lieber sitzen.")


func look(hid: String) -> void:
	match hid:
		"door":
			await say("Die gepolsterte Tür zum Lohnbüro.")
		"photo":
			await look_photo()
		"mine_map":
			await say("Ein Grubenbild. Stollen in alle Richtungen, wie ein Spinnennetz. Stollen 7 ist rot schraffiert.")
		"phone":
			await say("Ein schwarzes Telefon mit Wählscheibe.")
		"coat_rack":
			await say("Ein weißer Helm und eine Warnjacke. Weiß tragen die Steiger.")
		"sofa":
			await say("Ein Ledersofa. Darauf hat Brenner wohl öfter übernachtet als zu Hause.")
		"brenner":
			await say("Brenner. Der Arm in der Schlinge, frisches Hemd, und schon wieder im Dienst.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"door":
			await go("abc_payroll_office")
		"brenner":
			await talk_brenner()
		"photo":
			await look_photo()
		"phone":
			await refuse("Wen sollte ich anrufen?")
		"sofa":
			await refuse("Wenn ich mich jetzt hinsetze, stehe ich nicht mehr auf.")
		"coat_rack":
			await refuse("Den Helm hat er sich verdient. Nicht ich.")
		"mine_map":
			await refuse("Das hängt hier gut.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["brenner", "detonator_wire"]:
			await Game.say("brenner", "Stufe 0. Den Momentzünder benutzt bei uns keiner. Schauen Sie ins Sprengstoffbuch, da steht jeder Zünder drin.")
		["brenner", "accident_report"]:
			await Game.say("brenner", "Die erste Unfallanzeige seit elf Jahren. Ich unterschreibe sie gern.")
		["brenner", "guarantee"]:
			await Game.say("brenner", "Behalten Sie die. Die gilt, solange ich lebe. Und das verdanke ich Ihnen.")
		["brenner", _]:
			await Game.say("brenner", "Damit kann ich nichts anfangen.")
		_:
			await super(hid, item)


func look_photo() -> void:
	await go("abc_photo")
	await say("Zwei junge Männer in Arbeitsuniform, an einem Fluss. Der linke ist Brenner.")
	await say("Der rechte … ist Hollmann.")
	if not Game.flag("photo_told"):
		Game.set_flag("photo_told")
		await Game.say("brenner", "Hollmann und ich, bei den Pionieren. Brücken bauen, Bunker bauen. Danach haben wir uns aus den Augen verloren.")
		await Game.say("brenner", "Vor gut zwei Jahren rief er mich an. Wie man eine Stahltür unsichtbar in eine Altbauwand setzt, wollte er wissen.")
		await say("Im Museum. Hinter dem Altarraum.")
		await Game.say("brenner", "Mehr hat er nicht gesagt. Und ich habe nicht gefragt. Das war ein Fehler, oder?")


func talk_brenner() -> void:
	if not Game.flag("brenner_thanked"):
		Game.set_flag("brenner_thanked")
		await Game.main.flush_gesture()
		await Game.say("brenner", "Ich habe ein paar Dinge zu erledigen, und die erste sind Sie.")
		Game.add_item("guarantee")
		await Game.say("brenner", "Eine Bürgschaft. Wer immer Sie fragt, wer Sie sind: Ich war mit Ihnen unter Tage.")
		await say("Danke. Das kann ich vermutlich gut gebrauchen.")
		Game.set_flag("report_ordered")
		Game.set_flag("board_zero")
		await Game.say("brenner", "Und die Unfallanzeige schreibt Siebert. Sie als Retter, Mirko als Zeuge. Holen Sie sich einen Durchschlag.")
		await Game.say("brenner", "Siebert! Und stellen Sie die Tafel draußen auf null. Es war ein Unfall.")
		return
	while true:
		var opts := ["Wie geht es Mirko?", "Wer hat die Zünder in die Firste gebohrt?"]
		if not Game.flag("photo_told"):
			opts.append("Wer ist auf dem Foto?")
		opts.append_array(["Wofür steht eigentlich ABC?", "Erholen Sie sich."])
		var c: String = opts[await Game.choose(opts)]
		if c == "Erholen Sie sich.":
			await say(c)
			await Game.say("brenner", "Später. Erst die Arbeit.")
			return
		await say(c)
		match c:
			"Wie geht es Mirko?":
				await Game.say("brenner", "Gebrochen, aber er behält das Bein. Er will morgen wieder einfahren. Ich habe es ihm verboten.")
			"Wer hat die Zünder in die Firste gebohrt?":
				if Game.flag("ledger_412"):
					await Game.say("brenner", "412? Der kam ab und zu wegen Material. Ein stiller Mensch. Den hätte ich nie im Verdacht gehabt.")
					await Game.say("brenner", "Aber geholt ist nicht gezündet. Wer vor elf Tagen bei Stollen 7 war, steht in keinem Buch.")
				else:
					await Game.say("brenner", "Keiner von meinen Leuten. Wer Zünder holt, steht im Sprengstoffbuch. Schauen Sie nach.")
			"Wer ist auf dem Foto?":
				await look_photo()
			"Wofür steht eigentlich ABC?":
				await Game.say("brenner", "Hat Ihnen Siebert das nicht gesagt?")
				await say("Die Urkunde war in Stollen 7.")
				await Game.say("brenner", "Dann graben wir sie wieder aus. Irgendwann.")
