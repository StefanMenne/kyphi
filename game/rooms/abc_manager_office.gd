extends Room3D
## ABC GmbH: Brenners Büro (concept/abc_gmbh.md, „Brenners Büro“), erst nach der Rettung. Links die gepolsterte Tür zum Lohnbüro
## und das Foto (Nahansicht), hinten der Fels mit dem Grubenbild, davor Brenner an seinem Schreibtisch, rechts Garderobe und
## Ledersofa. Brenner gibt die Bürgschaft und lässt Siebert die Unfallanzeige schreiben.
## Maße wie in kyphi-assets/rooms3d/abc_manager_office/scene.py.

const BRENNER := "res://assets/characters/brenner3d/brenner_office.glb"
## Brenners Füße (x, z)
const BRENNER_AT := Vector3(0.0, 0, 1.20)
const DESK := AABB(Vector3(-1.08, 0, 1.35), Vector3(2.16, 0.8, 0.9))
## Nahansicht des Fotos: Kamera, Blickpunkt
const PHOTO_VIEW := [Vector3(-2.44, 1.56, 1.45), Vector3(-3.0, 1.56, 1.45)]

var brenner: Npc3D


func build() -> void:
	camera_box = AABB(Vector3(-2.8, 0.25, 0.45), Vector3(5.6, 2.2, 4.95))
	camera.max_dist = 3.6
	camera.solids = [DESK]
	floor_poly = PackedVector2Array([Vector2(-2.7, 0.8), Vector2(-1.4, 0.8), Vector2(-1.4, 2.6), Vector2(1.4, 2.6), Vector2(1.4, 1.4),
		Vector2(2.1, 1.4), Vector2(2.1, 2.0), Vector2(1.75, 2.2), Vector2(1.75, 4.7), Vector2(-2.7, 4.7)])
	doors = {"door": -80.0}
	entries = {
		"": [Vector3(-1.5, 0, 3.4), 150.0, ""],
		"abc_payroll_office": [Vector3(-2.55, 0, 2.62), 90.0, "door"],
	}
	# Vor dem Schreibtisch steht Martin seitlich, sonst verdeckt er Brenner
	walks = {"door": Vector2(-2.65, 2.62), "photo": Vector2(-2.35, 1.45), "mine_map": Vector2(-0.95, 2.7), "phone": Vector2(-0.8, 2.65),
		"samples": Vector2(0.1, 2.65), "coat_rack": Vector2(2.0, 1.5), "sofa": Vector2(1.7, 3.0), "brenner": Vector2(-0.85, 2.75)}
	_env.ambient_light_color = Color(1.0, 0.86, 0.68)
	martin_light(Vector3(-65, 10, 0), 0.5, Color(1.0, 0.86, 0.66))
	martin_light(Vector3(-20, 170, 0), 0.25, Color(1.0, 0.80, 0.56))
	martin_lamp(Vector3(0.75, 1.0, 1.75), 0.4, 1.8, Color(1.0, 0.80, 0.50))
	brenner = add_npc3d("brenner", BRENNER, BRENNER_AT, 0.0)
	brenner.set_sitting(true)
	hotspot("door", "Tür zum Lohnbüro", "hip")
	hotspot("photo", "Foto", "none")
	hotspot("mine_map", "Grubenbild", "none")
	hotspot("phone", "Telefon")
	hotspot("samples", "Gesteinsproben")
	hotspot("coat_rack", "Garderobe")
	hotspot("sofa", "Ledersofa")
	hotspot("brenner", "Brenner", "none")
	set_verbs({"door": "go", "brenner": "talk"})
	add_parts("coat_rack", ["work_jacket"])
	add_parts("sofa", ["blanket"])


func is_active(hid: String) -> bool:
	if in_close_up():
		return hid == "photo"
	return super(hid)


func on_enter(_from: String) -> void:
	if not Game.flag("manager_office_seen"):
		Game.set_flag("manager_office_seen")
		await Game.say("brenner", "Kessler. Kommen Sie rein. Setzen Sie sich, wenn Sie wollen. Ich bleibe lieber sitzen.")


func look(hid: String) -> void:
	match hid:
		"door":
			await say("Die gepolsterte Tür zum Lohnbüro.")
		"photo":
			if in_close_up():
				await say("Hollmann, zwanzig Jahre alt. Er lacht. So habe ich ihn mir nie vorgestellt.")
			else:
				await look_photo()
		"mine_map":
			await say("Ein Grubenbild. Stollen in alle Richtungen, wie ein Spinnennetz. Stollen 7 ist rot schraffiert.")
		"phone":
			await say("Ein schwarzes Telefon mit Wählscheibe.")
		"samples":
			await say("Gesteinsproben. Andere Leute stellen sich Familienfotos auf den Schreibtisch.")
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
			await go("abc_payroll_office", hid)
		"brenner":
			await talk_brenner()
		"photo":
			if in_close_up():
				await say("Das Foto bleibt an der Wand. Es gehört Brenner.")
			else:
				await look_photo()
		"samples":
			await say("Die lasse ich liegen.")
		"phone":
			await say("Wen sollte ich anrufen?")
		"sofa":
			await say("Wenn ich mich jetzt hinsetze, stehe ich nicht mehr auf.")
		"coat_rack":
			await say("Den Helm hat er sich verdient. Nicht ich.")
		"mine_map":
			await say("Das hängt hier gut.")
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


## Nahansicht: Martin geht erst hin
func look_photo() -> void:
	var player: Martin3D = Game.main.player
	if not await player.walk_to(find_hotspot("photo")["walk"]):
		return
	await player.face(_things["photo"]["center"])
	enter_close_up(Transform3D(Basis.IDENTITY, PHOTO_VIEW[0]).looking_at(PHOTO_VIEW[1]))
	await say("Zwei junge Männer in Arbeitsuniform, an einem Fluss. Der linke ist Brenner.")
	await say("Der rechte … ist Hollmann.")
	if not Game.flag("photo_told"):
		Game.set_flag("photo_told")
		await Game.say("brenner", "Das sind Hollmann und ich bei den Pionieren. Wir haben Brücken und Bunker gebaut. Danach haben wir uns aus den Augen verloren.")
		await Game.say("brenner", "Vor gut zwei Jahren rief er mich an. Wie man eine Stahltür unsichtbar in eine Altbauwand setzt, wollte er wissen.")
		await say("Im Museum. Hinter dem Altarraum.")
		await Game.say("brenner", "Mehr hat er nicht gesagt. Und ich habe nicht gefragt. Das war ein Fehler, oder?")


func talk_brenner() -> void:
	if not Game.flag("brenner_thanked"):
		Game.set_flag("brenner_thanked")
		await Game.main.flush_gesture()
		await Game.say("brenner", "Ich habe ein paar Dinge zu erledigen, und die erste sind Sie.")
		Game.main.sounds.take()
		Game.add_item("guarantee")
		await Game.say("brenner", "Eine Bürgschaft. Wer immer Sie fragt, wer Sie sind: Ich war mit Ihnen unter Tage.")
		await say("Danke. Das kann ich vermutlich gut gebrauchen.")
		Game.set_flag("report_ordered")
		Game.set_flag("board_zero")
		await Game.say("brenner", "Und die Unfallanzeige schreibt Siebert. Sie als Retter, Mirko als Zeuge. Holen Sie sich einen Durchschlag.")
		await Game.say("brenner", "Siebert! Und stellen Sie die Tafel draußen auf null. Es war ein Unfall.")
	while true:
		var opts := ["Wie geht es Mirko?", "Wer hat die Zünder in die Firste gebohrt?"]
		if not Game.flag("photo_told"):
			opts.append("Wer ist auf dem Foto?")
		opts.append_array(["Wofür steht eigentlich ABC?", "Erholen Sie sich."])
		var c: String = opts[await Game.choose(opts)]
		if c == "Erholen Sie sich.":
			await say(c)
			await Game.say("brenner", "Das machen wir später. Erst kommt die Arbeit.")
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
