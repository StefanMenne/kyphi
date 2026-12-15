extends Node
## Bilder von Martin 3D in einigen Räumen: Eingang, nach einem Weg, bei einer Geste
## godot --path . res://tests/player3d_shots.tscn  (Bilder nach OUT, Standard user://player3d_shots/)
var OUT := OS.get_environment("SHOTS") if OS.get_environment("SHOTS") != "" else OS.get_user_data_dir() + "/player3d_shots/"
var main

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	main = load("res://game/main.tscn").instantiate()
	add_child(main)
	_run.call_deferred()

func shot(n: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(OUT + n + ".png")
	print("[shot] ", n, " pos=", main.player.position, " facing=", main.player.facing, " cls=", main.player.get_class(), " 3d=", main.player is Player3D)

func _run() -> void:
	await get_tree().process_frame
	main.ui.hide_menu()
	main.in_game = true
	for rid in ["workshop", "altar_room", "inner_earth_station", "antarctica_antenna", "area_52_hall", "abc_machine_hall"]:
		if not main.ROOMS.has(rid):
			print("kein Raum ", rid); continue
		main._load_room(rid, "")
		main.ui.visible = true
		await get_tree().create_timer(0.5).timeout
		await shot(rid + "_a")
		# zu einem Hotspot mit Laufpunkt gehen und benutzen-Geste
		var hs = null
		for h in main.room.hotspots:
			if main.room.is_active(h["id"]) and h["walk"].distance_to(main.player.position) > 150:
				hs = h; break
		if hs:
			var t0 := Time.get_ticks_msec()
			main.player.walk_to(hs["walk"])
			await get_tree().create_timer(1.0).timeout
			await shot(rid + "_b_walk")
			while main.player._walking and Time.get_ticks_msec() - t0 < 15000:
				await get_tree().process_frame
			await main.player.face(hs["face"], false, (hs["area"] as Rect2).get_center())
			var g: String = main.room.gesture_for(hs, true, main.player.position)
			print("  ", hs["id"], " face=", hs["face"], " geste=", g, " dauer=%.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
			if g != "":
				var done := [false]
				(func(): await main.player.gesture(g); done[0] = true).call()
				await get_tree().create_timer(1.0).timeout
				await shot(rid + "_c_" + g)
				while not done[0]:
					await get_tree().process_frame
	get_tree().quit()
