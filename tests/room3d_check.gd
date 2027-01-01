extends Node
## Prüflauf der 3D-Räume im echten Spiel: jeder Hotspot ist mit der Maus zu treffen; in der Werkstatt lassen sich alle
## Werkzeuge nehmen (mit Gesten, vierfaches Tempo), die Türen gehen auf und führen weiter, Speicherpunkt bleibt gleich.
## godot --path . res://tests/room3d_check.tscn   (Bilder nach $SHOTS, falls gesetzt; Rückgabewert 1 bei Fehler)
## ROOM=<raum>: nur diesen Raum prüfen, ROOM=gestures: Greifgesten nur, wenn Martin wirklich etwas tut,
## ROOM=doors: Türen schwingen von Martin weg, ROOM=feet: Sohlen stehen auf dem Boden,
## ROOM=stairs: Füße gehen gleichmäßig über die Stufen, ROOM=reach: Beim Zugreifen steckt die Hand in keiner Fläche

var main: Node
var out := OS.get_environment("SHOTS")
var only := OS.get_environment("ROOM")
var errors := 0


func _ready() -> void:
	get_tree().create_timer(600.0, true, false, true).timeout.connect(func():
		print("!! FEHLER: hängt")
		get_tree().quit(1))
	main = load("res://game/main.tscn").instantiate()
	add_child(main)
	_run.call_deferred()


func expect(ok: bool, what: String) -> void:
	if not ok:
		errors += 1
		print("!! FEHLER: ", what)


func shot(n: String) -> void:
	for i in 3:
		await RenderingServer.frame_post_draw
	if out:
		get_viewport().get_texture().get_image().save_png(out.path_join(n + ".png"))


func _run() -> void:
	main.ui.hide_menu()
	main.set_process_unhandled_input(false)  # echte Mausklicks im Testfenster stören sonst
	Game.saving = false
	Game.reset()
	main.in_game = true
	for rid in main.ROOMS:
		if only in ["", rid]:
			await _check_room(rid)
	var checks := {"altar_room": _check_altar_room, "depot": _check_depot, "inner_earth_station": _check_inner_earth_station,
		"inner_earth_kitchen": _check_inner_earth_kitchen, "inner_earth_canteen": _check_inner_earth_canteen,
		"inner_earth_hydroponics": _check_inner_earth_hydroponics, "inner_earth_machine_room": _check_inner_earth_machine_room,
		"inner_earth_air_shaft": _check_inner_earth_air_shaft, "inner_earth_disc_hall": _check_inner_earth_disc_hall,
		"abc_station": _check_abc_station, "abc_workshop": _check_abc_workshop, "abc_store": _check_abc_store,
		"abc_payroll_office": _check_abc_payroll_office, "abc_machine_hall": _check_abc_machine_hall, "abc_manager_office": _check_abc_manager_office,
		"abc_chamber": _check_abc_chamber, "area_52_station": _check_area_52_station, "area_52_cliff_path": _check_area_52_cliff_path,
		"area_52_bird_station": _check_area_52_bird_station, "area_52_bay": _check_area_52_bay, "area_52_guest_house": _check_area_52_guest_house, "area_52_room_6": _check_area_52_room_6, "area_52_control_room": _check_area_52_control_room,
		"area_52_hall": _check_area_52_hall,
		"night": _check_night, "workshop": _check_workshop,
		"gestures": _check_gestures, "doors": _check_doors, "feet": _check_feet, "stairs": _check_stairs, "reach": _check_reach}
	for rid: String in checks:
		if only in ["", rid]:
			await checks[rid].call()
	print("ERGEBNIS: ", "OK" if errors == 0 else "%d Fehler" % errors)
	get_tree().quit(1 if errors else 0)


func _check_room(rid: String) -> void:
	var t0 := Time.get_ticks_msec()
	main._load_room(rid, "")
	print("%s ohne Vorladen geladen in %d ms" % [rid, Time.get_ticks_msec() - t0])
	await get_tree().create_timer(1.0).timeout
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var f0 := Engine.get_frames_drawn()
	await get_tree().create_timer(3.0).timeout
	print("%s: %.0f Bilder/s, Fenster %s" % [rid, (Engine.get_frames_drawn() - f0) / 3.0, get_window().size])
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	await shot(rid + "_start")
	var room: Room3D = main.room
	if room.camera.first_person:      # Luftschacht: eigene Prüfung der Klickflächen
		return
	# Rundblick von beiden Seiten: jeder Hotspot muss irgendwo zu treffen sein
	var hit := {}
	var wanted := room.hotspots.map(func(hs): return hs["id"]).filter(func(hid): return room.is_active(hid))
	for x in [-1.5, 0.0, 1.8]:
		for yaw in [-40.0, 0.0, 40.0]:
			if hit.has_all(wanted):
				return
			main.player.position = room.floor_point(Vector3(x, 0, 2.5))
			room.camera._yaw = yaw
			room.camera.snap()
			await get_tree().physics_frame
			for py in range(4, 768, 32):
				for px in range(4, 1344, 32):
					var hs = room.hotspot_at(Vector2(px, py))
					if hs:
						hit[hs["id"]] = true
	for hid in wanted:
		if not hit.has(hid):
			await _check_clickable(hid)


## Von seinem Laufpunkt aus angesehen ist der Hotspot mit der Maus zu treffen
func _check_clickable(hid: String) -> void:
	var room: Room3D = main.room
	var hs: Dictionary = room.find_hotspot(hid)
	main.player.position = hs["walk"]
	var to: Vector3 = room._things[hid]["center"] - hs["walk"]
	for pitch in [8.0, -12.0, 30.0, room.camera.min_pitch]:
		room.camera.view(rad_to_deg(atan2(-to.x, -to.z)), pitch, 4.0)
		room.camera.snap()
		await get_tree().physics_frame
		for py in range(4, 768, 16):
			for px in range(4, 1344, 16):
				var at = room.hotspot_at(Vector2(px, py))
				if at and at["id"] == hid:
					return
	await shot("missing_" + hid)
	expect(false, "%s in %s ist nicht anklickbar" % [hid, room.id])


## Treppe hinunter und wieder hinauf; Licht nur, solange Martin am Taster steht, mit Kreppband immer
func _check_depot() -> void:
	main._load_room("depot", "lobby")
	await shot("depot_entry")
	var room: Room3D = main.room
	var p: Martin3D = main.player
	var floor_5 := room._node("floor_5").material_override as StandardMaterial3D
	var dark := floor_5.albedo_texture
	Engine.time_scale = 4.0
	await p.walk_to(room.find_hotspot("switch")["walk"])
	expect(p.position.y == 0.0, "Martin ist unten im Depot")
	Game.fast = true
	await room.use("switch")
	room._flicker = 1000.0       # kein Aussetzer der Röhre während der Prüfung
	room._out = false
	room._show_light()
	expect(room.lit() and floor_5.albedo_texture != dark, "Taster gedrückt: Licht")
	await shot("depot_lit")
	await p.walk_to(room.find_hotspot("shelf_d")["walk"])
	await get_tree().process_frame
	expect(not room.lit() and floor_5.albedo_texture == dark, "Taster losgelassen: dunkel")
	await shot("depot_dark")
	Game.fast = false
	Game.set_flag("switch_taped")
	Game.set_flag("box_found")
	room.refresh()
	for hid in ["box", "switch"]:
		await _check_clickable(hid)
	await _check_box()
	await _check_stairs_floor()
	await p.walk_to(room.find_hotspot("exit")["walk"])
	expect(absf(p.position.y - 1.87) < 0.01, "Martin steht oben auf dem Absatz (%.2f)" % p.position.y)
	await shot("depot_landing")
	Engine.time_scale = 1.0
	Game.reset()
	main.in_game = true


## Hollmanns Kiste in der Nahansicht: öffnen, messen, Zwischenboden, alles darunter ist mit der Maus zu treffen
func _check_box() -> void:
	var room: Room3D = main.room
	Game.fast = true
	await room.use("box")
	await get_tree().physics_frame
	await shot("depot_box_open")
	await room.use_item("box", "caliper")
	await room.use_item("box", "spatula")
	await get_tree().physics_frame
	await get_tree().physics_frame
	await shot("depot_box_finds")
	var hit := {}
	for y in range(4, 768, 10):
		for x in range(4, 1344, 10):
			var hs = room.hotspot_at(Vector2(x, y))
			if hs:
				hit[hs["id"]] = true
	for item in room.FINDS:
		expect(hit.has(item), item + " in der Kiste ist anklickbar")
	expect(room.walk_target(Vector2(300, 600)) == null, "in der Nahansicht läuft Martin nicht")
	for item in room.FINDS:
		await room.use(item)
	expect(not room.in_close_up() and main.player.visible, "Nahansicht schließt, wenn die Kiste leer ist")
	Game.fast = false


## Klicks auf die Treppe gelten dem Boden, nur der Durchgang oben führt hinaus
func _check_stairs_floor() -> void:
	var room: Room3D = main.room
	main.player.position = Vector3(3.1, 0, 6.3)
	room.camera.view(-10.0, 12.0, 3.0)
	room.camera.snap()
	await get_tree().physics_frame
	for step in [2, 5, 8]:
		var p := Vector3(3.5, (step + 1) * Stairs.RISE, 5.5 - (step + 0.5) * Stairs.TREAD)
		var at := room.camera.to_screen(p)
		expect(room.hotspot_at(at) == null, "Stufe %d ist Boden" % step)
		var goal = room.walk_target(at)
		expect(goal != null and absf(goal.z - p.z) < 0.4, "Stufe %d ist als Ziel wählbar" % step)
	await _check_clickable("exit")


## Treppe hinauf und um den Baldachin herum, Leiter, Paneel 4, Stahltür
func _check_altar_room() -> void:
	main._load_room("altar_room", "workshop")
	await main.room.close_entry_door("workshop")
	await shot("altar_entry")
	var room: Room3D = main.room
	var p: Martin3D = main.player
	Engine.time_scale = 4.0
	await p.walk_to(room.find_hotspot("detector")["walk"])
	expect(absf(p.position.y - 2.38) < 0.01, "Martin steht oben auf dem Podest (%.2f)" % p.position.y)
	await shot("altar_top")
	var inside := [true]
	var area := Geometry2D.offset_polygon(room.floor_poly, 0.05)[0]
	var watch := func():
		inside[0] = inside[0] and Geometry2D.is_point_in_polygon(Vector2(p.position.x, p.position.z), area)
	get_tree().process_frame.connect(watch)
	for hid in ["altar", "panel_5", "workshop_door"]:
		await p.walk_to(room.find_hotspot(hid)["walk"])
	get_tree().process_frame.disconnect(watch)
	expect(inside[0], "Martin bleibt auf der Lauffläche")
	expect(p.position.y == 0.0, "Martin ist wieder unten")
	Engine.time_scale = 1.0
	Game.set_flag("ladder_up")
	Game.set_flag("panel_removed")
	room.refresh()
	for hid in ["ladder", "steel_door", "detector", "soot"]:
		await _check_clickable(hid)
	room.camera.view(-70.0, 6.0, 4.0)
	p.position = room.find_hotspot("steel_door")["walk"]
	room.camera.snap()
	await shot("altar_steel_door")
	Game.reset()
	main.in_game = true


## Bahnhof der Innenerde: von der Küche über beide Treppenläufe zur Kantine und zurück, Klick auf eine Fassade bleibt
## unten, Tore der Wetterschleuse in allen Stellungen
func _check_inner_earth_station() -> void:
	main._load_room("inner_earth_station", "train_cabin")
	await shot("station_entry")
	var room: Room3D = main.room
	var p: Martin3D = main.player
	p.position = room.find_hotspot("kitchen_door")["walk"]
	expect(p.position.y == 0.0, "vor der Küche ist der Boden unten")
	Engine.time_scale = 4.0
	var area := Geometry2D.offset_polygon(room.floor_poly, 0.05)[0]
	var worst := [0.0, true]
	var last := [p.position]
	var watch := func():
		var step := Vector2(p.position.x - last[0].x, p.position.z - last[0].z).length()
		worst[0] = maxf(worst[0], absf(p.position.y - last[0].y) - step)
		worst[1] = worst[1] and Geometry2D.is_point_in_polygon(Vector2(p.position.x, p.position.z), area)
		last[0] = p.position
	get_tree().process_frame.connect(watch)
	for goal in [["hydro_door", 2.89], ["canteen_door", 5.78], ["kitchen_door", 0.0]]:
		await p.walk_to(room.find_hotspot(goal[0])["walk"])
		expect(absf(p.position.y - goal[1]) < 0.01, "%s: Höhe %.2f" % [goal[0], p.position.y])
		room.camera.view(0.0, 6.0, 5.0)
		room.camera.snap()
		await shot("station_" + goal[0])
	get_tree().process_frame.disconnect(watch)
	expect(worst[0] < 0.05, "kein Sprung in der Höhe unterwegs (%.2f)" % worst[0])
	expect(worst[1], "Martin bleibt auf der Lauffläche")
	expect(room.floor_point(Vector3(2.0, 0, 8.79)).y == 0.0, "Klick auf die Fassade der Küche: Martin bleibt unten")
	Engine.time_scale = 1.0
	Game.fast = true
	Game.add_item("ladder")
	p.position = Vector3(3.2, 0, 15.6)
	room.camera.view(-90.0, 2.0, 4.5)
	await shot("station_gate_closed")
	await room.press_gate1()
	await shot("station_gate_open")
	await room.use_item("gate", "ladder")
	await room.press_gate1()
	await shot("station_gate_ladder")
	await room.press_gate2()
	expect(room.weather_alarm(), "Wetteralarm")
	await shot("station_alarm")
	await _check_clickable("gate")
	p.position = Vector3(-3.0, 0, 15.0)
	room.camera.view(-14.0, -4.0, 6.0)
	room.camera.snap()
	await shot("station_alarm_hall")
	Game.fast = false
	Game.reset()
	main.in_game = true


## Küche der Innenerde: Kühlschrank verdeckt die Luke vom Herd aus, Koch rührt und kostet, Luke mit und ohne Öl
func _check_inner_earth_kitchen() -> void:
	main._load_room("inner_earth_kitchen", "inner_earth_station")
	await get_tree().create_timer(0.3).timeout
	await shot("kitchen_entry")
	var room: Room3D = main.room
	var p: Martin3D = main.player
	var eyes: Vector3 = room.cook.position + Vector3(0, 1.65, 0)
	var fridge := AABB(Vector3(-2.45, 0, 0), Vector3(1.1, 2.3, 1.42))
	expect(fridge.intersects_segment(eyes, Vector3(-3.25, 1.27, 0.05)) != null, "der Kühlschrank verdeckt die Luke vom Herd aus")
	await _view("walnut_oil", 10.0, 2.0, 3.0)
	await shot("kitchen_work")
	await _view("pots", -50.0, 4.0, 3.2)
	await shot("kitchen_cook")
	room.cook._lift_in = 0.0
	await get_tree().create_timer(1.6).timeout
	await shot("kitchen_taste")
	await _view("cook", -35.0, 0.0, 2.2)
	room.cook.turn_to(p.position)
	room.cook.talking = true
	await get_tree().create_timer(1.6).timeout
	await shot("kitchen_talk")
	room.cook.talking = false
	room.cook.turn_back()
	await _check_put_back(room, p)
	await _view("plate_racks", 180.0, 4.0, 3.0)
	await shot("kitchen_plates")
	await _view("hatch", 12.0, 4.0, 2.2)
	await shot("kitchen_hatch_closed")
	Lift.open_hatch("hydroponics")
	Game.add_item("walnut_oil")
	Game.fast = true
	await room.toggle_hatch()
	await room.put_item("walnut_oil")
	Game.fast = false
	await get_tree().create_timer(0.6).timeout
	expect(not room.is_active("walnut_oil") and room.is_active("cabin"), "Öl in der Kabine, Bord leer")
	await shot("kitchen_hatch_open")
	await _check_clickable("cabin")
	Game.reset()
	main.in_game = true


## Der Gast sitzt und wartet, bestellt (geht zum Automaten), holt sein Tablett und isst; Ablage und Martins Tablett
func _check_inner_earth_canteen() -> void:
	main._load_room("inner_earth_canteen", "inner_earth_station")
	Game.set_flag("canteen_seen")
	await get_tree().create_timer(0.5).timeout
	await shot("canteen_entry")
	var room: Room3D = main.room
	var guest: Npc3D = room.guest
	expect(guest.sitting, "der Gast sitzt")
	await _view("guest", -48.0, 4.0, 2.4)
	await shot("canteen_guest")
	await _view("hatch", 80.0, 6.0, 3.2)
	await shot("canteen_hatch_closed")
	await _view("clock", 0.0, -12.0, 3.0)
	await shot("canteen_clock")
	Game.set_flag("dish_known")
	Game.set_flag("guest_met")
	Lift.put("walnut_oil")
	Lift.put("spatula")
	Lift.put("brush")
	Engine.time_scale = 4.0
	await _view("guest", 30.0, 12.0, 4.5)
	Game.set_flag("guest_state", "ordered")
	Lift.order("guest", "")
	var going := [true]
	(func():
		await room._guest_orders()
		going[0] = false).call()
	await get_tree().create_timer(1.0).timeout
	await shot("canteen_stand_up")
	await get_tree().create_timer(1.0).timeout
	await shot("canteen_guest_walks")
	while going[0]:
		await get_tree().process_frame
	expect(guest.position.distance_to(Vector3(-1.75, 0, 2.66)) < 0.03 and not guest.sitting, "der Gast steht am Automaten")
	await get_tree().create_timer(1.0).timeout
	await shot("canteen_at_slot")
	await _check_clickable("guest")
	going[0] = true
	(func():
		await room.run_here()
		going[0] = false).call()
	while going[0]:
		main.ui.advanced.emit(main.ui._seq)
		await get_tree().process_frame
	Engine.time_scale = 1.0
	expect(guest.sitting and room.guest_state() == "eating", "der Gast isst")
	guest._lift_in = 0.0
	await _view("guest", -48.0, 6.0, 2.2)
	await get_tree().create_timer(0.4).timeout
	await shot("canteen_eats_0")
	await get_tree().create_timer(1.1).timeout
	await shot("canteen_eats_1")
	guest.talking = true
	await get_tree().create_timer(1.0).timeout
	await shot("canteen_eats_talk")
	guest.talking = false
	Game.set_flag("canteen_tray", "better")
	Game.set_flag("canteen_tray_card", "id_card_black")
	room.refresh()
	await _view("hatch", 80.0, 6.0, 1.8)
	await get_tree().create_timer(0.6).timeout
	await shot("canteen_hatch_open")
	Game.reset()
	main.in_game = true


## Luke in der Nahansicht: Knöpfe treffen, Kabine kommt, Inhalt ist zu sehen; eine Bestellung gleitet vorbei; Karte und Farbe auf dem Tisch
func _check_inner_earth_hydroponics() -> void:
	Game.set_flag("hydroponics_seen")
	main._load_room("inner_earth_hydroponics", "inner_earth_station")
	await get_tree().create_timer(0.3).timeout
	await shot("hydro_entry")
	var room: Room3D = main.room
	await _view("table", 0.0, 10.0, 3.0)
	await shot("hydro_table")
	await _view("pool", 0.0, 22.0, 3.0)
	await shot("hydro_pool_back")
	main.player.position = Vector3(-2.2, 0, 4.4)
	room.camera.view(-70.0, 30.0, 3.0)
	room.camera.snap()
	await shot("hydro_pool")
	await _view("ceiling_panels", 0.0, -30.0, 3.5)
	await shot("hydro_ceiling")
	await _view("side_rack", -60.0, 6.0, 3.4)
	await shot("hydro_racks")
	await _view("racks", -20.0, -10.0, 2.6)
	await shot("hydro_flap")
	await _view("door", 60.0, 4.0, 3.0)
	await shot("hydro_door")
	main.player.position = Vector3(-3.0, 0, 5.6)
	room.camera.view(140.0, 8.0, 3.6)
	room.camera.snap()
	await shot("hydro_front")
	var way := room.way(Vector2(-3.0, 5.0), Vector2(3.0, 5.0))
	expect(way.size() == 3 and way[0].y < 1.75, "der Weg führt hinten um das Becken")
	await _view("hatch", 12.0, 4.0, 2.4)
	await shot("hydro_hatch")
	expect(not room.is_active("btn_canteen") and room.is_active("button_plate"), "Knöpfe aus der Ferne: die ganze Tafel")
	await _check_clickable("button_plate")
	await _check_clickable("hatch")
	await _run_through(func(): await room.enter_hatch_view())
	expect(room.in_close_up(), "Nahansicht der Luke")
	await get_tree().physics_frame
	for hid in ["btn_canteen", "btn_hydroponics", "btn_kitchen", "hatch", "display", "alarm_lamp"]:
		var hs = room.hotspot_at(room.camera.to_screen(room._things[hid]["center"]))
		expect(hs != null and hs["id"] == hid, "%s in der Nahansicht zu treffen" % hid)
	await shot("hydro_near_empty")
	await _run_through(func(): await room.press("hydroponics"))
	expect(room._node("tool_cabin").visible, "die Kabine steht hinter dem Fenster")
	await shot("hydro_near_cabin")
	await _run_through(func(): await room.toggle_hatch())
	Game.add_item("walnut_oil")
	Game.add_item("masking_tape")
	await _run_through(func(): await room.put_item("walnut_oil"))
	await _run_through(func(): await room.put_item("masking_tape"))
	await get_tree().create_timer(0.6).timeout
	expect(room.hotspot_at(room.camera.to_screen(room._things["cabin"]["center"]))["id"] == "cabin", "offene Kabine zu treffen")
	await shot("hydro_near_open")
	Lift.order("guest", "")
	var seen := [0.0]
	var watch := func():
		if room._riding and room.display.text == "418,9 g" and absf(room._node("tool_cabin").position.y - room._cabin_y - 0.2) < 0.05:
			seen[0] += 1
			if seen[0] == 1:
				await shot("hydro_near_order")
	get_tree().process_frame.connect(watch)
	await _run_through(func(): await room.toggle_hatch(), 1.0)
	get_tree().process_frame.disconnect(watch)
	expect(seen[0] > 2, "Tablett, Karte und Gewicht gleiten sichtbar am Fenster vorbei")
	expect(Game.flag("weighed_black") and not room._node("tool_cabin").visible, "Bestellung ist durch")
	expect("walnut_oil" in Game.value("canteen_shelf", []), "der Automat hat die Kabine ausgeräumt")
	room.leave_close_up()
	expect(room.is_active("table") and not room.is_active("btn_kitchen"), "zurück im Raum")
	Game.set_flag("paint", "coal")
	Game.set_flag("card_drying")
	room.refresh()
	await _view("table", 0.0, 24.0, 1.9)
	await shot("hydro_table_card")
	Game.reset()
	main.in_game = true


## Hotspot unter dem Punkt p des Raums
func _hit(p: Vector3) -> String:
	await get_tree().physics_frame
	var hs = main.room.hotspot_at(main.room.camera.to_screen(p))
	return hs["id"] if hs else ""


func _check_inner_earth_air_shaft() -> void:
	Game.set_flag("air_shaft_seen")
	main._load_room("inner_earth_air_shaft", "inner_earth_station")
	var room: Room3D = main.room
	await get_tree().create_timer(0.8).timeout
	await shot("shaft_start")
	expect(await _hit(Vector3(-0.8, 3.33, 0.33)) == "upper_duct", "Kanalwand anzuklicken")
	expect(await _hit(Vector3(0.2, 2.97, 0)) == "flap", "Klappe vom Bahnhof aus anzuklicken")
	expect(await _hit(Vector3(2.09, 3.4, 0.1)) == "riser", "Steigschacht vom Bahnhof aus anzuklicken")
	room.camera.view(90.0, 4.0, 0.0)
	room.camera.snap()
	await shot("shaft_station")
	expect(await _hit(Vector3(-2.7, 3.32, -0.1)) == "station_grille", "Gitter zum Bahnhof anzuklicken")
	await _run_through(func(): await room.crawl_to("flap"))
	await get_tree().create_timer(0.8).timeout
	await shot("shaft_flap")
	expect(await _hit(Vector3(0.05, 2.9, 0)) == "flap", "Klappe anzuklicken")
	# hinunter: unterwegs an den Sprossen
	var climb := func(): await room.crawl_to("bottom")
	climb.call()
	await get_tree().create_timer(3.4).timeout
	await shot("shaft_climb")
	while room.spot() != "bottom":
		main.ui.advanced.emit(main.ui._seq)
		await get_tree().process_frame
	await get_tree().create_timer(0.8).timeout
	await shot("shaft_cook")
	await _measure("Rost ohne Dunst")
	expect(await _hit(Vector3(3.15, -1.2, 0.35)) == "cook", "Koch durch den Rost anzuklicken")
	expect(await _hit(Vector3(3.93, -1.9, -0.72)) == "hood_grating", "Rost anzuklicken")
	await _run_through(func(): await room.use("hood_grating"))
	expect(room.spot() == "bottom", "ohne Dunst nicht über den Rost")
	room.camera.view(-90.0, 4.0, 0.0)
	room.camera.snap()
	await shot("shaft_ahead")
	expect(await _hit(Vector3(6.05, 0.32, 0.03)) == "end_grille", "Gitter am Ende anzuklicken")
	# vom Maschinenraum her genauso
	main._load_room("inner_earth_air_shaft", "inner_earth_machine_room")
	room = main.room
	await get_tree().create_timer(0.5).timeout
	await shot("shaft_back")
	await _run_through(func(): await room.use("riser"))
	expect(room.spot() == "end", "ohne Dunst auch vom Maschinenraum her nicht über den Rost")
	room.camera.view(-90.0, 0.0, 0.0)
	room.camera.snap()
	await shot("shaft_end_closed")
	Game.set_flag("machine_grille_open")
	room.refresh()
	await shot("shaft_end")
	# Wetteralarm: Dampf quillt durch den Rost, der Koch ist nicht zu sehen
	Game.set_flag("gate1", "on_ladder")
	Game.set_flag("ladder_in_gate")
	Game.set_flag("gate2_open")
	Game.set_flag("shaft_pos", "bottom")
	main._load_room("inner_earth_air_shaft", "")
	room = main.room
	await get_tree().create_timer(2.5).timeout
	await shot("shaft_haze")
	await _measure("Rost bei Dunst")
	room.camera.view(-90.0, 6.0, 0.0)
	room.camera.snap()
	await shot("shaft_haze_ahead")
	room.camera.view(-90.0, 50.0, 0.0)
	room.camera.snap()
	expect(await _hit(Vector3(3.15, -1.2, 0.35)) == "hood_grating", "bei Dunst ist der Koch nicht anzuklicken")
	await _run_through(func(): await room.crawl_to("end"))
	expect(room.spot() == "end", "bei Dunst über den Rost")
	await _run_through(func(): await room.crawl_to("station"))
	expect(room.spot() == "station", "zurück bis zum Bahnhof")
	Game.reset()
	main.in_game = true


## Bilder je Sekunde an der jetzigen Stelle
func _measure(what: String) -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var t0 := Time.get_ticks_usec()
	for i in 60:
		await get_tree().process_frame
	print("%s: %d Bilder/s" % [what, 60e6 / (Time.get_ticks_usec() - t0)])
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)


func _check_inner_earth_machine_room() -> void:
	Game.set_flag("machine_room_seen")
	Game.set_flag("machine_grille_open")
	main._load_room("inner_earth_machine_room", "inner_earth_air_shaft")
	await get_tree().create_timer(0.8).timeout
	await shot("machine_entry")
	var room: Room3D = main.room
	await _view("bench", -10.0, 8.0, 3.0)
	await shot("machine_bench")
	main.player.position = Vector3(-1.2, 0, 2.6)
	room.camera.view(22.0, -14.0, 3.4)
	room.camera.snap()
	await get_tree().physics_frame
	await shot("machine_grille")
	var over = room.hotspot_at(room.camera.to_screen(room._things["grille"]["node"].to_global(Vector3(0, 0.3, 0))))
	expect(over != null and over["id"] in ["grille", "duct"], "Gitter am Kanal zu treffen")
	await _view("door", 60.0, 4.0, 3.0)
	await shot("machine_door")
	await _view("switchgear", -70.0, 6.0, 3.2)
	await shot("machine_switchgear")
	await _view("relief", 180.0, 4.0, 3.6)
	await shot("machine_relief")
	main.player.position = Vector3(0.6, 0, 3.4)
	room.camera.view(0.0, 8.0, 3.8)
	room.camera.snap()
	await shot("machine_drives")
	await _view("left_drive", 10.0, 6.0, 2.4)
	await shot("machine_running")
	await _view("middle_drive", -18.0, 8.0, 2.8)
	await shot("machine_middle")
	for hid in ["middle_drive", "tag", "cover"]:
		await _check_clickable(hid)
	expect(not room.is_active("drum"), "der Ring ist nur in der Nahansicht anzuklicken")
	# geschlossenes Gehäuse: Mit einem Gegenstand geht erst die Tür auf
	Game.set_flag("cover_closed")
	room.refresh()
	await get_tree().create_timer(0.7).timeout
	await shot("machine_closed")
	await _run_through(func(): await room.use_item("middle_drive", "spatula"))
	expect(not Game.flag("cover_closed") and room.in_close_up(), "Tür auf, dann Nahansicht")
	await get_tree().create_timer(0.6).timeout
	for hid in ["drum", "holder", "grating", "button", "tag"]:
		var hs = room.hotspot_at(room.camera.to_screen(room._things[hid]["center"]))
		expect(hs != null and hs["id"] == hid, "%s in der Nahansicht zu treffen, nicht %s" % [hid, hs["id"] if hs else "nichts"])
	await shot("machine_near_empty")
	for item in ["emery_cloth", "spare_brush", "evidence_bag", "masking_tape"]:
		Game.add_item(item)
	await _run_through(func(): await room.use_item("drum", "emery_cloth"))
	await _run_through(func(): await room.use_item("holder", "spare_brush"))
	await shot("machine_near_ready")
	var home: Vector3 = room._node("tool_brush").position
	var turned := [false]
	get_tree().create_timer(2.5).timeout.connect(func():
		turned[0] = room._turning and room._dust.emitting and absf(room._node("drum").rotation.z) > 1.0
		shot("machine_near_turning"))
	await _run_through(func(): await room.turn(), 1.0)
	expect(turned[0], "der Ring dreht sich, Staub rieselt")
	expect(room._node("tool_brush").position.distance_to(home) > 0.04, "die Bürste ist kürzer geworden")
	expect(Game.flag("dust_lost") and room._node("tool_dust_lost").visible, "ohne Tütchen: Staub in der Wanne")
	await get_tree().create_timer(0.8).timeout
	await shot("machine_near_lost")
	Game.add_item("spare_brush")
	await _run_through(func(): await room.use_item("holder", "spare_brush"))
	await _run_through(func(): await room.use_item("grating", "evidence_bag"))
	await shot("machine_near_bag")
	await _run_through(func(): await room.turn())
	expect(room.bag() == "full" and room._node("tool_bag_full").visible, "Staub im Tütchen")
	await shot("machine_near_full")
	room.leave_close_up()
	expect(room.is_active("middle_drive") and not room.is_active("holder"), "zurück im Raum")
	Game.set_flag("drawer_open")
	room.refresh()
	await get_tree().create_timer(0.6).timeout
	await _view("drawer", -55.0, 34.0, 2.2)
	await shot("machine_drawer")
	Game.reset()
	main.in_game = true


## Führt eine Aktion aus und klickt dabei alle Texte weiter
func _run_through(action: Callable, speed := 4.0) -> void:
	Engine.time_scale = speed
	var going := [true]
	(func():
		await action.call()
		going[0] = false).call()
	while going[0]:
		main.ui.advanced.emit(main.ui._seq)
		await get_tree().process_frame
	Engine.time_scale = 1.0


## Martin trägt das Öl von der Tür zurück aufs Bord
func _check_put_back(room: Room3D, p: Martin3D) -> void:
	var oil := room._node("tool_walnut_oil")
	var home := oil.global_transform
	Game.add_item("walnut_oil")
	room.refresh()
	await _view("door", 20.0, 0.0, 2.6)
	var done := [false]
	var run := func():
		await room.put_back("walnut_oil", room.OIL_GRIP)
		done[0] = true
	run.call()
	await get_tree().create_timer(1.2).timeout
	expect(oil.is_visible_in_tree() and p.hand.is_ancestor_of(oil), "Martin trägt das Öl in der Hand")
	await shot("kitchen_oil_carry")
	var shots := 0
	for i in 200:
		if done[0]:
			break
		await get_tree().create_timer(0.1).timeout
		if not p._walking and shots < 4 and i % 4 == 0:
			shots += 1
			await shot("kitchen_oil_put_%d" % shots)
	expect(done[0] and oil.global_transform.is_equal_approx(home), "Öl steht wieder an seinem Platz")
	expect(room.is_active("walnut_oil") and not Game.has("walnut_oil"), "Öl wieder auf dem Bord zu nehmen")


## Martin steht am Laufpunkt des Hotspots, Kamera aus der angegebenen Richtung
func _view(hid: String, yaw: float, pitch: float, dist: float) -> void:
	main.player.position = main.room.find_hotspot(hid)["walk"]
	main.room.face_hotspot(main.room.find_hotspot(hid), true)
	main.room.camera.view(yaw, pitch, dist)
	main.room.camera.snap()
	await get_tree().physics_frame


func _check_workshop() -> void:
	main._load_room("workshop", "lobby")
	expect(absf(main.room._door_leaf("lobby_door").rotation.y) > 1.3, "Tür zur Lobby steht beim Hereinkommen offen")
	await shot("workshop_entry")
	await main.room.close_entry_door("lobby")
	await get_tree().create_timer(1.1).timeout
	expect(absf(main.room._door_leaf("lobby_door").rotation.y) < 0.01, "Tür zur Lobby fällt zu")
	main.act(main.room.find_hotspot("bench"), "look")
	await get_tree().create_timer(0.8).timeout
	expect(main.ui.line.visible and main.ui.line.text == "Meine Werkbank.", "Untertitel beim Ansehen")
	await shot("workshop_look")
	while main.busy:
		await get_tree().process_frame
	Engine.time_scale = 4.0
	for item in main.room.TOOLS:
		var hs = main.room.find_hotspot(item)
		await main.act(hs, "use")
		expect(Game.has(item) and Game.flag("took_" + item), "%s wurde nicht genommen" % item)
		expect(not main.room._things[item]["node"].visible and not main.room.is_active(item), "%s ist noch zu sehen" % item)
	await shot("workshop_empty")
	var saved: Vector2 = main.room.saved_position()
	main._load_room("workshop", "", saved)
	# Standpunkte zum Greifen liegen knapp neben der Lauffläche, geladen wird auf ihrem Rand
	expect(main.room.saved_position().distance_to(main.room.clamp_to_floor(saved)) < 0.01, "Speicherpunkt")
	for door in [["lobby_door", "lobby"], ["altar_door", "altar_room"]]:
		main._load_room("workshop", "")
		var widest := [0.0]
		var leaf: Node3D = main.room._door_leaf(door[0])
		var watch := func(): widest[0] = maxf(widest[0], absf(leaf.rotation.y))
		get_tree().process_frame.connect(watch)
		await main.act(main.room.find_hotspot(door[0]), "use")
		get_tree().process_frame.disconnect(watch)
		expect(widest[0] > 1.3, "%s ging nicht auf (%.2f)" % [door[0], widest[0]])
		expect(Game.room_id == door[1], "%s führt nach %s" % [door[0], door[1]])
		await shot("after_" + door[0])
	Engine.time_scale = 1.0
	await _check_preload()


## Scheibenhalle: Ansichten rundum, Klickflächen, Zeitkammer als Nahansicht
func _check_inner_earth_disc_hall() -> void:
	Game.reset()
	main._load_room("inner_earth_disc_hall", "")
	var room: Room3D = main.room
	await get_tree().create_timer(0.5).timeout
	await shot("disc_wide")
	await _measure("Scheibenhalle weit")
	await _run_through(func(): await room.on_enter(""))
	expect(room.camera.target == main.player, "nach dem ersten Satz folgt die Kamera Martin")
	for v: Array in [["view", room.VIEW], ["out", [180.0, 4.0, 5.0]], ["right", [255.0, 8.0, 10.0]], ["back", [20.0, 5.0, 9.0]],
			["down", [110.0, 40.0, 9.0]], ["up", [110.0, -20.0, 5.0]]]:
		room.camera.view(v[1][0], v[1][1], v[1][2])
		room.camera.snap()
		await get_tree().create_timer(0.3).timeout
		await shot("disc_" + v[0])
		await _measure("Scheibenhalle " + v[0])
	room.camera.view(room.VIEW[0], room.VIEW[1], room.VIEW[2])
	room.camera.snap()
	await get_tree().physics_frame
	var hs = room.hotspot_at(Vector2(150, 330))
	expect(hs != null and hs["id"] == "discs", "die Scheiben sind links vom Podest anzuklicken")
	expect(not room.is_active("display"), "die Anzeige ist nur in der Nahansicht anzuklicken")
	Game.set_flag("time_chamber_seen")
	await room.look_window()
	await get_tree().create_timer(0.3).timeout
	await shot("disc_chamber")
	for hid in room.IN_CHAMBER:
		var at: Vector2 = room.camera.to_screen(room._things[hid]["center"])
		expect(Rect2(0, 0, 1344, 768).has_point(at), "%s liegt in der Nahansicht außerhalb des Bilds" % hid)
	room.leave_close_up()


## Werkstor: Ansichten, Nahansichten von Tafel, Sprengplan und Sprengstoffbuch, Tafel vor und nach der Rettung
func _check_abc_station() -> void:
	main._load_room("abc_station", "train_cabin")
	var room: Room3D = main.room
	await get_tree().create_timer(0.3).timeout
	await shot("abc_arrive")
	for v in [["wide", 0.5, 9.0, 0.0, -6.0, 8.0], ["gate", -0.4, 1.2, 12.0, 6.0, 5.0], ["doors", 4.1, 1.6, -14.0, 4.0, 5.0],
			["bunker", 9.2, 4.3, 16.0, 6.0, 4.6], ["lock", -5.6, 11.8, 70.0, 5.0, 6.0], ["front", 2.0, 6.0, 175.0, 3.0, 5.0],
			["carts", -4.6, 6.0, 40.0, 10.0, 4.5], ["high", 1.0, 5.0, 20.0, 40.0, 8.0]]:
		main.player.position = room.floor_point(Vector3(v[1], 0, v[2]))
		main.player.set_yaw(180.0)
		room.camera.view(v[3], v[4], v[5])
		room.camera.snap()
		await get_tree().create_timer(0.3).timeout
		await shot("abc_" + v[0])
		await _measure("Werkstor " + v[0])
	for flag in ["blast_plan_seen", "board_zero_seen"]:
		Game.set_flag(flag)
	for hid: String in room.VIEWS:
		await room.look_near(hid)
		expect(main.player.position.distance_to(room.find_hotspot(hid)["walk"]) < 0.05, "Martin geht vor der Nahansicht von %s erst hin" % hid)
		await get_tree().create_timer(0.3).timeout
		await shot("abc_near_" + hid)
		for other in ["board", "blast_plan", "ledger", "gate"]:
			expect(room.is_active(other) == (other == hid and hid != "blast_plan"), "%s in der Nahansicht von %s" % [other, hid])
		for part: String in (room.PLAN_PARTS.keys() if hid == "blast_plan" else [hid]):
			var hs = room.hotspot_at(room.camera.to_screen(room._things[part]["center"]))
			expect(hs != null and hs["id"] == part, "%s ist in der Nahansicht anzuklicken" % part)
		room.leave_close_up()
	expect(room._node("tool_counter").visible and not room._node("tool_counter_zero").visible, "Tafel steht auf 4.012")
	Game.set_flag("board_zero")
	room.refresh()
	expect(room._node("tool_counter_zero").visible and not room._node("tool_counter").visible, "Tafel steht auf 0")
	await room.look_near("board")
	await get_tree().create_timer(0.3).timeout
	await shot("abc_near_board_zero")
	room.leave_close_up()


## Werkstatt der ABC GmbH: Ansichten, Ladegerät hinter der Klickfläche des Regals, Kowalke holt den Schlauch und geht mit dem
## Salz hinaus (in Echtzeit, die Wege führen durch die Türen)
func _check_abc_workshop() -> void:
	main._load_room("abc_workshop", "abc_station")
	var room: Room3D = main.room
	Game.set_flag("abc_workshop_seen")
	Game.set_flag("battery_at", 0)
	Game.set_flag("abc_visits", 0)
	room.refresh()
	for v in [["wide", 0.0, 5.6, 0.0, 6.0, 4.5], ["coffee", -1.4, 1.6, 10.0, 8.0, 2.4], ["shelf", 0.3, 1.0, 0.0, 6.0, 2.0],
			["bench", 1.2, 4.0, -50.0, 10.0, 2.6], ["sink", -1.6, 2.6, 80.0, 8.0, 2.6], ["store_door", 1.6, 5.0, -80.0, 6.0, 3.0],
			["front", 0.0, 3.0, 175.0, 6.0, 2.4], ["roof", 0.0, 5.0, 10.0, -18.0, 4.0]]:
		main.player.position = room.floor_point(Vector3(v[1], 0, v[2]))
		main.player.set_yaw(180.0)
		room.camera.view(v[3], v[4], v[5])
		room.camera.snap()
		await get_tree().create_timer(0.3).timeout
		await shot("abcw_" + v[0])
		await _measure("Werkstatt ABC " + v[0])
	for hid in ["charger", "shelf", "duct_tape"]:
		await _check_clickable(hid)
	expect(room._node("tool_led_red").visible and not room._node("tool_led_green").visible, "Akku lädt: Leuchte rot")
	Game.set_flag("abc_visits", 1)
	room.refresh()
	expect(room._node("tool_led_green").visible and not room._node("tool_led_red").visible, "Akku voll: Leuchte grün")
	main.player.position = room.find_hotspot("kowalke")["walk"]
	room.camera.view(-30.0, 8.0, 2.4)
	room.camera.snap()
	await get_tree().create_timer(0.3).timeout
	await shot("abcw_kowalke")
	Engine.time_scale = 2.0
	var hose: MeshInstance3D = room.kowalke.parts["Kowalke_Hose"]
	var done := [false]
	(func(): await room.fetch_hose(); done[0] = true).call()
	var seen_hose := false
	var i := 0
	while not done[0]:
		await get_tree().create_timer(1.0).timeout
		await shot("abcw_hose_%02d" % i)
		i += 1
		seen_hose = seen_hose or (hose.visible and room.kowalke.visible)
	expect(seen_hose and not hose.visible and Game.flag("hose_fetched"), "Kowalke bringt den Schlauch")
	expect(room.kowalke.position.distance_to(Vector3(room.KOWALKE_AT.x, 0, room.KOWALKE_AT.y)) < 0.05, "Kowalke steht wieder an der Werkbank")
	done[0] = false
	(func(): await room.start_rig(); done[0] = true).call()
	i = 0
	while not done[0]:
		await get_tree().create_timer(1.0).timeout
		await shot("abcw_salt_%02d" % i)
		i += 1
	Engine.time_scale = 1.0
	expect(Abc.rig() == "running" and not room.is_active("kowalke"), "Kowalke ist an der Bohrung")
	Game.reset()
	main.in_game = true


## Materiallager: Ansichten, hinter dem Gitter ist alles anzuklicken, Fass in der Nahansicht, Schlauch und Säcke fehlen später
func _check_abc_store() -> void:
	main._load_room("abc_store", "abc_workshop")
	var room: Room3D = main.room
	for v in [["wide", 0.0, 4.0, 0.0, 6.0, 4.0], ["shelf", -1.4, 0.9, 0.0, 14.0, 1.6], ["cage", 1.0, 2.4, 0.0, 6.0, 2.2],
			["door", -1.4, 3.2, 90.0, 8.0, 2.6], ["front", 0.0, 3.0, 175.0, 8.0, 2.0]]:
		main.player.position = room.floor_point(Vector3(v[1], 0, v[2]))
		main.player.set_yaw(180.0)
		room.camera.view(v[3], v[4], v[5])
		room.camera.snap()
		await get_tree().create_timer(0.3).timeout
		await shot("abcs_" + v[0])
		await _measure("Materiallager " + v[0])
	for hid in ["fuses", "hoses", "barrel", "pallet", "padlock", "grille", "shelf"]:
		await _check_clickable(hid)
	await room._look_at_barrel()
	await get_tree().create_timer(0.3).timeout
	await shot("abcs_near_barrel")
	expect(room.in_close_up() and room.is_active("barrel") and not room.is_active("grille"), "Nahansicht des Fasses")
	room.leave_close_up()
	Game.set_flag("hose_fetched")
	Game.set_flag("rig", "running")
	room.refresh()
	expect(not room._node("tool_hose").visible and not room._node("tool_salt").visible, "Schlauch und zwei Säcke fehlen")
	main.player.position = room.floor_point(Vector3(0.6, 0, 2.6))
	room.camera.snap()
	await get_tree().create_timer(0.3).timeout
	await shot("abcs_taken")
	Game.reset()
	main.in_game = true


func _check_abc_machine_hall() -> void:
	main._load_room("abc_machine_hall", "abc_station")
	var room: Room3D = main.room
	for v in [["enter", -6.4, 16.0, -32.0, 6.0, 3.3], ["wide", -3.0, 18.0, -20.0, 8.0, 7.0], ["rig", -1.5, 14.9, -40.0, 4.0, 5.0],
			["wheel", 0.5, 2.0, 0.0, -8.0, 7.0], ["gate", -5.0, 14.5, 70.0, 8.0, 5.0], ["supply", 4.6, 18.6, -40.0, 8.0, 3.6],
			["tank", 5.6, 15.4, -10.0, 16.0, 3.0], ["back", 0.0, 5.0, 175.0, 8.0, 5.0], ["roof", -2.0, 12.0, -30.0, -25.0, 5.0]]:
		main.player.position = room.floor_point(Vector3(v[1], 0, v[2]))
		main.player.set_yaw(150.0)
		room.camera.view(v[3], v[4], v[5])
		room.camera.snap()
		await get_tree().create_timer(0.3).timeout
		await shot("abch_" + v[0])
		await _measure("Maschinenhalle " + v[0])
	for hid in ["ring", "bomb", "cutter", "cores", "rig", "standpipe", "tank", "sacks", "supply", "phone"]:
		await _check_clickable(hid)
	expect(room._node("tool_lamp_red").visible and room._node("tool_mud_thick").visible and not room.kowalke.visible, "Bohrung steht: rot, dicker Schlamm")
	await room.look_cores()
	await get_tree().create_timer(0.3).timeout
	await shot("abch_near_cores")
	expect(room.in_close_up() and room.is_active("cores") and not room.is_active("gate"), "Nahansicht der Bohrkerne")
	room.leave_close_up()
	# Winde
	main.player.position = room.find_hotspot("supply")["walk"]
	main.player.face(room._things["supply"]["center"], true)
	room.camera.view(-60.0, 8.0, 3.2)
	room.camera.snap()
	room._wind(room.CAPSULE_DOWN)
	for i in 3:
		await get_tree().create_timer(1.1).timeout
		await shot("abch_winch_%d" % i)
	await get_tree().create_timer(2.5).timeout
	expect(is_equal_approx(room._node("tool_capsule").position.y, room.CAPSULE_DOWN), "Kapsel ist unten")
	# Bohrung läuft
	Game.set_flag("rig", "running")
	Game.set_flag("abc_hall_seen")
	await room.on_enter("abc_station")
	room.refresh()
	expect(room._node("tool_lamp_green").visible and room._node("tool_mud_thin").visible and room.kowalke.visible, "Bohrung läuft: grün, dünner Schlamm, Kowalke")
	var turned: float = room._node("tool_rod").rotation.y
	await get_tree().create_timer(0.3).timeout
	expect(room._node("tool_rod").rotation.y != turned, "Gestänge dreht sich")
	main.player.position = room.find_hotspot("kowalke")["walk"]
	main.player.face(room.kowalke.position, true)
	room.camera.view(-35.0, 8.0, 3.4)
	room.camera.snap()
	await get_tree().create_timer(0.3).timeout
	await shot("abch_kowalke")
	await _measure("Maschinenhalle Kowalke")
	for hid in ["kowalke", "standpipe", "rig"]:
		await _check_clickable(hid)
	# Bohrung durch: Bombe am Seil, Lehrring, Einfahrt
	Game.set_flag("rooms_entered", int(Game.value("rooms_entered", 0)) + 1)
	room.refresh()
	expect(room._node("tool_bomb_hanging").visible and not room._node("tool_bomb").visible and not room._node("tool_rod").visible, "Bombe hängt über dem Rohr")
	main.player.position = room.find_hotspot("bomb_hanging")["walk"]
	main.player.face(room._things["bomb_hanging"]["center"], true)
	room.camera.view(-25.0, 4.0, 4.5)
	room.camera.snap()
	await get_tree().create_timer(0.3).timeout
	await shot("abch_through")
	await _check_clickable("bomb_hanging")
	main.player.position = room.find_hotspot("ring")["walk"]
	room.camera.view(60.0, 8.0, 3.0)
	room.camera.snap()
	var done := [false]
	(func(): await room.through_ring("[Martin zwängt sich durch den Ring.]"); done[0] = true).call()
	await get_tree().create_timer(0.5).timeout
	await shot("abch_ring_text")
	while main.ui.fade.color.a < 1.0:      # hängt es hier, greift das Zeitlimit
		await get_tree().process_frame
	while main.ui.fade.color.a > 0.0:
		await get_tree().process_frame
	await get_tree().create_timer(1.2).timeout
	await shot("abch_shake_off")
	while not done[0]:
		await get_tree().process_frame
	done[0] = false
	(func(): await room._sink(); done[0] = true).call()
	var i := 0
	while not done[0]:
		await get_tree().create_timer(1.3).timeout
		await shot("abch_sink_%02d" % i)
		i += 1
	expect(main.ui.fade.color.a == 1.0 and room.camera.current, "Einfahrt endet schwarz")
	main.ui.fade.color.a = 0.0
	main.player.show()
	Game.reset()
	main.in_game = true


func _check_abc_payroll_office() -> void:
	main._load_room("abc_payroll_office", "abc_station")
	var room: Room3D = main.room
	for v in [["wide", -0.2, 3.9, 0.0, 6.0, 3.4], ["counter", -0.45, 2.9, 0.0, 10.0, 1.9], ["boss", 1.9, 1.6, 0.0, 6.0, 2.6],
			["door", -1.4, 4.0, 80.0, 6.0, 2.8], ["front", 0.4, 3.4, 170.0, 8.0, 2.0]]:
		main.player.position = room.floor_point(Vector3(v[1], 0, v[2]))
		main.player.set_yaw(180.0)
		room.camera.view(v[3], v[4], v[5])
		room.camera.snap()
		await get_tree().create_timer(0.3).timeout
		await shot("abcp_" + v[0])
		await _measure("Lohnbüro " + v[0])
	for hid in ["siebert", "typewriter", "pencil_holder", "binders", "board", "notice", "manager_door", "plant", "door"]:
		await _check_clickable(hid)
	expect(not room._node("tool_report").visible and room._node("manager_door").rotation.y == 0.0, "vor der Rettung: keine Anzeige, Tür zu")
	for hid in ["board", "notice"]:
		await room._look_near(hid)
		await get_tree().create_timer(0.3).timeout
		await shot("abcp_near_" + hid)
		expect(room.in_close_up() and room.is_active(hid) and not room.is_active("siebert"), "Nahansicht " + hid)
		room.leave_close_up()
	# Siebert tippt, stempelt und legt den Schein in die Durchreiche
	main.player.position = room.floor_point(Vector3(0.35, 0, 2.95))
	room.camera.view(8.0, 6.0, 1.8)
	room.camera.snap()
	room._write_slip()
	await get_tree().create_timer(2.0).timeout
	await shot("abcp_typing")
	expect(room._node("tool_slip").visible, "Schein in der Maschine")
	while not room.siebert.parts["Siebert_Stamp"].visible:
		await get_tree().process_frame
	await get_tree().create_timer(0.8).timeout
	await shot("abcp_stamp")
	while not room._node("tool_slip_tray").visible:
		await get_tree().process_frame
	await shot("abcp_tray")
	expect(not room._node("tool_slip_desk").visible and not room._node("tool_slip_stamped").visible and not room.siebert.parts["Siebert_Stamp"].visible, "Schein nur noch in der Durchreiche")
	# Stiftehalter gegen Becher
	expect(room._node("tool_pencil_holder").visible and not room._node("tool_pencil_cup").visible, "Bleistifte in der leeren Rolle")
	await shot("abcp_pencils_roll")
	Game.add_item("cup")
	await room._swap_pencil_holder()
	await shot("abcp_pencils_cup")
	expect(room._node("tool_pencil_cup").visible and not room._node("tool_pencil_holder").visible and Game.has("tape_core"), "Bleistifte im Becher")
	await _check_clickable("pencil_holder")
	Game.set_flag("rescued")
	room.refresh()
	expect(room._node("tool_report").visible and room._node("manager_door").rotation.y < -1.0, "nach der Rettung: Anzeige liegt da, Tür offen")
	await _check_clickable("tool_report")
	await room._look_near("tool_report")
	await get_tree().create_timer(0.3).timeout
	await shot("abcp_near_report")
	room.leave_close_up()
	main.player.position = room.floor_point(Vector3(1.9, 0, 2.2))
	room.camera.view(0.0, 6.0, 2.6)
	room.camera.snap()
	await get_tree().create_timer(0.3).timeout
	await shot("abcp_open")
	Game.reset()
	main.in_game = true


func _check_abc_manager_office() -> void:
	Game.set_flag("rescued")
	Game.set_flag("manager_office_seen")
	main._load_room("abc_manager_office", "abc_payroll_office")
	var room: Room3D = main.room
	for v in [["wide", 0.0, 4.0, 0.0, 7.0, 3.6], ["talk", -0.85, 2.75, 8.0, 8.0, 2.0], ["door", -1.0, 3.0, 78.0, 6.0, 2.8],
			["right", 1.2, 3.0, -50.0, 8.0, 2.8], ["front", 0.3, 3.2, 172.0, 8.0, 2.2]]:
		main.player.position = room.floor_point(Vector3(v[1], 0, v[2]))
		main.player.set_yaw(180.0)
		room.camera.view(v[3], v[4], v[5])
		room.camera.snap()
		await get_tree().create_timer(0.3).timeout
		await shot("abcb_" + v[0])
		await _measure("Brenners Büro " + v[0])
	room.brenner.talking = true
	main.player.position = room.floor_point(Vector3(-0.85, 0, 2.75))
	room.camera.view(8.0, 6.0, 1.6)
	room.camera.snap()
	for i in 3:
		await get_tree().create_timer(0.9).timeout
		await shot("abcb_speech_%d" % i)
	room.brenner.talking = false
	for hid in ["brenner", "photo", "mine_map", "phone", "samples", "coat_rack", "sofa", "door"]:
		await _check_clickable(hid)
	room.enter_close_up(Transform3D(Basis.IDENTITY, room.PHOTO_VIEW[0]).looking_at(room.PHOTO_VIEW[1]))
	await get_tree().create_timer(0.3).timeout
	await shot("abcb_photo")
	expect(room.is_active("photo") and not room.is_active("brenner"), "Nahansicht des Fotos")
	room.leave_close_up()
	Game.reset()
	main.in_game = true


## Bahnhof von Area 52: Ansichten, Klickflächen, Nahansicht der Anzeige, Treppe, Kolonie fliegt auf und ist danach wieder weg
func _check_area_52_station() -> void:
	Game.set_flag("a52_arrived")
	main._load_room("area_52_station", "train_cabin")
	var room: Room3D = main.room
	await get_tree().create_timer(0.3).timeout
	await shot("a52s_arrive")
	for v in [["wide", 0.8, 7.0, -6.0, 0.0, 6.0], ["booth", -0.55, 3.1, 12.0, 4.0, 3.0], ["gate", 2.2, -1.1, -5.0, 6.0, 4.0],
			["lock", -5.0, 6.2, 75.0, 0.0, 6.0], ["stairs", 6.3, 5.5, -10.0, 5.0, 5.0], ["down", 6.3, 5.0, 160.0, 12.0, 3.5],
			["front", 0.0, 4.0, 175.0, 8.0, 6.0], ["high", 0.8, 6.0, 20.0, 40.0, 8.0], ["up", 2.2, 3.0, 0.0, -16.0, 4.0]]:
		main.player.position = room.floor_point(Vector3(v[1], 0, v[2]))
		main.player.set_yaw(180.0)
		room.camera.view(v[3], v[4], v[5])
		room.camera.snap()
		await get_tree().create_timer(0.3).timeout
		await shot("a52s_" + v[0])
		await _measure("Bahnhof Area 52 " + v[0])
	for hid in ["train", "train_door", "board", "booth", "guard", "railing", "stairs"]:
		await _check_clickable(hid)
	await room.look_board()
	await get_tree().create_timer(0.3).timeout
	await shot("a52s_near_board")
	expect(room.in_close_up() and room.is_active("board") and not room.is_active("guard"), "Nahansicht der Fahrtenanzeige")
	expect(Game.flag("trips_seen"), "Fahrtenanzeige gelesen")
	room.leave_close_up()
	main.player.position = room.floor_point(Vector3(0.8, 0, 7.0))
	room.camera.view(-4.0, -6.0, 6.0)
	room.camera.snap()
	room._birds.rise()
	expect(room._birds.multimesh.visible_instance_count == Seabirds.CIRCLING + Seabirds.COLONY, "Kolonie fliegt auf")
	await get_tree().create_timer(3.5).timeout
	await shot("a52s_birds")
	await _measure("Bahnhof Area 52, Kolonie")
	await get_tree().create_timer(Seabirds.RISE_TIME - 2.0).timeout
	expect(room._birds.multimesh.visible_instance_count == Seabirds.CIRCLING, "Kolonie ist weg")
	Game.reset()
	main.in_game = true


func _check_area_52_cliff_path() -> void:
	main._load_room("area_52_cliff_path", "area_52_station")
	var room: Room3D = main.room
	await get_tree().create_timer(0.3).timeout
	await shot("a52c_arrive")
	# Der Boden unter Martin ist das sichtbare Gelände
	for p in [Vector2(6, 1), Vector2(21, 2), Vector2(27.4, -5.5), Vector2(41, -5.5), Vector2(40.5, -12.5)]:
		expect(absf(room.ground(p) - _height_of_mesh(room, p)) < 0.05, "Höhe des Geländes bei %s" % p)
	Game.set_flag("beacon_placed")
	room.refresh()
	for v in [["gate", 6.0, 0.4, 14.0, 4.0, 7.0], ["wall", 21.0, 0.2, 5.0, 5.0, 7.0], ["opening", 32.2, -1.0, -4.0, 6.0, 7.0], ["along", 16.0, 0.5, -60.0, 5.0, 7.0],
			["west", 40.0, 0.4, 62.0, 6.0, 8.0], ["sea", 24.0, 2.0, 180.0, 5.0, 6.0], ["bay", 44.6, 0.6, -80.0, 22.0, 6.0], ["hut", 27.4, -6.0, 15.0, 6.0, 7.0],
			["guest", 40.5, -13.0, -5.0, 5.0, 7.0], ["low", 21.0, 2.0, -20.0, -12.0, 5.0], ["high", 26.0, 1.0, 10.0, 45.0, 9.0]]:
		main.player.position = room.floor_point(Vector3(v[1], 0, v[2]))
		main.player.set_yaw(180.0)
		room.camera.view(v[3], v[4], v[5])
		room.camera.snap()
		await get_tree().create_timer(0.3).timeout
		await shot("a52c_" + v[0])
		await _measure("Klippenweg " + v[0])
	for hid in ["tunnel", "gate", "reader", "wall", "box12", "colony", "hut", "opening", "hall_steps", "guest_house", "lighthouse", "bay_stairs"]:
		await _check_clickable(hid)
	# Klicks auf den Weg vor Brüstung und Treppe treffen den Weg, nicht deren unterirdische Klickflächen
	for hid in ["opening", "hall_steps"]:
		main.player.position = room.find_hotspot(hid)["walk"]
		room.camera.view(0.0, 25.0, 6.0)
		room.camera.snap()
		await get_tree().physics_frame
		for z in [-0.6, 0.0, 0.8]:
			var on_path: Vector3 = room.floor_point(Vector3(room.find_hotspot(hid)["walk"].x + 0.9, 0, z))
			expect(room.hotspot_at(room.camera.to_screen(on_path)) == null, "Weg vor %s bei z = %.1f" % [hid, z])
	# Der Pflasterweg führt zur Vogelwarte, die Seeschwalben daneben decken ihn nicht zu
	for from in [Vector2(27.4, -6.2), Vector2(28.0, -2.6), Vector2(24.0, 0.5)]:
		main.player.position = room.floor_point(Vector3(from.x, 0, from.y))
		room.camera.view(8.0, 8.0, 7.0)
		room.camera.snap()
		await get_tree().physics_frame
		for q in [Vector2(28.0, -5.0), Vector2(27.5, -6.9), Vector2(27.0, -8.0), Vector2(26.5, -9.2)]:
			var at := room.camera.to_screen(Vector3(q.x, room.ground(q), q.y))
			var hs = room.hotspot_at(at)
			print("Weg %s von %s: %s" % [q, from, hs["id"] if hs else "Boden"])
			expect(hs == null or hs["id"] != "colony", "Seeschwalben verdecken den Weg bei %s" % q)
		await shot("a52c_way_%d" % from.x)
	# Kasten 12: offen, Falle gestellt (zu), nach der Nacht (offen, Dose weg)
	Game.set_flag("box12_open")
	room.refresh()
	await room.look_into_box()
	await get_tree().create_timer(0.3).timeout
	await shot("a52c_near_box")
	expect(room.in_close_up() and room.is_active("tin") and not room.is_active("box12"), "Nahansicht von Kasten 12")
	for hid in ["nest", "egg", "tin"]:
		expect(_points_on_screen(hid) > 2, "%s im Kasten anklickbar" % hid)
	Game.set_flag("tin_marked")
	Game.set_flag("lid_purple")
	room.refresh()
	await get_tree().create_timer(0.2).timeout
	await shot("a52c_near_closed")
	expect(not room.is_active("tin"), "Deckel zu")
	expect(_points_on_screen("lid") > 5, "geschlossener Deckel anklickbar")
	Game.set_flag("a52_night_done")
	room.refresh()
	await get_tree().create_timer(0.2).timeout
	await shot("a52c_near_after")
	room.leave_close_up()
	expect(room.is_active("box12") and not room.is_active("lid"), "Nahansicht verlassen")
	Game.reset()
	main.in_game = true


## Die Nacht an Kasten 12: einmal ganz mit Bildern, einmal nach 3 s mit einem Klick übersprungen
func _check_night() -> void:
	for f in ["box12_open", "tin_marked", "beacon_placed"]:
		Game.set_flag(f)
	main.ui.fade.color.a = 1.0
	var over := [false]
	var t0 := Time.get_ticks_msec()
	(func(): await Night.play(); over[0] = true).call()
	var i := 0
	while not over[0] and i < 60:
		await get_tree().create_timer(0.7).timeout
		await shot("night_%02d" % i)
		i += 1
	expect(over[0], "die Nacht geht zu Ende")
	expect(main.ui.fade.color.a == 1.0 and not main.ui.blocker.visible, "nach der Nacht ist das Bild schwarz")
	print("Nacht: %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	over[0] = false
	(func(): await Night.play(); over[0] = true).call()
	await get_tree().create_timer(3.0).timeout
	main.ui.advanced.emit(main.ui._seq)
	await get_tree().create_timer(0.3).timeout
	expect(over[0] and main.ui.fade.color.a == 1.0, "die Nacht lässt sich überspringen")
	main._load_room("area_52_hall", "area_52_room_6")
	await get_tree().create_timer(1.0).timeout
	main.ui.fade.color.a = 0.0
	Game.reset()
	main.in_game = true


func _check_area_52_bird_station() -> void:
	Game.set_flag("bird_station_seen")
	main._load_room("area_52_bird_station", "area_52_cliff_path")
	var room: Room3D = main.room
	await get_tree().create_timer(0.3).timeout
	await shot("a52b_arrive")
	for p in [Vector2(26.6, -8.6), Vector2(23, -13), Vector2(20, -11.5), Vector2(28.8, -12.5), Vector2(28.2, -9.2)]:
		expect(absf(room.ground(p) - _height_of_mesh(room, p)) < 0.05, "Höhe des Geländes bei %s" % p)
	for v in [["door", 22.9, -12.6, 10.0, 6.0, 5.0], ["bench", 23.9, -12.1, -25.0, 8.0, 3.2], ["line", 28.0, -13.2, -5.0, 3.0, 4.5], ["scope", 28.2, -9.2, -40.0, 8.0, 4.5],
			["down", 23.5, -11.5, 200.0, 12.0, 6.0], ["west", 24.0, -11.0, 70.0, 6.0, 6.0]]:
		main.player.position = room.floor_point(Vector3(v[1], 0, v[2]))
		main.player.set_yaw(180.0)
		room.camera.view(v[3], v[4], v[5])
		room.camera.snap()
		await get_tree().create_timer(0.3).timeout
		await shot("a52b_" + v[0])
		await _measure("Vogelwarte " + v[0])
	for hid in ["path", "bucket", "door", "bench", "logbook", "line", "scope", "feddersen"]:
		await _check_clickable(hid)
	# Nahansichten
	Game.set_flag("logbook_seen")
	await room._look_closely("logbook")
	await get_tree().create_timer(0.3).timeout
	await shot("a52b_near_book")
	expect(room.is_active("logbook") and not room.is_active("bench"), "Nahansicht des Buchs")
	room.leave_close_up()
	expect(not room.is_active("strip") and not room._node("tool_strip").visible, "ohne Leinenstreifen")
	Game.set_flag("strip_developed")
	await room._look_closely("strip")
	room.refresh()
	await get_tree().create_timer(0.3).timeout
	await shot("a52b_near_strip")
	expect(room.is_active("strip") and room._node("tool_strip").visible, "Nahansicht des Streifens")
	room.leave_close_up()
	# Feddersen geht zu Kasten 12
	main.player.position = room.find_hotspot("feddersen")["walk"]
	room.camera.view(10.0, 8.0, 5.0)
	Game.set_flag("box12_visit")
	Engine.time_scale = 2.0
	room.follow_feddersen()
	for i in 4:
		await get_tree().create_timer(1.6).timeout
		if Game.room_id == room.id:
			await shot("a52b_walk_%d" % i)
	while Game.room_id != "area_52_cliff_path":
		await get_tree().process_frame
	for i in 5:
		await get_tree().create_timer(1.4).timeout
		await shot("a52b_box_%d" % i)
	while main.room._feddersen or main.busy and Game.flag("box12_visit"):
		await get_tree().process_frame
	Engine.time_scale = 1.0
	expect(Game.flag("box12_open") and not main.room.closed(), "Kasten 12 offen")
	Game.reset()
	main.in_game = true


func _check_area_52_guest_house() -> void:
	Game.set_flag("guest_house_seen")
	main._load_room("area_52_guest_house", "area_52_cliff_path")
	var room: Room3D = main.room
	await get_tree().create_timer(0.3).timeout
	await shot("a52g_arrive")
	for v in [["wide", -0.2, 3.3, 0.0, 6.0, 3.4], ["table", -1.4, 1.95, 25.0, 8.0, 2.4], ["desk", 1.15, 2.15, -20.0, 8.0, 2.4], ["room_door", 1.6, 3.2, -70.0, 6.0, 3.2],
			["entry", -1.8, 3.6, 70.0, 6.0, 3.2], ["front", 0.2, 2.6, 175.0, 8.0, 3.0]]:
		main.player.position = room.floor_point(Vector3(v[1], 0, v[2]))
		main.player.set_yaw(180.0)
		room.camera.view(v[3], v[4], v[5])
		room.camera.snap()
		await get_tree().create_timer(0.3).timeout
		await shot("a52g_" + v[0])
		await _measure("Gästehaus " + v[0])
	for hid in ["door", "house_rules", "noticeboard", "keys", "detector", "table", "candidate_m", "window", "desk", "voss", "room_door"]:
		await _check_clickable(hid)
	Game.set_flag("summons_read")
	await room._read_summons()
	await get_tree().create_timer(0.3).timeout
	await shot("a52g_near_summons")
	expect(room.in_close_up() and room.is_active("noticeboard") and not room.is_active("keys"), "Nahansicht der Vorladung")
	room.leave_close_up()
	Game.set_flag("took_key_room_6")
	Game.set_flag("hearing", 1)
	room.refresh()
	expect(not room._node("tool_key_room_6").visible, "Haken der 6 ist leer")
	expect(room.voss.visible == A52.voss_here() and room.is_active("voss") == A52.voss_here(), "Voss nur vor der Anhörung")
	Game.reset()
	main.in_game = true


func _check_area_52_control_room() -> void:
	Game.set_flag("a52_control_room_seen")
	main._load_room("area_52_control_room", "area_52_cliff_path")
	var room: Room3D = main.room
	await get_tree().create_timer(0.3).timeout
	await shot("a52c_arrive")
	for v in [["wide", 0.0, 6.2, 0.0, 4.0, 4.0], ["display", -1.75, 4.6, 30.0, 4.0, 3.2], ["malin", 1.4, 5.9, -50.0, 6.0, 3.0], ["desk", 0.6, 7.0, -65.0, 8.0, 3.6],
			["stairs", -0.9, 6.0, 70.0, 14.0, 3.4], ["front", 0.2, 6.4, 178.0, 6.0, 3.0], ["up", 0.0, 6.2, 0.0, -16.0, 4.0]]:
		main.player.position = room.floor_point(Vector3(v[1], 0, v[2]))
		main.player.set_yaw(180.0)
		room.camera.view(v[3], v[4], v[5])
		room.camera.snap()
		await get_tree().create_timer(0.3).timeout
		await shot("a52c_" + v[0])
		await _measure("Leitstand " + v[0])
	for hid in ["stairs", "display", "desk", "malin", "board", "plan", "curtain", "lens"]:
		await _check_clickable(hid)
	main.player.position = room.floor_point(Vector3(1.55, 0, 5.75))
	await room._face(-60.0, false)
	await shot("a52c_turned")
	await room._face(room.DESK_YAW, true)
	Game.set_flag("kessler_board_seen")
	await room._read_board()
	await get_tree().create_timer(0.3).timeout
	await shot("a52c_near_board")
	expect(room.in_close_up() and room.is_active("board") and not room.is_active("desk"), "Nahansicht der Tafel")
	expect(room._node("tool_days").visible and not room._node("tool_days_zero").visible, "Tafel zählt 1.204 Tage")
	Game.set_flag("kessler_zero")
	room.refresh()
	expect(not room._node("tool_days").visible and room._node("tool_days_zero").visible, "Tafel steht auf 0")
	room.leave_close_up()
	Game.reset()
	main.in_game = true


## Saal des Lichts: Ansichten am Tag, Tafel, dann die Anhörung mit Voss und Zuhörern, dem Licht der Spiegel und der Hand
func _check_area_52_hall() -> void:
	Game.set_flag("hall_seen")
	main._load_room("area_52_hall", "area_52_cliff_path")
	var room: Room3D = main.room
	await get_tree().create_timer(0.3).timeout
	await shot("a52h_arrive")
	for v in [["wide", 0.0, 10.2, 0.0, 4.0, 5.0], ["door", -2.4, 6.4, 50.0, 4.0, 4.6], ["right", 2.4, 7.4, -70.0, 4.0, 4.4], ["front", 0.4, 5.0, 178.0, 6.0, 4.6],
			["up", 0.0, 9.4, 0.0, -20.0, 4.6]]:
		main.player.position = room.floor_point(Vector3(v[1], 0, v[2]))
		main.player.set_yaw(180.0)
		room.camera.view(v[3], v[4], v[5])
		room.camera.snap()
		await get_tree().create_timer(0.3).timeout
		await shot("a52h_" + v[0])
		await _measure("Saal " + v[0])
	for hid in ["arch", "benches", "grille", "tablet", "stone"]:
		await _check_clickable(hid)
	var path := room.way(Vector2(0, 11.0), Vector2(0, 5.0))
	expect(path.size() > 1, "Martin geht um den Lichtstein herum")
	expect(absf(room.floor_point(Vector3(0.2, 0, 7.4)).z - 7.4) > 0.6, "im Lichtstein ist kein Boden")
	Game.set_flag("hall_rules_read")
	await room._read_rules()
	await get_tree().create_timer(0.3).timeout
	await shot("a52h_near_tablet")
	room.leave_close_up()
	Game.set_flag("hearing", 1)
	Game.set_flag("hearing_opened")
	main._load_room("area_52_hall", "area_52_room_6")
	room = main.room
	await get_tree().create_timer(1.0).timeout
	await shot("a52h_hearing")
	await _measure("Saal Anhörung")
	Game.set_flag("hearing", 4)
	room.refresh()
	await shot("a52h_evidence")
	Game.set_flag("hearing", 6)
	room._light_comes()
	for i in 6:
		await get_tree().create_timer(0.7).timeout
		await shot("a52h_light_%d" % i)
	Game.set_flag("hearing", 9)
	await get_tree().create_timer(3.0).timeout
	room.refresh()
	await get_tree().create_timer(0.5).timeout
	await shot("a52h_full")
	await _measure("Saal Licht")
	room.camera.view(178.0, 8.0, 3.9)
	await get_tree().create_timer(1.5).timeout
	await shot("a52h_full_back")
	room.camera.view(10.0, 9.0, 3.9)
	room._show_hand()
	for i in 4:
		await get_tree().create_timer(1.3).timeout
		await shot("a52h_hand_%d" % i)
	await get_tree().create_timer(3.0).timeout
	room._lead_out()
	for i in 5:
		await get_tree().create_timer(1.8).timeout
		await shot("a52h_out_%d" % i)
	await get_tree().create_timer(6.0).timeout
	await shot("a52h_out_end")
	room._end_hearing()
	Game.reset()
	main.in_game = true


func _check_area_52_room_6() -> void:
	Game.set_flag("room_6_seen")
	main._load_room("area_52_room_6", "area_52_guest_house")
	var room: Room3D = main.room
	await get_tree().create_timer(0.3).timeout
	await shot("a526_arrive")
	for v in [["wide", 0.2, 2.6, 0.0, 6.0, 2.8], ["bed", -0.4, 1.8, 30.0, 14.0, 2.4], ["wardrobe", 1.0, 1.8, -25.0, 6.0, 2.4], ["door", -0.2, 2.9, 75.0, 6.0, 2.4],
			["front", 0.2, 2.2, 175.0, 6.0, 2.4], ["detector", -0.45, 0.6, -10.0, 0.0, 2.4]]:
		main.player.position = room.floor_point(Vector3(v[1], 0, v[2]))
		main.player.set_yaw(180.0)
		room.camera.view(v[3], v[4], v[5])
		room.camera.snap()
		await get_tree().create_timer(0.3).timeout
		await shot("a526_" + v[0])
		await _measure("Zimmer 6 " + v[0])
	for hid in ["door", "bed", "window", "table", "wardrobe", "detector"]:
		await _check_clickable(hid)
	room._blink()
	expect(room._node("tool_detector_led").visible, "Lämpchen blinkt")
	await get_tree().create_timer(0.8).timeout
	expect(not room._node("tool_detector_led").visible, "Lämpchen wieder aus")


func _check_area_52_bay() -> void:
	Game.set_flag("bay_seen")
	Game.set_flag("tide_pool_seen")
	main._load_room("area_52_bay", "area_52_cliff_path")
	var room: Room3D = main.room
	await get_tree().create_timer(0.3).timeout
	await shot("a52y_arrive")
	await _measure("Purpurbucht Ankunft")
	for v in [["mound", 56.2, -6.4, 28.0, 8.0, 5.0], ["basins", 57.3, -11.7, 8.0, 14.0, 5.5], ["circle", 60.4, -3.2, 15.0, 8.0, 6.0], ["pool", 65.7, 1.1, -25.0, 14.0, 6.0],
			["south", 62.0, 1.0, 165.0, 8.0, 7.0], ["west", 66.0, -8.0, 75.0, 8.0, 8.0], ["sea", 60.0, -9.0, -60.0, 6.0, 7.0], ["low", 59.0, 2.0, 5.0, -12.0, 6.0], ["high", 62.0, -2.0, 10.0, 45.0, 9.0]]:
		main.player.position = room.floor_point(Vector3(v[1], 0, v[2]))
		main.player.set_yaw(180.0)
		room.camera.view(v[3], v[4], v[5])
		room.camera.snap()
		await get_tree().create_timer(0.3).timeout
		await shot("a52y_" + v[0])
		await _measure("Purpurbucht " + v[0])
	for hid in ["bay_stairs", "mound", "basins", "circle", "beacon", "tide_pool"]:
		await _check_clickable(hid)
	# Pflaster vor Hügel und unter der Treppe hindurch bleibt begehbar
	main.player.position = room.floor_point(Vector3(57.7, 0, 0.6))
	room.camera.view(20.0, 14.0, 7.0)
	room.camera.snap()
	await get_tree().physics_frame
	for q in [Vector2(57.0, -4.6), Vector2(56.9, -7.3), Vector2(56.7, -2.0), Vector2(60.0, 1.5)]:
		var hs = room.hotspot_at(room.camera.to_screen(Vector3(q.x, room.ground(q), q.y)))
		expect(hs == null or hs["id"] == "circle", "Pflaster bei %s frei, nicht %s" % [q, hs["id"] if hs else ""])
	# Um das Dreibein herum, ohne Bake mitten hindurch
	var a := Vector2(60.0, -5.0)
	var b := Vector2(64.0, -4.9)
	var around := room.way(a, b)
	var near := INF
	var last := a
	for q in around:
		near = minf(near, room.FIELD.distance_to(Geometry2D.get_closest_point_to_segment(room.FIELD, last, q)))
		last = q
	expect(near > 0.45, "Weg um das Dreibein (%.2f m)" % near)
	Game.set_flag("took_target_beacon")
	room.refresh()
	expect(room.way(a, b).size() == 1, "ohne Bake gerade über das Glas")
	await get_tree().create_timer(0.2).timeout
	await shot("a52y_no_beacon")
	# Tümpel
	await room.look_into_pool()
	await get_tree().create_timer(0.3).timeout
	await shot("a52y_near_pool")
	expect(room.in_close_up() and room.is_active("murex") and not room.is_active("tide_pool"), "Nahansicht des Tümpels")
	for hid in ["limpets", "mussels", "periwinkles", "top_shells", "murex"]:
		expect(_points_on_screen(hid) > 5, "%s im Tümpel anklickbar" % hid)
	room.leave_close_up()
	expect(room.is_active("tide_pool") and not room.is_active("murex"), "Nahansicht verlassen")
	Game.reset()
	main.in_game = true


## Höhe des Geländenetzes an (x, z)
func _height_of_mesh(room: Room3D, p: Vector2) -> float:
	for mi: MeshInstance3D in room._model.find_children("ground_*", "MeshInstance3D", true, false):
		var hit = mi.mesh.generate_triangle_mesh().intersect_ray(Vector3(p.x, 50, p.y), Vector3.DOWN)
		if not hit.is_empty():
			return hit["position"].y
	return INF


## Aus einem Nachbarraum: Das Modell ist bereit, bis Martin an der Tür ist, und das Bild stockt nicht. Weit weg wird
## es wieder freigegeben.
func _check_preload() -> void:
	var path := Room3D.model_path("workshop")
	main._load_room("area_52_station", "")
	main._free_old_rooms()
	await get_tree().create_timer(0.3).timeout
	expect(not ResourceLoader.has_cached(path), "Werkstatt ist in Area 52 freigegeben")
	main._load_room("lobby", "")
	var t0 := Time.get_ticks_msec()
	var last := t0
	var worst := 0
	while not ResourceLoader.has_cached(path) or not main.preloader._ready_models.has(path):
		await get_tree().process_frame
		worst = maxi(worst, Time.get_ticks_msec() - last)
		last = Time.get_ticks_msec()
		if last - t0 > 15000:
			expect(false, "Werkstatt wird in der Lobby nicht vorgeladen")
			return
	print("vorgeladen in %d ms, längstes Bild %d ms" % [last - t0, worst])
	t0 = Time.get_ticks_msec()
	main._load_room("workshop", "lobby")
	print("Betreten nach dem Vorladen: %d ms" % (Time.get_ticks_msec() - t0))
	expect(Time.get_ticks_msec() - t0 < 500, "Betreten nach dem Vorladen dauert zu lange")


func _check_abc_chamber() -> void:
	main._load_room("abc_chamber", "abc_machine_hall")
	var room: Room3D = main.room
	Game.set_flag("chamber_seen")
	for v in [["enter", -3.4, 5.4, 60.0, 8.0, 3.4], ["wide", 0.0, 7.0, 5.0, 8.0, 5.0], ["bomb", -3.6, 4.6, 40.0, 0.0, 3.0], ["rig", 1.6, 4.6, 15.0, 8.0, 3.6],
			["mirko", 4.3, 5.2, -30.0, 10.0, 3.2], ["along", -3.0, 6.0, -75.0, 6.0, 4.0], ["back", 1.5, 3.8, 170.0, 8.0, 4.0], ["roof", 3.0, 5.0, -20.0, -22.0, 4.0]]:
		main.player.position = room.floor_point(Vector3(v[1], 0, v[2]))
		main.player.set_yaw(150.0)
		room.camera.view(v[3], v[4], v[5])
		room.camera.snap()
		await get_tree().create_timer(0.3).timeout
		await shot("abck_" + v[0])
		await _measure("Kammer " + v[0])
	for hid in ["rubble_left", "bomb", "drip", "bucket_water", "pipe", "phone", "brenner", "timbers", "wires", "wagon", "rig_panel", "pump", "mirko", "boom", "beam", "rubble_right"]:
		await _check_clickable(hid)
	# Wartungsklappe
	await room.open_panel()
	await get_tree().create_timer(0.3).timeout
	await shot("abck_near_panel")
	expect(room.in_close_up() and room.is_active("tank") and not room.is_active("pump"), "Nahansicht der Wartungsklappe")
	for hid in room.PANEL_PARTS:
		expect(_visible_on_screen(hid), "%s in der Nahansicht anklickbar" % hid)
	Game.set_flag("hose_replaced")
	Game.set_flag("tank_glycol")
	Game.set_flag("tank_water")
	Game.set_flag("tank_full")
	room.refresh()
	await get_tree().create_timer(0.3).timeout
	await shot("abck_near_panel_full")
	room.leave_close_up()
	# Heben und unterbauen: der Bohrarm berührt den Träger in jeder Stufe, das Kantholz passt darunter
	for k in room.STEPS:
		main.player.position = room.find_hotspot("pump")["walk"]
		main.player.face(room._things["pump"]["center"], true)
		room.camera.view(-60.0, 10.0, 3.0)
		room.camera.snap()
		Game.set_flag("lift_level", k + 1)
		room._pump_up(k)
		await get_tree().create_timer(1.5).timeout
		if k == 0:
			await shot("abck_pump")
		await get_tree().create_timer(3.4).timeout
		Game.set_flag("cribbed", k + 1)
		room.refresh()
		main.player.position = room.floor_point(Vector3(5.5, 0, 5.0))
		room.camera.view(35.0, 12.0, 3.0)
		room.camera.snap()
		await get_tree().create_timer(0.3).timeout
		await shot("abck_lift_%d" % (k + 1))
	Game.set_flag("mirko_free")
	room.refresh()
	main.player.position = room.floor_point(Vector3(-1.0, 0, 4.4))
	main.player.face(room.MIRKO_FREE_AT, true)
	room.camera.view(20.0, 8.0, 3.2)
	room.camera.snap()
	await get_tree().create_timer(0.3).timeout
	await shot("abck_free")
	await _check_clickable("mirko")
	await _check_clickable("brenner")
	# Einfahrt aus Martins Sicht
	main.ui.fade.color.a = 1.0
	room.arrive()
	for i in 4:
		await get_tree().create_timer(2.2).timeout
		await shot("abck_arrive_%d" % i)
	await get_tree().create_timer(3.0).timeout
	expect(main.player.visible and room._node("tool_bomb").visible and main.ui.fade.color.a < 0.1, "Einfahrt endet sichtbar neben der Bombe")


## An wie vielen Rasterpunkten der jetzigen Ansicht ist der Hotspot zu treffen?
func _points_on_screen(hid: String) -> int:
	var n := 0
	for py in range(4, 768, 16):
		for px in range(4, 1344, 16):
			var hs = main.room.hotspot_at(Vector2(px, py))
			if hs and hs["id"] == hid:
				n += 1
	print("%s an %d Punkten zu treffen" % [hid, n])
	return n


## Liegt der Hotspot in der jetzigen Ansicht irgendwo unter der Maus?
func _visible_on_screen(hid: String) -> bool:
	for py in range(4, 768, 16):
		for px in range(4, 1344, 16):
			var hs = main.room.hotspot_at(Vector2(px, py))
			if hs and hs["id"] == hid:
				return true
	return false


## Martin greift nur, wenn er etwas tut, nicht wenn er ablehnt oder nur redet.
func _check_gestures() -> void:
	Engine.time_scale = 4.0
	Game.reset()
	main._load_room("altar_room", "")
	await _expect_gesture("detector", "", false, "Rauchmelder ohne Leiter")
	Game.set_flag("ladder_up")
	main.room.refresh()
	await _expect_gesture("detector", "", false, "Rauchmelder zum ersten Mal ansehen")
	Game.add_item("evidence_bag")
	Game.add_item("tweezers")
	await _expect_gesture("detector", "tweezers", true, "Haar sichern")
	main._load_room("depot", "")
	await _expect_gesture("shelf_d", "", false, "Regal im Dunkeln")
	Game.set_flag("switch_taped")
	main.room.refresh()
	await _expect_gesture("shelf_d", "", false, "Regal ohne Inventarnummer")
	Game.add_item("index_card_revealed")
	await _expect_gesture("shelf_d", "", true, "Hollmanns Kiste nehmen")
	Game.reset()
	Engine.time_scale = 1.0


func _expect_gesture(hid: String, item: String, wanted: bool, what: String) -> void:
	var player: Martin3D = main.player
	var seen := [false]
	var watch := func():
		if player._anim.current_animation in Martin3D.GESTURES.values():
			seen[0] = true
	get_tree().process_frame.connect(watch)
	main.selected = item
	await main.act(main.room.find_hotspot(hid), "use")
	get_tree().process_frame.disconnect(watch)
	expect(seen[0] == wanted, "%s: Geste %s" % [what, "gespielt" if seen[0] else "fehlt"])
	print("Geste %s: %s" % [what, seen[0]])


## Jede Tür schwingt aus dem Raum hinaus, weg von der Stelle, an der Martin hereinkommt.
func _check_doors() -> void:
	Game.reset()
	for rid: String in main.ROOMS:
		main._load_room(rid, "")
		var room: Room3D = main.room
		for from: String in room.entries:
			var door: String = room.entries[from][2]
			if door == "":
				continue
			var leaf := room._door_leaf(door) as MeshInstance3D
			var box := leaf.get_aabb()
			# Kante gegenüber der Angel, geschlossen und offen, von der Angel aus
			var edge := box.get_center() * 2.0
			var shut := leaf.transform.basis * Vector3(edge.x, 0, edge.z)
			var open := shut.rotated(Vector3.UP, deg_to_rad(room.doors[door]))
			var across := shut.cross(Vector3.UP).normalized()
			var martin: float = (room.entries[from][0] - leaf.position).dot(across)
			expect(open.dot(across) * martin < 0.0, "%s in %s schwingt zu Martin" % [door, rid])
			room.place_player(from)
			await shot("door_%s_%s" % [rid, door])


## Am Standpunkt jedes Hotspots endet die Hand höchstens 3 cm tief in einer Fläche
func _check_reach() -> void:
	Game.reset()
	for rid: String in main.ROOMS:
		main._load_room(rid, "")
		var room: Room3D = main.room
		await get_tree().process_frame
		for hs in room.hotspots:
			var hid: String = hs["id"]
			var kind := room.gesture_for(hs, true)
			if kind == "" or room.npcs.has(hid) or hid in room.fixed_walks or not room.is_active(hid):
				continue
			var at := room.stand(hs, true)
			var dir: Vector3 = room._facing.get(hid, Reach._flat(room._things[hid]["center"] - at))
			var tip: Vector3 = Reach.TIP[kind]
			var free := room._picker.distance(at + Vector3.UP.cross(dir) * tip.x + Vector3.UP * tip.y, dir, tip.z)
			expect(free > tip.z - 0.03, "Hand steckt in %s: %s %.2f m" % [rid, hid, tip.z - free])


## In jeder benutzten Bewegung steht der tiefere Fuß auf dem Boden: höchstens 1 cm darunter und 1,5 cm
## darüber. Kälteanzug und andere Figuren haben eigene Schuhe: bis 2 cm darunter.
func _check_feet() -> void:
	var standing := ["Idle_Subtle", "Walk"]
	var martin := standing + ["Idle_ShakeOff", "Rope_Pull"] + Martin3D.GESTURES.values()
	var seated := ["Sitting_Idle", "Sitting_Talking"]
	var clips: AnimationPlayer = Martin3D.GLB.instantiate().find_child("AnimationPlayer", true, false)
	PickSmall.add_to(clips)
	var figures := {"martin3d/martin": martin, "martin3d/suit": martin}
	for n in ["ackermann", "cook", "kowalke", "pjotr"]:
		figures["%s3d/%s" % [n, n]] = ["Idle_Subtle", "Idle_Talking"]
	for n in ["brenner", "guest", "siebert"]:
		figures["%s3d/%s" % [n, n]] = seated
	figures["guest3d/guest"] = standing + seated      # er und Kowalke gehen auch
	figures["kowalke3d/kowalke"] += ["Walk"]
	for a: String in ["Idle_ShakeOff", Npc3D.SIT_DOWN, Npc3D.STAND_UP] + Martin3D.GESTURES.values():
		await _check_end(a)
	for figure: String in figures:
		var body: Node3D = load("res://assets/characters/%s.glb" % figure).instantiate()
		add_child(body)
		var skel: Skeleton3D = body.find_children("*", "Skeleton3D", true, false)[0]
		var anim := AnimationPlayer.new()
		skel.get_parent().get_parent().add_child(anim)
		anim.add_animation_library("", clips.get_animation_library(""))
		for a: String in figures[figure]:
			var low := []
			for i in 16:
				anim.play(a)
				anim.seek(anim.get_animation(a).length * i / 16.0, true)
				anim.pause()
				await get_tree().process_frame
				low.append(_sole(body) * 100.0)
			print("Sohle %s %s: %.1f bis %.1f cm" % [figure, a, low.min(), low.max()])
			expect(low.min() > (-1.0 if figure == "martin3d/martin" else -2.0) and low.max() < 1.5, "%s %s steht nicht auf dem Boden" % [figure, a])
			if a == "Walk" and figure == "martin3d/martin":
				await _check_steps(body, skel, anim)
		body.queue_free()


## Eine einmalige Bewegung läuft aus: Ihr letzter Schritt springt nicht zurück zur ersten Haltung.
func _check_end(a: String) -> void:
	var body: Node3D = Martin3D.GLB.instantiate()
	add_child(body)
	var skel: Skeleton3D = body.find_children("*", "Skeleton3D", true, false)[0]
	var anim: AnimationPlayer = body.find_child("AnimationPlayer", true, false)
	PickSmall.add_to(anim)
	var length := anim.get_animation(a).length
	var poses := []
	for i in 5:
		anim.play(a)
		anim.seek(length - (4 - i) / 30.0 - 0.0005, true)
		anim.pause()
		await get_tree().process_frame
		poses.append(range(skel.get_bone_count()).map(func(b: int) -> Vector3: return skel.get_bone_global_pose(b).origin))
	var steps := []
	for i in 4:
		steps.append(range(poses[i].size()).map(func(b: int) -> float: return poses[i][b].distance_to(poses[i + 1][b])).max())
	expect(maxf(steps[2], steps[3]) < maxf(steps[0], steps[1]) * 1.5 + 0.02, "%s springt am Ende: %s" % [a, steps])
	body.queue_free()


## Gang Bild für Bild, auch über die Naht der Schleife: Ein stehender Fuß wandert gleichmäßig mit dem Gehtempo nach
## hinten (springt er, hinkt die Figur) und bleibt dabei am Boden, auch wenn der andere tiefer ist.
func _check_steps(body: Node3D, skel: Skeleton3D, anim: AnimationPlayer) -> void:
	var length := anim.get_animation("Walk").length
	var n := roundi(length * 30.0)
	var step := Martin3D.walk_speed() * length / n
	var toes := [skel.find_bone("DEF-toe.L"), skel.find_bone("DEF-toe.R")]
	var before := []
	for i in n + 1:
		anim.play("Walk")
		anim.seek(length * (i % n) / n, true)
		anim.pause()
		await get_tree().process_frame
		var now := toes.map(func(b: int) -> float: return skel.get_bone_global_pose(b).origin.z)
		var soles := _soles(body)
		for f in 2:
			var back: float = (before[f] - now[f]) / step if i else 0.0
			expect(back < 1.4, "Gang: Fuß %s springt in Bild %d (%.1f-facher Schritt)" % ["LR"[f], i, back])
			expect(back < 0.7 or soles[f] < 0.015, "Gang: Fuß %s schwebt in Bild %d (%.1f cm)" % ["LR"[f], i, soles[f] * 100.0])
		before = now


## Höhe des tiefsten Punkts links und rechts
func _soles(body: Node3D) -> Array:
	var low := [INF, INF]
	for mi: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		if mi.skin:
			var mesh := mi.bake_mesh_from_current_skeleton_pose()
			for k in mesh.get_surface_count():
				for v: Vector3 in mi.global_transform * (mesh.surface_get_arrays(k)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
					var f := 0 if v.x > 0.0 else 1
					low[f] = minf(low[f], v.y)
	return low


## Höhe des tiefsten Punkts einer Figur in ihrer jetzigen Haltung
func _sole(body: Node3D) -> float:
	var y := INF
	for mi: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		if mi.skin:
			y = minf(y, (mi.global_transform * mi.bake_mesh_from_current_skeleton_pose().get_aabb()).position.y)
	return y


## Treppe im Altarraum hinauf und hinunter: aufwärts je Schritt nur ein Zug des Fußes (kein zweiter Hüpfer an der
## nächsten Kante), und die Schuhe bleiben über den Stufen.
func _check_stairs() -> void:
	main._load_room("altar_room", "")
	main.room.set_process(false)
	var p: Martin3D = main.player
	for path in [["hinauf", Vector3(0, 0, 14.0), Vector3(0, 0, 4.6)], ["hinunter", Vector3(0, 0, 5.6), Vector3(0, 0, 13.0)]]:
		p.stop()
		p.position = path[1]
		await get_tree().create_timer(0.5).timeout
		var heights := [[], []]
		var deep := [0.0]
		var record := func() -> void:
			for i in 2:
				var foot := p._skel.global_transform * p._skel.get_bone_global_pose(p._legs._bones[i]["foot"])
				var toe := p._skel.global_transform * p._skel.get_bone_global_pose(p._legs._bones[i]["toe"])
				if main.room._stairs._at(Vector2(0, foot.origin.z)) > 0.0 and foot.origin.z > main.room._stairs.top():
					heights[i].append(foot.origin.y)
				for q: Vector3 in [foot * p._legs._bones[i]["heel"], toe * p._legs._bones[i]["tip"]]:
					deep[0] = maxf(deep[0], main.room.ground_step(Vector2(q.x, q.z)) - q.y)
		p._legs.modification_processed.connect(record)
		await p.walk_to(path[2])
		p._legs.modification_processed.disconnect(record)
		var tops := heights.map(_count_tops)
		print("Treppe %s: Züge L/R %s, Schuh bis %.1f cm in der Stufe" % [path[0], tops, deep[0] * 100.0])
		expect(deep[0] < 0.13, "Treppe %s: Schuh steckt %.1f cm in der Stufe" % [path[0], deep[0] * 100.0])
		if path[0] == "hinauf":
			# 7 Schritte je Fuß; mit Hüpfern waren es doppelt so viele
			expect(tops.max() <= 9, "Treppe hinauf: Füße hüpfen, %s Züge auf 14 Stufen" % [tops])


## Zahl der Hochpunkte, nach denen es mindestens 1,5 cm hinuntergeht
func _count_tops(heights: Array) -> int:
	var tops := 0
	var rising := true
	var last: float = heights[0]
	for y: float in heights:
		if rising and y < last - 0.015:
			tops += 1
			rising = false
			last = y
		elif not rising and y > last + 0.015:
			rising = true
			last = y
		else:
			last = maxf(last, y) if rising else minf(last, y)
	return tops
