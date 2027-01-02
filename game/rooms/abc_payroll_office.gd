extends Room3D
## ABC GmbH: Lohnbüro (concept/abc_gmbh.md, „Lohnbüro“). Links die Tür zum Werkstor, das Schwarze Brett mit der Beitragsliste und
## der einzelne Aushang (beide Nahansichten); hinten Sieberts Schalter: Siebert sitzt hinter der Scheibe, tippt und stempelt den
## Materialschein und legt ihn in die Durchreiche. Hinten rechts die gepolsterte Tür „Betriebsleitung“, nach der Rettung offen;
## dann liegt bei Siebert auch die Unfallanzeige (Nahansicht). Sein Stiftehalter ist eine leere Rolle Gewebeband; Martin tauscht
## sie gegen einen leeren Becher (pencils_in_cup).
## Maße wie in kyphi-assets/rooms3d/abc_payroll_office/scene.py.

const SIEBERT := "res://assets/characters/siebert3d/siebert.glb"
const TYPING := preload("res://assets/sounds/typewriter.ogg")
const STAMP := preload("res://assets/sounds/rubber_stamp.ogg")
## Höhe des Podests hinter dem Schalter, Sieberts Füße (x, z)
const STEP := 0.24
const SIEBERT_AT := Vector2(-0.6, 1.45)
const COUNTER := AABB(Vector3(-3.0, 0, 0), Vector3(4.2, 2.75, 2.55))
const GLASS_ALPHA := 0.10
const MANAGER_DOOR_OPEN := -78.0
## Nahansichten: Hotspot -> [Kamera, Blickpunkt]
const VIEWS := {
	"board": [Vector3(-1.72, 1.50, 3.45), Vector3(-3.0, 1.50, 3.45)],
	"notice": [Vector3(-2.42, 1.52, 2.74), Vector3(-3.0, 1.52, 2.74)],
	"tool_report": [Vector3(0.28, 1.40, 1.90), Vector3(0.28, 0.98, 1.72)],
}

var siebert: Npc3D
## Hotspot der offenen Nahansicht
var _near := ""
var _sound := AudioStreamPlayer.new()


func build() -> void:
	camera_box = AABB(Vector3(-2.8, 0.25, 0.3), Vector3(5.6, 2.3, 5.0))
	camera.max_dist = 3.6
	camera.solids = [COUNTER]
	floor_poly = PackedVector2Array([Vector2(-2.7, 2.8), Vector2(1.5, 2.8), Vector2(1.5, 0.5), Vector2(2.3, 0.5), Vector2(2.3, 5.2),
		Vector2(-2.7, 5.2)])
	doors = {"door": -80.0}
	entries = {
		"": [Vector3(-0.4, 0, 3.7), 180.0, ""],
		"abc_station": [Vector3(-2.55, 0, 4.45), 90.0, "door"],
		"abc_manager_office": [Vector3(1.95, 0, 0.95), 0.0, ""],
	}
	# Bei Siebert steht Martin rechts, sonst verdeckt er Schreibmaschine und Schein
	walks = {"door": Vector2(-2.65, 4.45), "board": Vector2(-2.25, 3.55), "notice": Vector2(-2.4, 2.85), "siebert": Vector2(0.35, 2.85),
		"typewriter": Vector2(-0.6, 2.85), "tool_report": Vector2(0.28, 2.85), "pencil_holder": Vector2(-0.3, 2.85), "binders": Vector2(0.7, 2.85),
		"manager_door": Vector2(1.95, 0.6), "plant": Vector2(2.1, 1.9)}
	martin_light(Vector3(-65, 20, 0), 0.5, Color(1.0, 0.92, 0.76))
	martin_light(Vector3(-20, 165, 0), 0.25, Color(1.0, 0.90, 0.74))
	martin_lamp(Vector3(-1.5, 1.35, 1.8), 0.4, 1.6, Color(1.0, 0.80, 0.52))
	siebert = add_npc3d("siebert", SIEBERT, Vector3(SIEBERT_AT.x, STEP, SIEBERT_AT.y), 0.0)
	siebert.set_sitting(true)
	siebert.set_holding(false)
	siebert.parts["Siebert_Stamp"].hide()
	add_child(_sound)
	hotspot("door", "Tür zum Werkstor", "hip")
	hotspot("board", "Beitragsliste", "none")
	hotspot("notice", "Aushang", "none")
	hotspot("binders", "Ordner")
	hotspot("typewriter", "Schreibmaschine")
	hotspot("pencil_holder", "Stiftehalter")
	hotspot("tool_report", "Unfallanzeige", "none")
	hotspot("siebert", "Siebert", "none")
	hotspot("manager_door", "Gepolsterte Tür „Betriebsleitung“", "none")
	hotspot("plant", "Gummibaum")
	set_verbs({"door": "go", "manager_door": "go", "siebert": "talk"})
	add_parts("pencil_holder", ["pencil_cup"])
	var glass := _node("tool_glass").material_override as StandardMaterial3D
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass.albedo_color.a = GLASS_ALPHA
	for part in ["tool_slip", "tool_slip_desk", "tool_slip_stamped", "tool_slip_tray"]:
		show_part(part, false)


func refresh() -> void:
	show_thing("tool_report", Abc.rescued())
	show_part("tool_pencil_holder", not Game.flag("pencils_in_cup"))
	show_part("tool_pencil_cup", Game.flag("pencils_in_cup"))
	_node("manager_door").rotation.y = deg_to_rad(MANAGER_DOOR_OPEN if Abc.rescued() else 0.0)


func is_active(hid: String) -> bool:
	if in_close_up():
		return hid == _near
	return (hid != "tool_report" or Abc.rescued()) and super(hid)


## Nahansicht: Martin geht erst hin
func _look_near(hid: String) -> void:
	if in_close_up():
		return
	var player: Martin3D = Game.main.player
	if not await player.walk_to(find_hotspot(hid)["walk"]):
		return
	await player.face(_things[hid]["center"])
	_near = hid
	enter_close_up(Transform3D(Basis.IDENTITY, VIEWS[hid][0]).looking_at(VIEWS[hid][1]))


## Siebert tippt den Materialschein, stempelt ihn und legt ihn in die Durchreiche
func _write_slip() -> void:
	if Game.fast:
		return
	show_part("tool_slip", true)
	await siebert.set_typing(true)
	_sound.stream = TYPING
	_sound.play()
	await _sound.finished
	await siebert.set_typing(false)
	show_part("tool_slip", false)
	show_part("tool_slip_desk", true)
	siebert.parts["Siebert_Stamp"].show()
	await siebert.set_holding(true, 0.5)
	await siebert.lift_once(0.25, 0.4, func() -> void:
		show_part("tool_slip_desk", false)
		show_part("tool_slip_stamped", true)
		_sound.stream = STAMP
		_sound.play())
	await siebert.set_holding(false, 0.5)
	siebert.parts["Siebert_Stamp"].hide()
	show_part("tool_slip_stamped", false)
	show_part("tool_slip_tray", true)
	await get_tree().create_timer(0.5).timeout


## Siebert stellt die Bleistifte in den Becher und gibt Martin die leere Rolle
func _swap_pencil_holder() -> void:
	await Game.main.flush_gesture()
	Game.remove_item("cup")
	Game.set_flag("pencils_in_cup")
	if Game.fast:
		refresh()
	else:
		await siebert.set_holding(true, 0.5)
		await siebert.lift_once(0.25, 0.4, refresh)
		await siebert.set_holding(false, 0.5)
	await Game.say("siebert", "Behältnis gegen Behältnis. Das kann ich verbuchen.")
	await Game.main.player.gesture("hip", Game.main.sounds.take)
	Game.add_item("tape_core")


func on_enter(_from: String) -> void:
	if not Game.flag("payroll_seen"):
		Game.set_flag("payroll_seen")
		await Game.say("siebert", "Sie sind nicht auf meiner Liste.")
		await say("Ich arbeite hier auch nicht.")
		await Game.say("siebert", "Dann sind Sie mir ein Rätsel. Siebert, Lohnbuchhaltung. Was wollen Sie?")


func look(hid: String) -> void:
	match hid:
		"door":
			await say("Die Tür zum Werkstor.")
		"board":
			await _look_near(hid)
			await say("666. Das ist die Nummer auf meiner Karte.")
			if not Game.flag("dues_gag"):
				Game.set_flag("dues_gag")
				await Game.say("siebert", "Sie sind 666? Dann schulden Sie sechsundzwanzig Monatsbeiträge.")
				await say("Ich habe die Karte gefunden.")
				await Game.say("siebert", "Wer die Karte hat, hat die Beiträge. So steht es in der Satzung.")
		"notice":
			await _look_near(hid)
			if Abc.knows_accident():
				await say("Für Brenner und Mirko hoffe ich auf Arbeitszeit.")
		"binders":
			await say("Ordner, nach Jahren. Der älteste ist von 1974.")
		"tool_report":
			await _look_near(hid)
			await say("Die Unfallanzeige. Am 21., Frühschicht, mit Zünderdrähten in der Firste. Jetzt ist es aktenkundig.")
		"pencil_holder":
			if Game.flag("pencils_in_cup"):
				await say("Ein Becher aus der Werkstatt. Mit Bleistiften drin.")
			else:
				await say("Eine leere Rolle Gewebeband. Mit Bleistiften drin.")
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
			await go("abc_station", hid)
		"manager_door":
			if Abc.rescued():
				await go("abc_manager_office")
			else:
				await say("Abgeschlossen. Der Betriebsleiter ist nicht da.")
				if not Game.flag("manager_door_gag"):
					Game.set_flag("manager_door_gag")
					await Game.say("siebert", "Herr Brenner ist zur Zeit unter Tage. Ich notiere gern einen Termin.")
		"siebert":
			await talk_siebert()
		"board", "notice":
			await say("Das bleibt hängen.")
		"tool_report":
			await say("Das Original bleibt bei Siebert.")
		"binders":
			await say("Die sind Sieberts Heiligtum.")
		"pencil_holder":
			if Game.flag("pencils_in_cup"):
				await say("Die Bleistifte lasse ich ihm.")
			else:
				await Game.say("siebert", "Und wohin mit den Bleistiften?")
		"typewriter":
			await say("Lieber nicht. Siebert sieht zu.")
		"plant":
			await say("Der hat es schwer genug.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["siebert", "material_slip"]:
			await Game.say("siebert", "Ausgestellt ist er. Es fehlt aber noch die Unterschrift des Betriebsleiters.")
		["siebert", "material_slip_signed"]:
			await Game.say("siebert", "Der Schein ist ordnungsgemäß. Geben Sie ihn bitte Kowalke, nicht mir.")
		["siebert", "id_card"], ["siebert", "id_card_black"]:
			await Game.say("siebert", "Sie sind mit sechsundzwanzig Monatsbeiträgen im Rückstand. Barzahlung ist auch möglich.")
		["siebert", "cup"], ["pencil_holder", "cup"] when not Game.flag("pencils_in_cup"):
			await _swap_pencil_holder()
		["siebert", _], ["pencil_holder", _]:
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
		if Abc.knows_accident() and not Abc.rescued():
			opts.append("Was ist mit Brenner und Mirko?")
		opts.append_array(["Wofür steht eigentlich ABC?", "Auf Wiedersehen."])
		var c: String = opts[await Game.choose(opts)]
		await say(c)
		if c == "Auf Wiedersehen.":
			return
		match c:
			"Ich brauche einen Materialschein.":
				await Game.say("siebert", "Wofür?")
				await say("Für einen Hydraulikschlauch. Für Brenner. Unten.")
				await _write_slip()
				await Game.main.player.gesture("hip", func():
					Game.main.sounds.take()
					show_part("tool_slip_tray", false))
				Game.set_flag("slip_issued")
				Game.add_item("material_slip")
				await Game.say("siebert", "Bitte sehr. Der Betriebsleiter muss noch unterschreiben. Vorschrift ist Vorschrift.")
				await say("Der Betriebsleiter liegt 58 Meter unter uns.")
				await Game.say("siebert", "Dann wird er da unten ja wohl einen Stift haben.")
			"Herr Brenner sagt, Sie schreiben eine Unfallanzeige.":
				await Game.main.player.gesture("hip", Game.main.sounds.take)
				Game.set_flag("report_given")
				Game.add_item("accident_report")
				await Game.say("siebert", "Die habe ich schon geschrieben. Es ist die erste seit 4.012 Tagen. Sie stehen als Retter darin und Herr Mirko als Zeuge.")
				await Game.say("siebert", "Hier ist ein Durchschlag für Ihre Ablage.")
			"Was ist mit Brenner und Mirko?":
				await Game.say("siebert", "Offiziell ist das kein Unfall, sondern ein Ereignis. Die Zentrale prüft noch, ob Verschüttetsein Arbeitszeit ist.")
				await Game.say("siebert", "Bis dahin stempelt Kowalke für die beiden. Damit die Liste stimmt.")
			"Wofür steht eigentlich ABC?":
				await Game.say("siebert", "Während des Krieges war die Firma ganz offiziell als „Arbeit, Bohren, Chemie und Elektro GmbH“ gemeldet.")
				await Game.say("siebert", "Das war allen viel zu lang. Deshalb hieß sie immer nur ABC GmbH.")
				await say("Und wo ist das E für Elektro geblieben?")
				await Game.say("siebert", "Das hat man eingespart.")
				await say("Und was macht die Firma heute?")
				await Game.say("siebert", "Offiziell gar nichts, sie hat später Insolvenz angemeldet. Seither arbeiten wir hier inoffiziell für die Kyphi-Sekte.")
				await Game.say("siebert", "Von der Firma ist praktisch nur noch der Name übrig. Die Gründungsurkunde lag im Archiv, und das Archiv war in Stollen 7.")
