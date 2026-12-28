extends Room3D
## Area 52: Klippenweg (concept/area_52.md, „Klippenweg“), die Drehscheibe der Insel. Links Stollenmund (Bahnhof) und Hangartor
## mit Kartenleser (Teil 3), in der Mitte die Mauer mit den Nistkästen, dahinter Vogelwarte und Kolonie, rechts die Lichtöffnung
## des Saals mit Treppe, Gästehaus und Leuchtturm, ganz rechts die Treppe zur Bucht. Kasten 12 ist eine Nahansicht: ein Ei und
## die Ringdose mit dem sechsten Zünder. Die Falle: Saft der Purpurschnecke auf die Dose, Deckel zu; der Saft bleibt im Dunkeln
## farblos. Maße wie in kyphi-assets/rooms3d/build/island.py und area_52_cliff_path/scene.py.

## Felsrücken: die Kamera bleibt davor
const RIDGE := AABB(Vector3(-20, -1, -27), Vector3(34.2, 9, 24.2))
## Holzpodest der Treppe zur Bucht (x, z) und seine Höhe
const LANDING := Rect2(43.7, -0.25, 1.7, 1.7)
const LANDING_Y := 0.06
## Mitte von Kasten 12 auf der Mauerkrone, Kamera der Nahansicht
const BOX := Vector3(21.708, 0.95, -3.4)
const BOX_VIEW := [Vector3(0, 0.86, 0.40), Vector3(0, 0.15, 0.04)]
## Der offene Deckel ist ein eigenes, im offenen Zustand eingebranntes Teil; der geschlossene dreht sich nur beim Zuklappen
const LID_OPEN := -104.0
const LID_TIME := 0.7
## Feddersen öffnet Kasten 12: sein Modell, sein Platz und der von Martin (x, z), sein Weg zurück zur Vogelwarte
const FEDDERSEN := "res://assets/characters/feddersen3d/feddersen.glb"
const FEDDERSEN_AT := Vector2(BOX.x, -2.72)
const MARTIN_AT := Vector2(22.75, -2.35)
const WAY_BACK: PackedVector2Array = [Vector2(21.9, -1.9), Vector2(23.6, -1.5), Vector2(27.6, -2.3), Vector2(28.1, -4.6), Vector2(27.4, -7.0)]
## m, Felder der Klickfläche der Seeschwalben
const COLONY_CELL := 0.6
const PURPLE := Color(0.62, 0.20, 0.72)
## Hotspots nur in der Nahansicht
const INSIDE: Array[String] = ["nest", "egg", "tin", "lid"]
const LED := {false: Color(1.0, 0.10, 0.06), true: Color(0.15, 1.0, 0.25)}

var _island := Island.new()
var _birds := Seabirds.new()
var _led := StandardMaterial3D.new()
## nur solange er Kasten 12 zeigt, sonst null
var _feddersen: Npc3D


func build() -> void:
	_island.setup(self)
	camera_box = AABB(Vector3(-3.0, 0.4, -16.0), Vector3(50.0, 10.0, 29.5))
	camera.max_dist = 9.0
	camera.min_pitch = -12.0
	camera.solids = [RIDGE]
	camera.view(14.0, 5.0, 7.0)
	# Wiese vor Fels und Mauer; Abzweige zur Vogelwarte, zur Treppe in den Saal, zum Gästehaus, auf das Podest der Holztreppe
	floor_poly = PackedVector2Array([
		Vector2(-0.3, 4.3), Vector2(-0.3, -1.6), Vector2(1.4, -1.7), Vector2(1.4, -2.7), Vector2(2.6, -2.7), Vector2(2.6, -1.7),
		Vector2(4.2, -1.3), Vector2(5.3, -1.3), Vector2(5.6, -1.75), Vector2(13.6, -1.9), Vector2(14.4, -1.4), Vector2(15.5, -1.4), Vector2(16.0, -2.6),
		Vector2(27.4, -2.6), Vector2(27.5, -4.2), Vector2(26.9, -6.5), Vector2(27.9, -6.8), Vector2(28.7, -4.2), Vector2(28.7, -2.6),
		Vector2(30.2, -2.6), Vector2(30.3, -1.1), Vector2(35.3, -1.1), Vector2(36.8, -2.8), Vector2(38.0, -2.8), Vector2(39.7, -2.4),
		Vector2(40.4, -6.5), Vector2(40.0, -13.4), Vector2(41.1, -13.4), Vector2(41.6, -6.5), Vector2(41.4, -2.4), Vector2(43.6, -0.9), Vector2(43.8, 0.2), Vector2(45.1, 0.2), Vector2(45.1, 1.0),
		Vector2(43.8, 1.0), Vector2(43.8, 2.6), Vector2(43.4, 4.3)])
	# Abzweig zu Gästehaus und Leuchtturm: Martin geht ein Stück den Hang hinauf
	var slope := Vector2(40.55, -13.0)
	var tunnel := Vector2(2.0, -2.3)
	entries = {
		"": [_at(tunnel), 0.0, ""],
		"area_52_station": [_at(tunnel), 0.0, ""],
		"area_52_bird_station": [_at(Vector2(27.4, -6.2)), 10.0, ""],
		"area_52_hall": [_at(Vector2(37.4, -2.7)), 0.0, ""],
		"area_52_guest_house": [_at(slope), 0.0, ""],
		"area_52_control_room": [_at(slope), 0.0, ""],
		"area_52_bay": [_at(Vector2(44.8, 0.6)), -90.0, ""],
	}
	walks = {"tunnel": tunnel, "gate": Vector2(8.0, -1.5), "reader": Vector2(10.65, -1.6), "wall": Vector2(18.0, -2.3), "box12": Vector2(BOX.x, -2.5),
		"colony": Vector2(19.0, -2.2), "hut": Vector2(27.4, -6.2), "opening": Vector2(32.2, -1.2), "hall_steps": Vector2(37.4, -2.7),
		"guest_house": slope, "lighthouse": slope, "bay_stairs": Vector2(44.8, 0.6)}
	_env.ambient_light_color = Color(0.72, 0.84, 1.0)
	_env.ambient_light_energy = 0.75
	martin_light(Vector3.ZERO, 1.15, Color(1.0, 0.95, 0.84)).basis = Basis.looking_at(Island.SUN)
	_birds.position = Vector3(24, 2, -24)
	add_child(_birds)
	_led.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_node("led").material_override = _led

	hotspot("tunnel", "Stollenmund", "none")
	hotspot("gate", "Tor im Fels")
	hotspot("reader", "Kartenleser")
	hotspot("wall", "Mauer mit Nistkästen")
	hotspot("box12", "Kasten 12", "none")
	hotspot("colony", "Seeschwalben")
	hotspot("hut", "Vogelwarte", "none")
	hotspot("opening", "Runde Brüstung")
	hotspot("hall_steps", "Treppe hinab", "none")
	hotspot("guest_house", "Gästehaus", "none")
	hotspot("lighthouse", "Leuchtturm", "none")
	hotspot("bay_stairs", "Holztreppe", "none")
	hotspot("nest", "Nest", "none")
	hotspot("egg", "Ei", "none")
	hotspot("tin", "Blechdose", "none")
	hotspot("lid", "Deckel", "none")
	set_verbs({"tunnel": "go", "hut": "go", "hall_steps": "go", "guest_house": "go", "lighthouse": "go", "bay_stairs": "go"})
	for part: String in ["boxes_left", "boxes_right", "wall_near"]:
		add_click_area(_node(part), "wall")
	for part: String in ["colony", "colony_east"]:
		add_click_cells(_node(part), "colony", COLONY_CELL)
	for part: String in ["path", "yard_path"]:
		add_click_shape(_node(part), "hut")
	add_click_area(_node("door"), "hut")
	show_part("tool_strip", false)
	if Game.flag("box12_visit"):
		_feddersen = add_npc3d("feddersen", FEDDERSEN, _at(FEDDERSEN_AT), 180.0)
		_feddersen.body.collision_layer = 0
	containers = ["nest", "wall"]


func _at(p: Vector2) -> Vector3:
	return Vector3(p.x, ground(p), p.y)


func ground(p: Vector2) -> float:
	return LANDING_Y if LANDING.has_point(p) else _island.height(p)


func ground_normal(p: Vector2) -> Vector3:
	return Vector3.UP if LANDING.has_point(p) else _island.normal(p)


## Deckel zu: vor Feddersens Besuch und nach der Falle bis zur Nacht
func closed() -> bool:
	return not Game.flag("box12_open") or (Game.flag("tin_marked") and not Game.flag("a52_night_done"))


func refresh() -> void:
	(_things["colony"]["body"] as StaticBody3D).collision_layer = 0      # der Quader über dem ganzen Hang; es gelten die Felder
	show_part("tool_beacon", Game.flag("beacon_placed"))
	show_part("shadow_beacon", Game.flag("beacon_placed"))
	_led.albedo_color = LED[Game.flag("reader_green")]
	for lid: String in ["tool_lid", "tool_lid_open"]:
		(_node(lid).material_override as StandardMaterial3D).albedo_color = PURPLE if Game.flag("lid_purple") else Color.WHITE
	_node("tool_lid").rotation.x = 0.0 if closed() else deg_to_rad(LID_OPEN)      # auch ausgeblendet Klickfläche des Deckels
	show_part("tool_lid", closed())
	show_part("tool_lid_open", not closed())
	show_part("tool_tin", not Game.flag("a52_night_done"))
	_update_clicks()


## In der Nahansicht gilt, was im Kasten liegt, sonst der ganze Kasten
func _update_clicks() -> void:
	for hid: String in INSIDE + ["box12"]:
		(_things[hid]["body"] as StaticBody3D).collision_layer = 1 if (hid in INSIDE) == in_close_up() and is_active(hid) else 0


func is_active(hid: String) -> bool:
	if (hid in INSIDE) != in_close_up():
		return false
	match hid:
		"tin":
			return not closed() and not Game.flag("a52_night_done")
		"egg", "nest":
			return not closed()
	return super(hid)


func place_player(from: String, pos = null) -> void:
	super(from, pos)
	match from:
		"area_52_bay":
			camera.view(60.0, 6.0, 6.0)       # zurück über die Insel
		"area_52_bird_station", "area_52_guest_house", "area_52_control_room":
			camera.view(8.0, 8.0, 7.0)
		"area_52_hall":
			camera.view(10.0, 7.0, 7.0)
	if _feddersen:
		var player: Martin3D = Game.main.player
		player.position = _at(MARTIN_AT)
		player.face(BOX, true)
		camera.view(-20.0, 9.0, 4.4)
	camera.snap()


func display_name(hs: Dictionary) -> String:
	if hs["id"] == "opening" and Game.flag("opening_known"):
		return "Lichtöffnung des Saals"
	return hs["name"]


func on_enter(_from: String) -> void:
	if _feddersen:
		await _show_box12()
	if not Game.flag("cliff_path_seen"):
		Game.set_flag("cliff_path_seen")
		await say("Eine Felseninsel. Vogelschutzgebiet, Betreten verboten. Und ein Leuchtturm, der nicht mehr leuchtet.")


func look(hid: String) -> void:
	match hid:
		"tunnel":
			await say("Der Stollenmund. Die Treppe hinunter zum Bahnhof.")
		"gate":
			if Game.flag("reader_green"):
				await say("Das Tor im Fels. Der Kartenleser leuchtet grün.")
			else:
				await say("Ein Stahltor, so grau gestrichen wie der Fels. Man sieht es erst auf den zweiten Blick.")
		"reader":
			await say("Ein Kartenleser. Das rote Licht wartet auf eine Karte, die ich nicht habe.")
		"wall":
			await say("Eine Trockenmauer mit gut zwanzig Nistkästen. Sturmschwalben, sagt das Schild.")
		"box12":
			if Game.flag("a52_night_done"):
				await say("Kasten 12. Die Sturmschwalbe ist nicht zurückgekommen.")
			elif Game.flag("lid_purple"):
				await say("Kasten 12. Der Deckel ist purpurn. Jetzt weiß jeder, dass hier jemand war.")
			else:
				await say("Kasten 12. Eine kleine Emailleplakette mit der 12.")
		"colony":
			await say("Hunderte Seeschwalben am Hang. Alle sehen in dieselbe Richtung, als warteten sie auf etwas.")
		"hut":
			await say("Eine Holzhütte mit grüner Tür. Die Vogelwarte.")
		"opening":
			Game.set_flag("opening_known")
			await say("Eine runde, gemauerte Brüstung um ein Loch im Boden. Unten steht ein Stein im Halbdunkel.")
			if Game.flag("beacon_placed"):
				await say("Daneben steht Malins Bake.")
		"hall_steps":
			await say("Eine Treppe hinab, neben der Brüstung.")
		"guest_house":
			await say("Ein weiß gekalktes Haus mit Schieferdach. Das Gästehaus.")
		"lighthouse":
			await say("Der Leuchtturm. Weiß, ein rotes Band, schwarze Laterne. Oben sitzt kein Licht mehr, sondern ein Leitstand.")
		"bay_stairs":
			await say("Eine Holztreppe die Klippe hinab.")
		"tin":
			await say("Eine Ringdose. Darin der sechste Zünder. Stufe 0, Los 2291.")
		"egg":
			await say("Ein Sturmschwalbenei. Weiß, warm.")
		"nest":
			await say("Trockenes Gras und Federn. Die Dose liegt halb darunter.")
		"lid":
			if closed():
				await say("Der Deckel ist zu.")
			else:
				await say("Der Klappdeckel steht offen.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"tunnel":
			await go("area_52_station")
		"hut":
			await go("area_52_bird_station")
		"hall_steps":
			await go("area_52_hall")
		"guest_house":
			await go("area_52_guest_house")
		"lighthouse":
			await go("area_52_control_room")
		"bay_stairs":
			await go("area_52_bay")
		"box12":
			await use_box12()
		"gate", "reader":
			if Game.flag("reader_green"):
				await narrate("[Hinter diesem Tor beginnt Teil 3. Er ist noch nicht gebaut.]")
			else:
				await say("Hier besteht meine Karte nicht einmal die Sichtprüfung.")
		"tin":
			await say("Der bleibt, wo er ist. In meinem Zimmer wäre er ein Geständnis.")
		"egg", "nest":
			await say("Finger weg vom Gelege.")
		"lid":
			if closed():
				await say("Der bleibt zu.")
			else:
				await say("Zumachen kann ich ihn, wenn ich hier fertig bin.")
		"wall":
			await say("Zwanzig Kästen auf Verdacht öffnen? Die Vögel würden sich bedanken.")
		"colony":
			await say("Die lasse ich in Ruhe.")
		"opening":
			if Game.flag("beacon_placed"):
				await Game.main.flush_gesture()
				Game.set_flag("beacon_placed", false)
				Game.add_item("target_beacon")
				refresh()
				await say("Die Bake nehme ich wieder mit.")
			else:
				await say("Hinunterspringen? Ich nehme lieber die Treppe.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["opening", "target_beacon"]:
			await Game.main.flush_gesture()
			Game.remove_item("target_beacon")
			Game.set_flag("beacon_placed")
			refresh()
			await say("Direkt an die Öffnung. Zweihundert Spiegel. Hoffentlich wird es damit unten hell genug.")
		["reader", "purple_card"], ["gate", "purple_card"]:
			await Game.main.flush_gesture()
			Game.set_flag("reader_green")
			refresh()
			await narrate("[Der Kartenleser piept. Das Licht springt auf Grün, zum ersten Mal seit der Tür im Museum.]")
		["reader", "id_card_black"], ["reader", "id_card"], ["gate", "id_card_black"], ["gate", "id_card"]:
			await say("Der Leser blinkt rot. Hier zählt nur Purpur.")
		["box12", "sea_snail"]:
			await snail_on_lid()
		["tin", "sea_snail"]:
			await mark_tin()
		["lid", "sea_snail"]:
			await say("Außen auf den Deckel? In der Sonne wäre das sofort purpurn. Das sähe jeder.")
		["egg", _], ["nest", _]:
			await say("Finger weg vom Gelege.")
		["tin", "tweezers"]:
			await say("Herausnehmen will ich die Dose gerade nicht.")
		["box12", _]:
			await say("Das gehört nicht in einen Nistkasten.")
		_:
			await super(hid, item)


## Feddersen klappt den Deckel auf und geht zurück zu seiner Bank
func _show_box12() -> void:
	await Game.wait(0.6)
	await _feddersen.act(Player3D.GESTURES["hip"], func():
		if not Game.fast:
			create_tween().set_trans(Tween.TRANS_SINE).tween_property(_node("tool_lid"), "rotation:x", deg_to_rad(LID_OPEN), LID_TIME))
	Game.set_flag("box12_open")
	Game.set_flag("box12_visit", false)
	refresh()
	_feddersen.turn_to(Game.main.player.position)
	await Game.say("feddersen", "Ein Ei und eine Blechdose. Die Dose ist nicht vom Vogel.")
	_feddersen.walk(WAY_BACK, 180.0)
	await say("V. weiß nicht, dass es den sechsten Zünder gibt. Wenn V. ihn holt, ist er weg, und ich kann nie beweisen, wer ihn geholt hat.")
	while _feddersen.walking:
		await get_tree().process_frame
	npcs.erase("feddersen")
	_feddersen.queue_free()
	_feddersen = null


func use_box12() -> void:
	if not Game.flag("box12_open"):
		await say("Darin brütet etwas. Ohne den Vogelwart fasse ich den Kasten nicht an.")
		return
	await look_into_box()


## Nahansicht: Martin geht erst hin
func look_into_box() -> void:
	if not in_close_up():
		var player: Martin3D = Game.main.player
		if not await player.walk_to(find_hotspot("box12")["walk"]):
			return
		await player.face(BOX)
		enter_close_up(Transform3D(Basis.IDENTITY, BOX + BOX_VIEW[0]).looking_at(BOX + BOX_VIEW[1]))
		_update_clicks()
	if Game.flag("a52_night_done"):
		if not Game.flag("nest_box_after_night"):
			Game.set_flag("nest_box_after_night")
			await say("Der Deckel steht offen, die Dose ist weg. Und das Ei liegt kalt im Nest.")
	elif closed():
		await say("Der Deckel ist zu. So soll es bleiben, bis jemand anderes ihn öffnet.")
	elif not Game.flag("nest_box_seen"):
		Game.set_flag("nest_box_seen")
		await say("Ein Ei, Nistmaterial und eine flache Blechdose. „Vogelringe 2,8 mm“.")
		if Game.has("detonator_wire"):
			await say("Darin ein Zünder mit Schild: Stufe 0, Los 2291. Dieselbe Nummer wie am Draht aus Stollen 7.")
		else:
			await say("Darin ein Zünder mit Schild: Stufe 0, Los 2291.")
		await say("Der bleibt, wo er ist. In meinem Zimmer wäre er ein Geständnis.")


func leave_close_up() -> void:
	super()
	_update_clicks()


func mark_tin() -> void:
	if Game.flag("tin_marked"):
		await say("Die Dose ist schon eingestrichen.")
		return
	await Game.main.flush_gesture()
	await say("Mit der Pinzette ein paar milchige Tropfen auf die Dose. Den Zünder selbst lasse ich sauber.")
	Game.remove_item("sea_snail")
	Game.set_flag("tin_marked")
	if not Game.fast:
		show_part("tool_lid", true)
		show_part("tool_lid_open", false)
		var t := create_tween().set_trans(Tween.TRANS_SINE)
		t.tween_property(_node("tool_lid"), "rotation:x", 0.0, LID_TIME)
		await t.finished
	refresh()
	await narrate("[Martin klappt den Deckel zu und setzt die Schnecke unten in der Bucht zurück.]")
	await say("Farblos. Solange es dunkel bleibt.")
	if not Game.flag("bait_set"):
		await say("Fehlt nur noch, dass V. von Kasten 12 erfährt. Hingehen und es erzählen kann ich schlecht.")


## Fehlversuch: Saft außen auf den Deckel; im Sonnenlicht sofort purpurn
func snail_on_lid() -> void:
	if Game.flag("lid_purple"):
		await say("Der Deckel ist schon purpurn genug.")
		return
	await Game.main.flush_gesture()
	Game.set_flag("lid_purple")
	await say("Ein paar Tropfen auf den Deckel …")
	refresh()
	await narrate("[Nach ein paar Minuten in der Sonne ist der Deckel tiefpurpurn.]")
	await say("In der Sonne ist der Saft schneller als jeder Dieb. Jetzt sieht ihn jeder, und abfärben tut er auch nicht mehr.")
	await Game.say("feddersen", "Jetzt ist mein Kasten gezeichnet. Passt zum Besitzer.")
