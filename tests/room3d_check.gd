extends Node
## Prüflauf der 3D-Räume im echten Spiel: jeder Hotspot ist mit der Maus zu treffen; in der Werkstatt lassen sich alle
## Werkzeuge nehmen (mit Gesten, vierfaches Tempo), die Türen gehen auf und führen weiter, Speicherpunkt bleibt gleich.
## godot --path . res://tests/room3d_check.tscn   (Bilder nach $SHOTS, falls gesetzt; Rückgabewert 1 bei Fehler)

var main: Node
var out := OS.get_environment("SHOTS")
var errors := 0


func _ready() -> void:
	get_tree().create_timer(200.0, true, false, true).timeout.connect(func():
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
		if main.ROOMS[rid].get_base_script() == Room3D:
			await _check_room(rid)
	await _check_workshop()
	print("ERGEBNIS: ", "OK" if errors == 0 else "%d Fehler" % errors)
	get_tree().quit(1 if errors else 0)


func _check_room(rid: String) -> void:
	var t0 := Time.get_ticks_msec()
	main._load_room(rid, "")
	print("%s geladen in %d ms" % [rid, Time.get_ticks_msec() - t0])
	await get_tree().create_timer(1.0).timeout
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var f0 := Engine.get_frames_drawn()
	await get_tree().create_timer(3.0).timeout
	print("%s: %.0f Bilder/s, Fenster %s" % [rid, (Engine.get_frames_drawn() - f0) / 3.0, get_window().size])
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	await shot(rid + "_start")
	var room: Room3D = main.room
	# Rundblick von beiden Seiten: jeder Hotspot muss irgendwo zu treffen sein
	var hit := {}
	for x in [-1.5, 0.0, 1.8]:
		for yaw in [-40.0, 0.0, 40.0]:
			main.player.position = room.floor_point(Vector3(x, 0, 2.5))
			room.camera._yaw = yaw
			room.camera.snap()
			await get_tree().physics_frame
			for py in range(4, 768, 8):
				for px in range(4, 1344, 8):
					var hs = room.hotspot_at(Vector2(px, py))
					if hs:
						hit[hs["id"]] = true
	for hs in room.hotspots:
		expect(hit.has(hs["id"]), "%s in %s ist nicht anklickbar" % [hs["id"], rid])
	room.camera._yaw = 14.0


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
	expect(main.room.saved_position().distance_to(saved) < 0.01, "Speicherpunkt")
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
