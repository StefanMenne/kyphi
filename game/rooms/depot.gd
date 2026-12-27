extends Room3D
## Keller mit Depot: Lichttaster, Regal D, Hollmanns Kiste mit doppeltem Boden.
## Das Licht brennt nur, solange der Taster gedrückt ist: Geht Martin weg, ist es dunkel. Kreppband hält ihn fest.
## Maße wie in kyphi-assets/rooms3d/depot/scene.py.

## Treppe zum Absatz mit dem Durchgang zur Lobby
const STAIRS_X := 2.65
const STAIRS_FOOT := 5.5
const AMBIENT_LIT := 0.5
const AMBIENT_DARK := 0.16
## so weit darf sich Martin vom Taster entfernen (m), bevor er ihn loslässt
const HOLD_DIST := 0.12
## Flackern der Röhre: s zwischen zwei Aussetzern, Dauer eines Aussetzers
const FLICKER_PAUSE := Vector2(3.0, 9.0)
const FLICKER_TIME := 0.06
## Fuß der Treppe: bis hierher kommt Martin beim Hereinkommen von selbst; der Taster ist von hier im Bild
const ARRIVAL := Vector3(2.9, 0, 6.2)
## unter dem Zwischenboden von Hollmanns Kiste
const FINDS := ["id_card", "notebook", "incense_cone", "screw_bit"]

## Martin drückt gerade den Taster
var light_on := false
var _hold_pos := Vector3.ZERO
var _stairs := Stairs.new(STAIRS_FOOT, 11, STAIRS_X, 4.4)
## Licht der Röhre auf Martin
var _tube: Array[Light3D] = []
var _flicker := 0.0
## die Röhre setzt gerade aus
var _out := false
var _box: HollmannBox


func build() -> void:
	# freier Boden vor den Regalen, Treppe und Absatz
	floor_poly = PackedVector2Array([
		Vector2(-3.6, 5.05), Vector2(2.3, 5.05), Vector2(2.3, 5.9), Vector2(3.05, 5.9), Vector2(3.05, 0.85), Vector2(4.05, 0.85),
		Vector2(4.05, 1.45), Vector2(3.6, 1.45), Vector2(3.6, 5.9), Vector2(4.05, 5.9), Vector2(4.05, 7.9), Vector2(-3.05, 7.9),
		Vector2(-3.05, 5.5), Vector2(-3.6, 5.5)])
	camera_box = AABB(Vector3(-4.1, 0.25, 0.3), Vector3(8.2, 3.5, 8.25))
	camera.min_pitch = -28.0      # hinauf zu Röhre und Gewölbe
	camera.view(0.0, 6.0, 3.0)
	_camera_solids()
	entries = {
		"": [Vector3(0.0, 0, 6.4), 0.0, ""],
		# schon auf den untersten Stufen: von ganz oben dauert der Weg 11 s
		"lobby": [Vector3(3.3, ground(Vector2(3.3, 4.5)), 4.5), 0.0, ""],
	}
	walks = {"shelf_a": Vector2(-3.4, 5.3), "shelf_b": Vector2(-2.05, 5.05), "shelf_c": Vector2(-0.1, 5.05),
		"shelf_d": Vector2(1.85, 5.05), "box": Vector2(1.0, 5.25), "neon": Vector2(1.6, 6.4), "switch": Vector2(4.0, 6.45),
		"exit": Vector2(4.0, 1.16)}
	for item in FINDS:
		walks[item] = walks["box"]
	# kaltes Licht der Röhre, warmer Schein aus dem Durchgang
	_tube = [martin_light(Vector3(-50, 20, 0), 0.35, Color(0.82, 0.93, 1.0)),
		martin_lamp(Vector3(-0.1, 3.2, 6.0), 0.9, 6.0, Color(0.82, 0.93, 1.0))]
	martin_lamp(Vector3(4.2, 3.6, 1.2), 1.2, 4.5, Color(1.0, 0.78, 0.5))

	hotspot("neon", "Neonröhre")
	hotspot("shelf_a", "Regal A")
	hotspot("shelf_b", "Regal B")
	hotspot("shelf_c", "Regal C")
	hotspot("shelf_d", "Regal D")
	hotspot("box", "Hollmanns Kiste")
	hotspot("switch", "Lichttaster")
	hotspot("exit", "Zur Lobby", "none")
	set_verbs({"exit": "go"})
	for item in FINDS:
		hotspot(item, Game.item_name(item))
		set_verbs({item: "take"})
	_box = HollmannBox.new(_node)


## Martin geht die letzten Stufen hinunter, damit man den Raum vor sich hat
func on_enter(from: String) -> void:
	if from == "lobby":
		await Game.main.player.walk_to(ARRIVAL)


## Regale und Treppe: die Kamera bleibt davor. Klicks gehen nicht durch die Stufen hindurch, sondern gelten dem Boden
## ("stairs" ist kein Hotspot).
func _camera_solids() -> void:
	for x in [-4.0, -2.05, -0.1, 1.85]:
		camera.solids.append(AABB(Vector3(x - 0.3, 0, 0.4), Vector3(0.6, 2.3, 4.15)))
	for i in _stairs.count:
		var z := STAIRS_FOOT - (i + 1) * Stairs.TREAD
		_solid_step(AABB(Vector3(STAIRS_X, 0, z), Vector3(1.8, (i + 1) * Stairs.RISE, Stairs.TREAD)))
	_solid_step(AABB(Vector3(STAIRS_X, 0, 0), Vector3(1.8, _stairs.height(), STAIRS_FOOT - _stairs.count * Stairs.TREAD)))


func _solid_step(step: AABB) -> void:
	camera.solids.append(step)
	var box := BoxShape3D.new()
	box.size = step.size
	var shape := CollisionShape3D.new()
	shape.shape = box
	shape.position = step.get_center()
	var body := StaticBody3D.new()
	body.set_meta("id", "stairs")
	body.add_child(shape)
	add_child(body)


func ground(p: Vector2) -> float:
	return _stairs.ground(p) if _stairs.covers(p) else 0.0


func ground_step(p: Vector2) -> float:
	return _stairs.ground_step(p) if _stairs.covers(p) else 0.0


func ground_slope(p: Vector2) -> float:
	return _stairs.slope(p) if _stairs.covers(p) else 0.0


func steps(p: Vector2) -> float:
	return _stairs.steps(p) if _stairs.covers(p) else NAN


func lit() -> bool:
	return light_on or Game.flag("switch_taped")


func refresh() -> void:
	show_thing("box", Game.flag("box_found"))
	show_part("tool_box_in_shelf", not Game.flag("box_found"))
	_box.show_state(Game.flag("box_found"), HollmannBox.State.CLOSED if not Game.flag("box_opened")
		else (HollmannBox.State.EMPTY_TOP if _board_up() else HollmannBox.State.OPEN))
	for item in FINDS:
		show_thing(item, _board_up() and not Game.flag("took_" + item))
	show_part("tool_tape", Game.flag("switch_taped"))
	_show_light()


func _show_light() -> void:
	var bright := lit() and not _out
	set_dark(not bright, AMBIENT_LIT if bright else AMBIENT_DARK)
	for l in _tube:
		l.visible = bright


## Der Zwischenboden ist hochgeklappt (box_emptied: Spielstände von früher, als es dafür kein eigenes Flag gab)
func _board_up() -> bool:
	return Game.flag("box_board_up") or Game.flag("box_emptied")


func is_active(hid: String) -> bool:
	if hid == "stairs":
		return false
	if hid == "box":
		return Game.flag("box_found")
	if hid in FINDS:
		return in_close_up() and _board_up() and not Game.flag("took_" + hid)
	return not in_close_up()


## Die Klickfläche der Kiste umschließt, was in ihr liegt: erst nach dem Inhalt sehen
func hotspot_at(mouse: Vector2, through: Array[RID] = []) -> Variant:
	if in_close_up() and _board_up():
		var body: StaticBody3D = _things["box"]["body"]
		var inside = super(mouse, [body.get_rid()] as Array[RID])
		if inside != null:
			return inside
	return super(mouse, through)


func display_name(hs: Dictionary) -> String:
	if hs["id"].begins_with("shelf_") and not lit():
		return "Regal"
	return hs["name"]


func _process(dt: float) -> void:
	super(dt)
	if light_on and Game.main.player.position.distance_to(_hold_pos) > HOLD_DIST:
		_release_switch()
	_flicker -= dt
	if _flicker < 0.0 and lit():
		_out = not _out
		_flicker = FLICKER_TIME if _out else randf_range(FLICKER_PAUSE.x, FLICKER_PAUSE.y) * (0.02 if randf() < 0.4 else 1.0)
		_show_light()


## Beim ersten Mal bleibt Martin stehen und sagt, woran es hakt.
func _release_switch() -> void:
	light_on = false
	refresh()
	if Game.fast or Game.main.busy or Game.flag("switch_released"):
		return
	Game.set_flag("switch_released")
	Game.main.player.stop()
	Game.main.busy = true
	await say("Und wieder dunkel. Der müsste gedrückt bleiben.")
	Game.main.busy = false


func look(hid: String) -> void:
	if hid in FINDS:
		await Game.main.items.look(hid)
		return
	match hid:
		"neon":
			await say("Eine Neonröhre, die flackert. Typisch Keller.")
		"switch":
			await say("Hält." if Game.flag("switch_taped") else "Ein Taster, kein Schalter. Loslassen heißt dunkel.")
		"exit":
			await say("Die Treppe hoch in die Lobby.")
		"box":
			await say("Von außen wirkt sie tiefer als von innen." if in_close_up() and not _board_up() else "Hollmanns Kiste. D-0912.")
		_:
			if hid.begins_with("shelf_"):
				if lit():
					await say("Lange Regalreihen mit Lagerkisten, jede mit Inventarnummer.")
				else:
					await say("Regale voller Kisten. Man sieht kaum etwas.")
			else:
				await super(hid)


func use(hid: String) -> void:
	match hid:
		"exit":
			await go("lobby")
		"switch":
			if Game.flag("switch_taped"):
				await say("Hält.")
			else:
				await Game.main.flush_gesture()
				light_on = true
				Game.set_flag("light_was_on")
				_hold_pos = Game.main.player.position
				refresh()
				await say("Licht. Solange ich hier stehen bleibe.")
		"box":
			await box()
		_:
			if hid.begins_with("shelf_"):
				await shelf(hid)
			elif hid in FINDS:
				await take_find(hid)
			else:
				await super(hid)


func use_item(hid: String, item: String) -> void:
	if item == "uv_lamp" and (hid.begins_with("shelf_") or hid in ["box", "neon"]):
		await say("Als Taschenlampe ist die UV-Lampe zu schwach. Ich brauche richtiges Licht.")
		return
	match [hid, item]:
		["switch", "masking_tape"]:
			await Game.main.flush_gesture()
			Game.set_flag("switch_taped")
			refresh()
			await say("Kreppband. Hält in diesem Haus mehr als die Verwaltung.")
		["box", "caliper"]:
			await measure()
		["box", "spatula"], ["box", "spatula_soot"]:
			await open_bottom()
		["box", "masking_tape"]:
			await say("Die Kiste geht nicht noch einmal ins Regal. Noch nicht.")
		_:
			await super(hid, item)


## Kapitel 5a: Regal D, Fach 09, Platz 12 – nur bei Licht lesbar.
func shelf(hid: String) -> void:
	if not lit():
		if Game.flag("light_was_on"):
			await say("Drücken und lesen geht nicht gleichzeitig. So lang sind meine Arme nicht.")
		else:
			await say("Zu dunkel. Die Schilder kann ich so nicht lesen.")
		return
	if not Game.has("index_card_revealed"):
		await say("Hunderte Kisten. Ohne Inventarnummer suche ich hier bis zur Inventur.")
	elif hid != "shelf_d":
		await say("Hier steht nichts mit D.")
	elif Game.flag("box_found"):
		await say("Hollmanns Platz ist leer. Die Kiste steht vor mir.")
	else:
		await Game.main.flush_gesture()
		Game.set_flag("box_found")
		refresh()
		await say("Regal D, Fach 09, Platz 12 … da. D-0912, Hollmann, Nachlass.")


## An der Kiste arbeiten geht nur bei Licht.
func _too_dark() -> bool:
	if lit():
		return false
	await say("Zu dunkel. Ich sehe nicht einmal, was in der Kiste liegt.")
	return true


## Kapitel 5b: Der doppelte Boden, in der Nahansicht. false, wenn Martin nichts sieht oder die Kiste erst öffnet
func _at_box() -> bool:
	if await _too_dark():
		return false
	if not Game.flag("box_opened"):
		await Game.main.flush_gesture()
	enter_close_up(_box.view())
	if Game.flag("box_opened"):
		return true
	await _box.open_lid()
	Game.set_flag("box_opened")
	await say("Altes Werkzeug. Dafür war sie verdammt schwer.")
	return false


func box() -> void:
	var was_near := in_close_up()
	if not await _at_box() or not was_near:
		return
	if Game.flag("box_emptied"):
		await say("Nur noch altes Werkzeug.")
	elif Game.flag("false_bottom") and not _board_up():
		await say("Den Boden hebe ich mit etwas Flachem an der Kante an.")
	else:
		await look("box")


func measure() -> void:
	if not await _at_box():
		return
	if _board_up():
		await say("Von außen wirkt sie tiefer als von innen.")
		return
	await move_close_up(_box.view(true))
	_box.show_caliper(0)
	# im Satz: „Außen achtzehn.“, dann „Innen vierzehn.“
	if not Game.fast:
		get_tree().create_timer(1.7).timeout.connect(_box.show_caliper.bind(1))
	await say("Außen achtzehn. Innen vierzehn. Da fehlen vier Zentimeter.")
	await Game.wait(0.4)
	_box.show_caliper(-1)
	Game.set_flag("false_bottom")
	await move_close_up(_box.view())


func open_bottom() -> void:
	if not await _at_box():
		return
	if _board_up():
		await say("Das Versteck ist leer." if Game.flag("box_emptied")
			else "Eine graue Karte mit einer roten 666. Ein Notizbuch. Ein Räucherkegel. Und ein merkwürdiger Bit.")
	elif not Game.flag("false_bottom"):
		await say("Wozu? Da ist nur Werkzeug drin.")
	else:
		await say("Mal sehen, was du versteckst …")
		for item in FINDS:
			show_thing(item, true)
		await _box.lift_board()
		Game.set_flag("box_board_up")
		refresh()
		await say("Eine graue Karte mit einer roten 666. Ein Notizbuch. Ein Räucherkegel. Und ein merkwürdiger Bit.")


func take_find(item: String) -> void:
	await take(item)
	if FINDS.all(func(i): return Game.flag("took_" + i)):
		Game.set_flag("box_emptied")
		await Game.wait(0.5)
		leave_close_up()
		await say("Den Schlüssel muss ich Frau Ackermann zurückbringen. Sonst lässt sie mich nicht gehen.")
