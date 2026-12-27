extends Node
## Mausbedienung der 3D-Räume mit simulierten Eingaben: Boden, Hervorheben, Aktionsmenü, Mausrad, Doppelklick auf
## Boden (zügig), Objekt und Tür. Das Spiel läuft in einem eigenen Viewport, damit die echte Maus nicht stört.
## godot --headless --fixed-fps 30 --path . res://tests/room3d_mouse.tscn   (Rückgabewert 1 bei Fehler)

var main: Node
var vp := SubViewport.new()
var errors := 0


func expect(ok: bool, what: String) -> void:
	if not ok:
		errors += 1
		print("!! FEHLER: ", what)


func mouse(p: Vector2, button := 0, double := false) -> void:
	var m := InputEventMouseMotion.new()
	m.position = p
	vp.push_input(m, true)
	await get_tree().process_frame
	await get_tree().process_frame
	for down in ([true, false] if button else []):
		var e := InputEventMouseButton.new()
		e.position = p
		e.button_index = button
		e.pressed = down
		e.double_click = double and down
		vp.push_input(e, true)
	await get_tree().process_frame


## Bildpunkt, an dem der Hotspot getroffen wird
func find(hid: String) -> Vector2:
	for y in range(20, 760, 8):
		for x in range(20, 1330, 8):
			var hs = main.room.hotspot_at(Vector2(x, y))
			if hs and hs["id"] == hid:
				return Vector2(x, y)
	expect(false, hid + " ist nicht im Bild")
	return Vector2.ZERO


func stand(p: Vector3, yaw: float) -> void:
	main.player.stop()
	main.player.position = p
	main.room.camera._yaw = yaw
	main.room.camera.snap()
	await get_tree().physics_frame
	await get_tree().physics_frame


func _ready() -> void:
	vp.size = Vector2i(1344, 864)
	vp.own_world_3d = true
	add_child(vp)
	main = load("res://game/main.tscn").instantiate()
	vp.add_child(main)
	await get_tree().process_frame
	main.ui.hide_menu()
	Game.saving = false
	Game.reset()
	main.in_game = true
	main._load_room("workshop", "")

	await stand(Vector3(0, 0, 2.0), 0.0)
	await mouse(Vector2(1000, 560), MOUSE_BUTTON_LEFT)
	await get_tree().create_timer(0.9).timeout
	expect(main.player.position.x > 0.2, "Klick auf den Boden: Martin geht nach rechts (%s)" % main.player.position)

	var slow: float = main.player.position.x
	await stand(Vector3(0, 0, 2.0), 0.0)
	await mouse(Vector2(1000, 560), MOUSE_BUTTON_LEFT)
	await mouse(Vector2(1000, 560), MOUSE_BUTTON_LEFT, true)
	await get_tree().create_timer(0.9).timeout
	expect(main.player.position.x > slow * 1.2, "Doppelklick auf den Boden: Martin geht zügig (%.2f statt %.2f m)" % [main.player.position.x, slow])

	await stand(Vector3(1.8, 0, 2.6), 0.0)
	var p := find("drill")
	await mouse(p)
	expect(main.room._hover == "drill", "Akkuschrauber wird hervorgehoben (%s)" % main.room._hover)
	await mouse(p, MOUSE_BUTTON_LEFT)
	expect(main.ui.actions_open() and not main.ui.actions_hurry, "Aktionsmenü am Akkuschrauber")
	await mouse(p, MOUSE_BUTTON_LEFT, true)
	expect(main.ui.actions_open() and main.ui.actions_hurry, "Doppelklick lässt das Aktionsmenü offen, Martin geht zügig hin")
	main.ui.hide_actions()
	var dist: float = main.room.camera._dist
	await mouse(Vector2(600, 700), MOUSE_BUTTON_WHEEL_DOWN)
	expect(main.room.camera._dist > dist, "Mausrad ändert den Abstand")

	await stand(Vector3(0.5, 0, 2.6), 40.0)
	await mouse(find("lobby_door"), MOUSE_BUTTON_LEFT, true)
	# in Echtzeit: das Modell der Lobby lädt im Hintergrund, Bilder vergehen ohne Fenster viel schneller
	var t0 := Time.get_ticks_msec()
	while (Game.room_id == "workshop" or main.busy) and Time.get_ticks_msec() - t0 < 40000:
		await get_tree().process_frame
	expect(Game.room_id == "lobby", "Doppelklick auf die Tür führt in die Lobby")
	expect(main.player is Martin3D, "in der Lobby steht Martin 3D")
	main._load_room("area_52_hall", "")
	expect(main.player is Player3D, "in der gemalten Halle der Area 52 steht die 2D-Raum-Figur")
	print("ERGEBNIS: ", "OK" if errors == 0 else "%d Fehler" % errors)
	get_tree().quit(1 if errors else 0)
