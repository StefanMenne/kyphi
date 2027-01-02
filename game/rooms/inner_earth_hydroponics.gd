extends Room3D
## Innenerde: Hydroponik (concept/inner_earth.md). Tempelgarten mit Wasserbecken; Martins Arbeitsplatz: Liftluke mit den drei
## Knöpfen (Nahansicht im selben Raum), Pikiertisch mit Lampe (Karte umarbeiten), Regal mit Sprossen unter der Klappe zum
## Luftschacht. Die Tür zum Bahnhof lässt sich von innen entriegeln.
## Maße wie in kyphi-assets/rooms3d/inner_earth_hydroponics/scene.py.
##
## Der Lift steht zwischen Kantine (oben) und Küche (unten): Fährt er vorbei, gleitet die Kabine samt Inhalt am Fenster vorbei,
## und die Anzeige darüber zeigt ihr Gewicht.

const STATION := preload("res://game/rooms/inner_earth_station.gd")
const HERE := "hydroponics"
const FLOORS: Array[String] = ["floor_1", "floor_2", "floor_3", "floor_4", "floor_5", "water"]
const WATER_ALPHA := 0.62
const BUTTONS := {"btn_canteen": "canteen", "btn_hydroponics": "hydroponics", "btn_kitchen": "kitchen"}
## Hotspots rund um die Luke: aus der Ferne führen sie in die Nahansicht
const LIFT_PARTS := ["hatch", "cabin", "button_plate", "display", "alarm_lamp"]
## Was in der Kabine stehen kann; fährt mit ihr
const LOAD: Array[String] = ["tool_tray", "tool_meal", "tool_thermos", "tool_card_grey", "tool_card_painted", "tool_cabin_oil"]
## Blick auf die Luke, leicht von oben, damit man sieht, was auf dem Kabinenboden liegt
const HATCH_AT := Vector3(-3.08, 1.68, 1.42)
const HATCH_PITCH := -9.0
const DISPLAY := Vector3(-3.25, 1.785, 0.046)
const HATCH_OPEN := -110.0               # Grad
const GLASS_ALPHA := 0.22
## Weg der Kabine vom Fenster bis außer Sicht (m), nach oben zur Kantine und nach unten zur Küche
const LEVEL := {"canteen": 0.8, "hydroponics": 0.0, "kitchen": -0.8}
const RIDE_SPEED := 0.6                  # m/s
const ORDER_SPEED := 0.4                 # langsamer, damit die Anzeige zu lesen ist
const LOADING := 1.5                     # s, so lange belädt der Automat die Kabine
const COOKING := 4.0                     # s, so lange steht sie in der Küche
const ICON := 0.13                       # m, Gegenstände in der Kabine
const CARD_X := 0.135                    # m, Karte rechts neben dem Teller
const BLINK := 0.45                      # s

var display := Label3D.new()
var _icons := Node3D.new()
var _cabin_y := 0.0
var _riding := false
var _time := 0.0


func build() -> void:
	camera_box = AABB(Vector3(-4.1, 0.25, 0.8), Vector3(7.6, 3.05, 5.3))
	camera.max_dist = 5.5
	camera.min_pitch = -32.0        # Blick zur Lichtdecke
	clear_from_inside("pillar_1")
	clear_from_inside("pillar_2")
	mirror_in_floor(FLOORS, 0.84)
	_load_cabin()
	(_node("water").material_override as StandardMaterial3D).albedo_color.a = WATER_ALPHA
	# um das Becken herum, hinten an Luke, Tisch und Regal vorbei
	floor_poly = PackedVector2Array([
		Vector2(-4.0, 0.6), Vector2(-2.05, 0.6), Vector2(-2.05, 1.0), Vector2(3.3, 1.0), Vector2(3.3, 6.2), Vector2(1.95, 6.2),
		Vector2(1.95, 1.7), Vector2(-1.95, 1.7), Vector2(-1.95, 6.2), Vector2(-4.0, 6.2)])
	doors = {"door": 80.0}
	entries = {
		"": [Vector3(-2.6, 0, 2.4), 150.0, ""],
		"inner_earth_station": [Vector3(-3.5, 0, 4.0), 90.0, "door"],
		"inner_earth_air_shaft": [Vector3(1.55, 0, 1.25), -30.0, ""],
	}
	walks = {"door": Vector2(-3.85, 3.95), "hatch": Vector2(-3.2, 0.65), "cabin": Vector2(-3.2, 0.65), "button_plate": Vector2(-2.85, 0.65),
		"display": Vector2(-3.2, 0.7), "alarm_lamp": Vector2(-2.85, 0.65), "table": Vector2(0.1, 1.0), "lamp": Vector2(0.1, 1.0),
		"racks": Vector2(1.65, 1.0), "flap": Vector2(1.65, 1.0), "duct": Vector2(0.4, 1.5), "duct_down": Vector2(3.2, 1.0),
		"side_rack": Vector2(3.2, 4.0), "pool": Vector2(-0.3, 1.7), "mural": Vector2(0.7, 1.3), "ceiling_panels": Vector2(0.0, 1.6)}
	# Tageslicht der Lichtdecke, rosa Schein der Regale
	martin_light(Vector3(-65, 20, 0), 0.65, Color(0.95, 0.99, 1.0))
	martin_light(Vector3(-20, -150, 0), 0.25, Color(1.0, 0.90, 0.72))
	martin_lamp(Vector3(3.7, 1.4, 4.2), 0.9, 2.2, Color(1.0, 0.45, 0.85))
	martin_lamp(Vector3(2.65, 1.4, 0.5), 0.7, 1.8, Color(1.0, 0.45, 0.85))
	for node in _with_mirror("tool_hatch_glass"):
		var m := node.material_override as StandardMaterial3D
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.albedo_color.a = GLASS_ALPHA
	display.position = DISPLAY
	display.pixel_size = 0.001
	display.font_size = 72
	display.outline_size = 0
	display.modulate = Color(0.45, 1.0, 0.55)
	add_child(display)
	hotspot("door", "Tür zum Bahnhof", "hip")
	hotspot("duct", "Lüftungskanal")
	hotspot("duct_down", "Lüftungskanal")
	hotspot("flap", "Klappe im Kanal")
	hotspot("racks", "Pflanzregal mit Sprossen")
	hotspot("side_rack", "Salatanlage")
	hotspot("pool", "Wasserbecken")
	hotspot("mural", "Wandmalerei")
	hotspot("ceiling_panels", "Lichtdecke")
	hotspot("hatch", "Liftluke")
	hotspot("cabin", "Kabine")
	hotspot("button_plate", "Lift-Knöpfe")
	hotspot("display", "Waagenanzeige")
	hotspot("alarm_lamp", "Kontrolllampe")
	hotspot("btn_canteen", "Knopf mit Besteck")
	hotspot("btn_hydroponics", "Knopf mit Blatt")
	hotspot("btn_kitchen", "Knopf mit Topf")
	hotspot("table", "Pikiertisch")
	hotspot("lamp", "Lampe")
	add_parts("side_rack", ["towers"])
	add_parts("pool", ["islands_1", "islands_2", "water"])
	add_parts("door", ["door_frame"])
	add_parts("hatch", ["tool_hatch_glass", "lift_frame", "cabin"])
	add_parts("button_plate", BUTTONS.keys())
	set_verbs({"door": "go"})


## Hängt alles, was in der Kabine stehen kann, an die Kabine: Es fährt mit ihr
func _load_cabin() -> void:
	_cabin_y = _node("tool_cabin").position.y
	for cabin in _with_mirror("tool_cabin"):
		for part in LOAD:
			var node := cabin.get_parent().find_child(part, true, false) as MeshInstance3D
			node.transform = cabin.transform.affine_inverse() * node.transform
			node.owner = null
			node.get_parent().remove_child(node)
			cabin.add_child(node)
	_node("tool_cabin").add_child(_icons)


func refresh() -> void:
	var open := Lift.is_open(HERE)
	for part in ["tool_hatch", "tool_hatch_glass"]:
		move_part(part, "rotation:y", deg_to_rad(HATCH_OPEN if open else 0.0), 0.4)
	if not _riding:
		_place_cabin(0.0)
		show_part("tool_cabin", Lift.at() == HERE)
		_show_load([])
		_show_contents()
		display.text = Lift.weight_text() if Lift.at() == HERE else ""
	show_part("tool_card_drying", Game.flag("card_drying"))
	show_part("tool_paint", Game.value("paint", "") != "")


func is_active(hid: String) -> bool:
	if hid in BUTTONS:
		return in_close_up()
	match hid:
		"cabin":
			return Lift.is_open(HERE)
		"button_plate":
			return not in_close_up()
	return hid in LIFT_PARTS or not in_close_up()


func display_name(hs: Dictionary) -> String:
	if hs["id"] == "hatch" and Lift.is_open(HERE):
		return "Offene Liftluke"
	if hs["id"] == "cabin" and Lift.at() != HERE:
		return "Liftschacht"
	return hs["name"]


func _process(dt: float) -> void:
	super(dt)
	_time += dt
	show_part("tool_alarm_on", Lift.alarm() == HERE and fmod(_time, 2.0 * BLINK) < BLINK)


func on_enter(from: String) -> void:
	if not Game.flag("hydroponics_seen"):
		Game.set_flag("hydroponics_seen")
		await say("Salat unter Pflanzenlicht. Zwei Kilometer unter der Erde.")
	if from != "" and Lift.alarm() == HERE:
		await narrate("[An der Liftluke summt leise der Warnton.]")


func look(hid: String) -> void:
	match hid:
		"door":
			if Game.flag("hydroponics_door_unlocked"):
				await say("Die Tür zum Bahnhof. Entriegelt.")
			else:
				await say("Die Tür zum Bahnhof. Innen ein großer roter Drehknauf.")
		"duct", "duct_down":
			await say("Ein gelber Blechkanal, groß genug zum Kriechen. Er läuft unter der Decke entlang und hinten in der Ecke durch den Boden.")
		"flap":
			await say("Eine Gitterklappe an der Unterseite des Kanals. Sie hängt offen herab, direkt über dem Regal.")
		"racks":
			await say("Salat, Kräuter, Keimlinge. Das Seitenteil des Regals hat Sprossen wie eine Leiter.")
		"side_rack":
			await say("Salat für Hunderte. Geerntet hat hier länger keiner.")
		"pool":
			await say("Salatköpfe auf kleinen Flößen. Die Wurzeln hängen im Wasser. Mehr brauchen sie nicht.")
		"mural":
			await say("Papyrus, Lotus, Eisvögel. Ein Sumpf aus Farbe. Dreitausend Jahre alt, oder von letzter Woche.")
		"ceiling_panels":
			await say("Ein Himmel aus Leuchtplatten. Eine ist ausgefallen. Dahinter ist es dunkel.")
		"hatch":
			await look_hatch()
		"cabin":
			await look_cabin()
		"button_plate":
			await say("Drei Knöpfe: Besteck, Blatt, Topf. Kantine, Hydroponik, Küche.")
		"display":
			if Lift.at() == HERE:
				await narrate("[Die Waage zeigt %s.]" % Lift.weight_text())
			else:
				await say("Eine Anzeige. Im Moment dunkel.")
		"alarm_lamp":
			if Lift.alarm() == HERE:
				await say("Die Lampe blinkt. Dazu dieses leise Summen.")
			else:
				await say("Eine kleine Kontrolllampe.")
		"btn_canteen":
			await say("Besteck. Das ist die Kantine, oben.")
		"btn_hydroponics":
			await say("Ein Blatt. Das ist hier.")
		"btn_kitchen":
			await say("Ein Topf. Die Küche, unten.")
		"table":
			if Game.flag("card_drying"):
				await say("Die Karte trocknet unter der Lampe.")
			elif Game.value("paint", "") != "":
				await say("Schwarze Farbe auf einem Untersetzer.")
			else:
				await say("Ein Pikiertisch. Blumentöpfe, eine Schaufel, gutes Licht. Fast wie in meiner Werkstatt.")
		"lamp":
			await say("Eine Klemmlampe. Sie wärmt wie ein kleiner Heizstrahler.")
		_:
			await super(hid)


func use(hid: String) -> void:
	if hid in LIFT_PARTS and not in_close_up():
		await enter_hatch_view()
		return
	match hid:
		"door":
			await use_door()
		"flap", "racks":
			await Game.main.flush_gesture()
			await narrate("[Über die Regalsprossen hinauf und durch die Klappe in den Kanal.]")
			await go("inner_earth_air_shaft")
		"duct", "duct_down":
			await say("Zu hoch. Und von außen ist ein Kanal nur ein Kanal.")
		"pool":
			await say("Zum Baden zu flach. Und der Salat war zuerst da.")
		"hatch":
			await toggle_hatch()
		"cabin":
			await take_contents()
		"alarm_lamp":
			await say("Eine Lampe zum Anschauen, nicht zum Drücken.")
		"table":
			if Game.flag("card_drying"):
				await take_card()
			else:
				await say("Ein guter Arbeitsplatz. Mir fehlt nur noch, woran ich arbeiten soll.")
		"lamp":
			await say("Die bleibt an. Den Pflanzen zuliebe.")
		_:
			if hid in BUTTONS:
				await press(BUTTONS[hid])
			else:
				await super(hid)


func use_item(hid: String, item: String) -> void:
	if hid in LIFT_PARTS and not in_close_up():
		await enter_hatch_view()
	match [hid, item]:
		["table", "id_card"], ["lamp", "id_card"], ["table", "id_card_black"], ["lamp", "id_card_black"]:
			await paint_card(item)
		["table", "walnut_oil"], ["table", "evidence_bag_coal"], ["table", "spatula_soot"], ["table", "brush_soot"]:
			await mix_paint(item)
		["table", "spare_brush"]:
			await weight_card()
		["hatch", _], ["cabin", _]:
			if not Lift.is_open(HERE):
				await say("Durch das Glas geht nichts. Erst die Luke auf.")
			elif Lift.at() != HERE:
				await say("Da ist keine Kabine. Nur der Schacht.")
			else:
				await put_item(item)
		_:
			await super(hid, item)


# Liftluke

func enter_hatch_view() -> void:
	enter_close_up(Transform3D(Basis(Vector3.RIGHT, deg_to_rad(HATCH_PITCH)), HATCH_AT))
	refresh()


func leave_close_up() -> void:
	super()
	refresh()


func look_hatch() -> void:
	if Lift.at() == HERE:
		if Lift.is_open(HERE):
			await say("Die Luke steht offen. Dahinter die Kabine.")
		elif in_close_up():
			await say("Hinter dem Fenster steht die Kabine.")
			await narrate("[Die Waage zeigt %s.]" % Lift.weight_text())
		else:
			await say("Eine kleine Luke mit Glasfenster, kaum größer als eine Backofentür. Ein Speiseaufzug.")
	elif Lift.is_open(HERE):
		await say("Die Luke steht offen. Dahinter nur der Schacht: Führungsschienen, ein Seil, Dunkelheit.")
	elif in_close_up():
		await say("Hinter dem Fenster der leere Schacht. Die Kabine ist woanders.")
	else:
		await say("Eine kleine Luke mit Glasfenster, kaum größer als eine Backofentür. Ein Speiseaufzug.")


func look_cabin() -> void:
	if Lift.at() != HERE:
		await say("Die Luke steht offen. Dahinter nur der Schacht: Führungsschienen, ein Seil, Dunkelheit.")
		return
	var c := Lift.contents()
	if c.is_empty():
		await say("Eine leere Edelstahlkabine. Der Boden ist eine Waage.")
		await narrate("[Die Waage zeigt %s.]" % Lift.weight_text())
	else:
		await narrate("[In der Kabine: %s. Die Waage zeigt %s.]" % [", ".join(c.map(func(i): return Game.item_name(i))), Lift.weight_text()])


func toggle_hatch() -> void:
	await Game.main.flush_gesture()
	Game.main.sounds.event("hatch")
	if Lift.is_open(HERE):
		Lift.close_hatch(HERE)
		refresh()
		await watch_order()
		return
	var warn := Lift.open_hatch(HERE)
	refresh()
	if warn and not Game.flag("lift_alarm_heard"):
		Game.set_flag("lift_alarm_heard")
		Game.main.sounds.event("warning")
		await narrate("[Ein leiser, anhaltender Warnton. Die Kontrolllampe blinkt.]")
		await say("Hier unten hört das keiner. Hoffe ich.")


func press(target: String) -> void:
	await Game.main.flush_gesture()
	Game.main.sounds.event("switch")
	var from := Lift.at()
	match Lift.send(target):
		"locked":
			await say("Nichts. Solange irgendwo eine Luke offen ist, fährt er nicht.")
		"here":
			if target == HERE:
				await say("Die Kabine ist schon hier.")
			else:
				await say("Er steht schon da. Nichts passiert.")
		"passed", "moved":
			await _ride(from, target, RIDE_SPEED, Lift.weight_text())
			refresh()
			await _weigh_card()


## Eine wartende Bestellung läuft los: Die Kabine fährt zur Kantine und mit Tablett und Karte am Fenster vorbei
## hinunter in die Küche, nach einer Weile wieder hinauf; die Anzeige ist dabei zu lesen. Martin nennt nur das Gewicht
## der Fahrt nach unten.
func watch_order() -> void:
	var from := Lift.at()
	var r := Lift.run_order()
	if r.is_empty():
		return
	if from != "canteen":
		await _ride(from, "canteen", RIDE_SPEED, display.text)
	_show_contents()
	if not r["cleared"].is_empty():
		await narrate("[Oben klappert es. Der Automat räumt sie aus.]")
	var card := "tool_card_grey" if r["card"] == "id_card" else "tool_card_painted"
	display.text = ""
	await Game.wait(LOADING)
	_show_load(["tool_tray", card])
	await _ride("canteen", "kitchen", ORDER_SPEED, r["down"])
	Game.set_flag("weighed_black" if r["card"] == "guest_card" else "weighed_own")
	match r["card"]:
		"guest_card":
			await say("Tablett und schwarze Karte: %s." % r["down"])
		"id_card":
			await say("Tablett und meine graue Karte: %s." % r["down"])
		"id_card_black":
			await say("Tablett und meine Karte: %s." % r["down"])
	display.text = ""
	await Game.wait(COOKING)
	if r["result"] == "rejected":
		await _ride("kitchen", "canteen", ORDER_SPEED, r["up"])
		await narrate("[Auf dem Rückweg liegt auf dem Tablett nur die Karte.]")
	else:
		_show_load(["tool_tray", card, "tool_meal"] + (["tool_thermos"] if r["result"] == "better" else []))
		await _ride("kitchen", "canteen", ORDER_SPEED, r["up"])
	refresh()
	await _conclude_weight()


## Liegt Martins Karte allein in der Kabine, zeigt die Waage ihr Gewicht
func _weigh_card() -> void:
	if Lift.at() == HERE and Lift.contents() in [["id_card"], ["id_card_black"]]:
		Game.set_flag("weighed_card")
		await _conclude_weight()


## Einmal, sobald Martin alle drei Messungen hat
func _conclude_weight() -> void:
	if not Lift.weight_known() or Game.flag("weight_concluded"):
		return
	Game.set_flag("weight_concluded")
	if Game.flag("card_weighted"):
		return
	await say("Jetzt weiß ich, was die schwarze Karte wiegt. Ein Gramm mehr als meine. Also 6,6.")
	await say("Ein Gramm. Etwas Schweres, Flaches, das man nicht sieht.")


## Kabine von einer Station zur anderen, soweit sie hinter dem Fenster zu sehen ist; shown: Text der Anzeige
func _ride(from: String, to: String, speed: float, shown: String) -> void:
	_riding = true
	display.text = shown
	_place_cabin(LEVEL[from])
	show_part("tool_cabin", true)
	if not Game.fast:
		var hum: AudioStreamPlayer = Game.main.sounds.start_loop("food_lift", self)
		var t := create_tween().set_trans(Tween.TRANS_SINE)
		t.tween_method(_place_cabin, LEVEL[from], LEVEL[to], absf(LEVEL[to] - LEVEL[from]) / speed)
		await t.finished
		Game.main.sounds.stop_loop(hum)
	_place_cabin(LEVEL[to])
	show_part("tool_cabin", to == HERE)
	_riding = false


func _place_cabin(up: float) -> void:
	for node in _with_mirror("tool_cabin"):
		node.position.y = _cabin_y + up


## Tablett und was darauf steht; ohne Essen liegt die Karte in der Mitte, dort sieht man sie durchs Fenster
func _show_load(parts: Array) -> void:
	for part in LOAD:
		if part != "tool_cabin_oil":
			show_part(part, part in parts)
	for part in ["tool_card_grey", "tool_card_painted"]:
		for node in _with_mirror(part):
			node.position.x = CARD_X if "tool_meal" in parts else 0.0


## Was Martin in die Kabine gelegt hat: die Ölflasche als Modell, alles andere als Bild
func _show_contents() -> void:
	var c := Lift.contents()
	show_part("tool_cabin_oil", "walnut_oil" in c)
	for s in _icons.get_children():
		s.queue_free()
	var items := c.filter(func(i): return i != "walnut_oil")
	var step := minf(0.13, 0.42 / maxi(items.size(), 1))
	for i in items.size():
		var s := Sprite3D.new()
		s.texture = Game.item_icon(items[i])
		s.pixel_size = ICON / s.texture.get_height()
		s.position = Vector3(0.12 - step * i, -0.285 + ICON / 2.0, -0.16 - 0.03 * i)
		_icons.add_child(s)


func put_item(item: String) -> void:
	if item in Lift.TOO_BIG:
		await say("Passt nicht in die Kabine.")
		return
	await Game.main.flush_gesture()
	Game.remove_item(item)
	Lift.put(item)
	refresh()
	await narrate("[Die Waage zeigt %s.]" % Lift.weight_text())
	await _weigh_card()


func take_contents() -> void:
	if Lift.at() != HERE:
		await say("Da ist keine Kabine. Nur der Schacht.")
		return
	var c := Lift.clear()
	if c.is_empty():
		await say("Die Kabine ist leer.")
		return
	await Game.main.flush_gesture(true)
	for item in c:
		Game.add_item(item)
	refresh()
	if "walnut_oil" in c and not Game.flag("walnut_oil_out"):
		# aus der Küche hinausgeschmuggelt: das Bord bleibt leer
		Game.set_flag("walnut_oil_out")
		await say("Da bist du ja.")


# Karte umarbeiten

## Farbe auf einem Blumentopf-Untersetzer anrühren: Walnussöl und ein Pigment (Kohlestaub; Ruß ist die falsche
## Fährte, er trocknet in Öl nicht). Öl und Pigment gehen nicht aus.
func mix_paint(item: String) -> void:
	var pigment := ""
	if Game.has("evidence_bag_coal"):
		pigment = "coal"
	if item in ["spatula_soot", "brush_soot"] or (pigment == "" and (Game.has("spatula_soot") or Game.has("brush_soot"))):
		pigment = "soot"
	if not Game.has("walnut_oil"):
		await say("Pigment habe ich. Mir fehlt ein Öl, das es bindet. Eins, das trocknet.")
		return
	if pigment == "":
		await say("Öl allein ist keine Farbe. Mir fehlt ein schwarzes Pigment.")
		return
	await Game.main.flush_gesture()
	Game.set_flag("paint", pigment)
	refresh()
	if pigment == "coal":
		await say("Kohlestaub und Walnussöl, auf einem Untersetzer angerieben. Tiefschwarz.")
	else:
		await say("Ruß und Walnussöl. Schwarz ist schwarz.")


## Die Karte schwärzen, eine Schicht reicht: die 666 mit Kreppband abkleben, streichen, unter die Lampe legen.
func paint_card(item: String) -> void:
	if Game.flag("card_drying"):
		await say("Die Karte liegt schon unter der Lampe.")
		return
	if item == "id_card_black":
		await say("Schwarz ist sie schon.")
		return
	if Game.value("paint", "") == "":
		await say("Erst brauche ich Farbe. Pigment und ein Öl, das trocknet.")
		return
	if not (Game.has("brush") or Game.has("brush_soot")):
		await say("Ohne Pinsel wird das nichts.")
		return
	if not Game.has("masking_tape"):
		await say("Dann ist die 666 auch schwarz. Erst muss ich sie abkleben.")
		return
	await Game.main.flush_gesture()
	Game.remove_item(item)
	Game.set_flag("card_drying")
	Game.set_flag("card_drying_paint", Game.value("paint"))
	Game.set_flag("card_drying_since", int(Game.value("rooms_entered", 0)))
	refresh()
	if not Game.flag("card_painted_once"):
		Game.set_flag("card_painted_once")
		await say("666 abkleben, dünn streichen, unter die Lampe. Licht und Wärme, dann trocknet Öl schneller.")
		await say("Trotzdem dauert das. Ich mache solange etwas anderes.")
	else:
		await say("Noch einmal: 666 abkleben, dünn streichen, unter die Lampe.")


func take_card() -> void:
	# erst wenn Martin den Raum verlassen hat und wiedergekommen ist
	if int(Game.value("rooms_entered", 0)) <= int(Game.value("card_drying_since", 0)) + 1:
		await say("Noch feucht. Ich lasse sie liegen und schaue später wieder nach.")
		return
	await Game.main.flush_gesture(true)
	Game.set_flag("card_drying", false)
	refresh()
	if Game.value("card_drying_paint") == "soot":
		if Game.value("paint", "") == "soot":
			Game.set_flag("paint", "")       # weg damit: neu anrühren
			refresh()
		Game.add_item("id_card")
		await say("Klebt immer noch. Lampenschwarz trocknet in Öl wochenlang. Das weiß jeder Maler.")
		await say("Also wieder herunter damit.")
		if not Game.flag("soot_failed"):
			Game.set_flag("soot_failed")
		return
	Game.add_item("id_card_black")
	await say("Trocken. Kreppband ab: die rote 666 auf Schwarz.")
	if not Lift.weight_known():
		await say("Schwarz sieht sie aus. Ob sie auch so viel wiegt, sagt mir die Waage im Lift.")


## Kupferlitze einer Kohlebürste in die Karte legen, grau oder schon schwarz; geht erst, wenn Martin weiß, was fehlt.
func weight_card() -> void:
	if Game.flag("card_weighted"):
		await say("Die Karte wiegt schon, was sie soll.")
		return
	if Game.flag("card_drying"):
		await say("Die Karte liegt schon unter der Lampe.")
		return
	if not (Game.has("id_card") or Game.has("id_card_black")):
		await say("Dafür brauche ich meine Karte.")
		return
	if not Lift.weight_known():
		await say("Schwerer machen, ja. Aber um wie viel?")
		return
	if not (Game.has("spatula") or Game.has("spatula_soot")):
		await say("Ohne Spatel bekomme ich die Karte nicht auf.")
		return
	await Game.main.flush_gesture()
	await say("Kupferlitze. Feine Drähte, schwer genug. Mit dem Spatel den Rand der Karte auf, flach hinein, am Chip vorbei.")
	await Game.main.ui.fade_out()
	Game.remove_item("spare_brush")
	Game.set_flag("card_weighted")
	await Game.main.ui.fade_in()
	await narrate("[Martin wiegt nach, kürzt einen Draht und wiegt noch einmal: 6,6 g. Unter der warmen Lampe schließt sich der Rand.]")
	await say("Sieht aus wie vorher. Und wiegt wie eine echte.")


func use_door() -> void:
	if STATION.weather_alarm():
		await say("Gesperrt. Über der Tür blinkt es rot.")
		return
	if not Game.flag("hydroponics_door_unlocked"):      # der Griff zum Knauf ist der, mit dem er sie gleich öffnet (go)
		Game.set_flag("hydroponics_door_unlocked")
		await say("Ein Dreh am Knauf. Offen.")
	await go("inner_earth_station", "door")
