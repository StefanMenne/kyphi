extends Node
## Speichern und Laden über die Menüs: Platz belegen, überschreiben, im Spiel und aus dem Titelmenü laden.
## Schreibt in ein eigenes Verzeichnis, die echten Spielstände bleiben unberührt.
## godot --headless --path . res://tests/save_slots.tscn   (Bilder nach $SHOTS, falls gesetzt; Rückgabewert 1 bei Fehler)

const DIR := "user://test_saves"

var main: Node
var out := OS.get_environment("SHOTS")
var errors := 0


func expect(ok: bool, what: String) -> void:
	if not ok:
		errors += 1
		print("!! FEHLER: ", what)


func clear_dir() -> void:
	for f in DirAccess.get_files_at(DIR):
		DirAccess.remove_absolute(DIR.path_join(f))


func labels() -> Array:
	return main.ui.menu_box.get_children().filter(func(b): return not b.is_queued_for_deletion()) \
			.map(func(b): return b.text)


## Menüknopf drücken, dessen Text so beginnt, und warten, bis das Spiel wieder bereit ist
func press(text: String) -> void:
	for b in main.ui.menu_box.get_children():
		if not b.is_queued_for_deletion() and b.text.begins_with(text):
			b.pressed.emit()
			await get_tree().process_frame
			while main.busy:
				await get_tree().process_frame
			return
	expect(false, "Menüpunkt fehlt: %s in %s" % [text, labels()])


func shot(n: String) -> void:
	if out:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join(n + ".png"))


func _ready() -> void:
	get_tree().create_timer(100.0).timeout.connect(func():
		print("!! FEHLER: hängt")
		get_tree().quit(1))
	DirAccess.make_dir_recursive_absolute(DIR)
	clear_dir()
	Game.save_dir = DIR
	main = load("res://game/main.tscn").instantiate()
	add_child(main)
	_run.call_deferred()


func _run() -> void:
	for rid in main.ROOMS:
		expect(SaveMenu.PLACES.has(rid), "Ort fehlt: " + rid)
	expect(labels() == ["Neues Spiel", "Beenden"], "Titelmenü ohne Spielstände")
	main.ui.hide_menu()
	Game.reset()
	await main.enter_game("workshop", "lobby")

	# Platz 1: Werkstatt; gespeichert wird, wo Martin nach dem Anhalten steht
	Game.add_item("brush")
	Game.set_flag("wind_levels", [0, 1, 2])
	main.player.walk_to(main.room.find_hotspot("altar_door")["walk"])
	await get_tree().create_timer(0.5).timeout
	main.pause_menu()
	expect(not "Spiel laden" in labels(), "Laden ohne belegten Platz")
	var pos: Vector2 = main.room.saved_position()
	await press("Spiel speichern")
	await press("1 ")
	expect("Museum, Werkstatt" in labels()[0], "Platz 1 zeigt den Ort: %s" % labels()[0])
	await shot("save")

	# weiterspielen, Platz 2, dann zurück zu Platz 1
	await press("Zurück")
	await press("Weiterspielen")
	Game.remove_item("brush")
	Game.add_item("ladder")
	Game.set_flag("later")
	await main.change_room("lobby", "workshop")
	main.pause_menu()
	await press("Spiel speichern")
	await press("2 ")
	await press("Zurück")
	await press("Spiel laden")
	expect(labels().size() == 3, "Laden zeigt nur belegte Plätze")
	await press("1 ")
	expect(Game.room_id == "workshop", "Raum")
	expect(Game.inventory == ["brush"], "Inventar")
	expect(not Game.flag("later") and Game.value("wind_levels").size() == 3, "Flags")
	expect(main.room.saved_position().distance_to(pos) < 0.01, "Position")
	expect(main.in_game and not main.ui.menu_open(), "Spiel läuft nach dem Laden")

	# Überschreiben erst nach Rückfrage
	main.pause_menu()
	await press("Spiel speichern")
	await press("2 ")
	await press("Abbrechen")
	expect("Lobby" in labels()[1], "Abbrechen lässt Platz 2")
	await press("2 ")
	await press("Platz 2")
	expect("Werkstatt" in labels()[1], "Platz 2 überschrieben")

	# aus dem Titelmenü laden; unlesbare Datei gilt als leer
	await press("Zurück")
	await press("Hauptmenü")
	FileAccess.open(DIR.path_join("slot_3.json"), FileAccess.WRITE).store_string("{kaputt")
	await shot("title")
	await press("Spiel laden")
	expect(labels().size() == 3, "unlesbarer Stand wird nicht angeboten")
	await shot("title_load")
	await press("2 ")
	expect(Game.room_id == "workshop" and main.in_game, "Laden aus dem Titelmenü")

	clear_dir()
	DirAccess.remove_absolute(DIR)
	print("ERGEBNIS: ", "OK" if errors == 0 else "%d Fehler" % errors)
	get_tree().quit(1 if errors else 0)
