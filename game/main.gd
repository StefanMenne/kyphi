extends Node
## Hauptszene: Raum mit Martin, Kamera, Eingabe, Sprachausgabe und Zwischenschnitte.

const VIEW_H := 768.0
const ROOMS := {
	"apartment": preload("res://game/rooms/apartment.gd"),
	"lobby": preload("res://game/rooms/lobby.gd"),
	"workshop": preload("res://game/rooms/workshop.gd"),
	"altar_room": preload("res://game/rooms/altar_room.gd"),
	"depot": preload("res://game/rooms/depot.gd"),
	"museum_station": preload("res://game/rooms/museum_station.gd"),
	"train_cabin": preload("res://game/rooms/train_cabin.gd"),
	"antarctica_platform": preload("res://game/rooms/antarctica_platform.gd"),
	"antarctica_control_room": preload("res://game/rooms/antarctica_control_room.gd"),
	"antarctica_observation": preload("res://game/rooms/antarctica_observation.gd"),
	"antarctica_airlock": preload("res://game/rooms/antarctica_airlock.gd"),
	"antarctica_antenna": preload("res://game/rooms/antarctica_antenna.gd"),
	"inner_earth_station": preload("res://game/rooms/inner_earth_station.gd"),
	"inner_earth_hydroponics": preload("res://game/rooms/inner_earth_hydroponics.gd"),
	"inner_earth_air_shaft": preload("res://game/rooms/inner_earth_air_shaft.gd"),
	"inner_earth_machine_room": preload("res://game/rooms/inner_earth_machine_room.gd"),
	"inner_earth_slip_ring": preload("res://game/rooms/inner_earth_slip_ring.gd"),
	"inner_earth_kitchen": preload("res://game/rooms/inner_earth_kitchen.gd"),
	"inner_earth_canteen": preload("res://game/rooms/inner_earth_canteen.gd"),
	"inner_earth_disc_hall": preload("res://game/rooms/inner_earth_disc_hall.gd"),
	"inner_earth_time_chamber": preload("res://game/rooms/inner_earth_time_chamber.gd"),
	"abc_station": preload("res://game/rooms/abc_station.gd"),
	"abc_safety_board": preload("res://game/rooms/abc_safety_board.gd"),
	"abc_blast_plan": preload("res://game/rooms/abc_blast_plan.gd"),
	"abc_ledger": preload("res://game/rooms/abc_ledger.gd"),
	"abc_workshop": preload("res://game/rooms/abc_workshop.gd"),
	"abc_store": preload("res://game/rooms/abc_store.gd"),
	"abc_payroll_office": preload("res://game/rooms/abc_payroll_office.gd"),
	"abc_manager_office": preload("res://game/rooms/abc_manager_office.gd"),
	"abc_machine_hall": preload("res://game/rooms/abc_machine_hall.gd"),
	"abc_chamber": preload("res://game/rooms/abc_chamber.gd"),
	"abc_rig_panel": preload("res://game/rooms/abc_rig_panel.gd"),
	"abc_photo": preload("res://game/rooms/abc_photo.gd"),
	"area_52_station": preload("res://game/rooms/area_52_station.gd"),
	"area_52_cliff_path": preload("res://game/rooms/area_52_cliff_path.gd"),
	"area_52_bay": preload("res://game/rooms/area_52_bay.gd"),
	"area_52_tide_pool": preload("res://game/rooms/area_52_tide_pool.gd"),
	"area_52_bird_station": preload("res://game/rooms/area_52_bird_station.gd"),
	"area_52_logbook": preload("res://game/rooms/area_52_logbook.gd"),
	"area_52_linen_strip": preload("res://game/rooms/area_52_linen_strip.gd"),
	"area_52_guest_house": preload("res://game/rooms/area_52_guest_house.gd"),
	"area_52_summons": preload("res://game/rooms/area_52_summons.gd"),
	"area_52_room_6": preload("res://game/rooms/area_52_room_6.gd"),
	"area_52_nest_box": preload("res://game/rooms/area_52_nest_box.gd"),
	"area_52_hall": preload("res://game/rooms/area_52_hall.gd"),
	"area_52_hall_rules": preload("res://game/rooms/area_52_hall_rules.gd"),
	"area_52_control_room": preload("res://game/rooms/area_52_control_room.gd"),
	"area_52_kessler_board": preload("res://game/rooms/area_52_kessler_board.gd"),
	"area_52_trip_board": preload("res://game/rooms/area_52_trip_board.gd"),
}
## Räume, die es nur noch in alten Spielständen gibt: Sie gehören jetzt zu einem anderen
const MERGED_ROOMS := {"inner_earth_lift_hatch": "inner_earth_hydroponics"}
const SPEAKER_COLORS := {
	"martin": Color("f4e8c8"),
	"ackermann": Color("ffb59a"),
	"cult1": Color("a9c8ff"),
	"cult2": Color("cdb6ff"),
	"elder": Color("a3e3c4"),
	"pjotr": Color("ffd27a"),
	"cook": Color("f0f0e0"),
	"guest": Color("c8d4ff"),
	"kowalke": Color("b8e0a0"),
	"siebert": Color("e8d090"),
	"brenner": Color("d8b0f0"),
	"mirko": Color("ffc080"),
	"guard": Color("c0c8d0"),
	"feddersen": Color("a8d8f0"),
	"voss": Color("e0a8ff"),
	"malin": Color("ffe08a"),
	"candidate_f": Color("d0d0d0"),
	"candidate_m": Color("f0b090"),
	"": Color("d8d8d8"),
}

var world := Node2D.new()
var camera := Camera2D.new()
## Martin: Player3D in gemalten Räumen, Martin3D in 3D-Räumen (Room.create_player)
var player: Node = Player3D.new()
## Klasse des Raums (3D oder nicht) -> Figur
var _players := {false: player}
var voice := AudioStreamPlayer.new()
var sfx := AudioStreamPlayer.new()
var ui: GameUI
var editor: LayoutEditor
var save_menu := SaveMenu.new(self)
var items := ItemLogic.new()
var preloader := RoomPreloader.new()
var room: Room
## Verlassene Räume; erst nach der laufenden Aktion freigeben, deren Skript noch auf den Raumwechsel wartet.
var _old_rooms: Array = []
var busy := false
var in_game := false
var selected := ""
## Geste der laufenden Aktion; sie spielt erst, wenn die Aktion etwas tut (Text, Notiz, Auswahl, Nehmen, Gehen),
## und entfällt, wenn der Raum nur ablehnt ("Nein.").
var pending_gesture := ""


func _ready() -> void:
	Game.main = self
	add_child(world)
	world.add_child(camera)
	camera.anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT
	camera.make_current()
	add_child(preloader)
	add_child(voice)
	add_child(sfx)
	ui = GameUI.new(self)
	add_child(ui)
	if OS.is_debug_build():
		editor = LayoutEditor.new(self)
		world.add_child(editor)
	if not Game.fast:
		title_menu()


## Beim Beenden freigeben, was gerade in keinem Raum hängt: die andere Martin-Figur (im Titelmenü beide) und
## verlassene Räume. Sonst meldet Godot Speicherlecks.
func _exit_tree() -> void:
	for p: Node in _players.values():
		if p.get_parent() == null:
			p.free()
	for r: Node in _old_rooms:
		r.free()
	_old_rooms.clear()


## Fenster schließen: speichern wie „Beenden“ im Pausenmenü. Mitten in einer Aktion (busy) nicht, sonst könnte ein
## halb abgelaufenes Skript im Spielstand landen; dann gilt der letzte Stand (Raumwechsel, Menü).
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and in_game and not busy:
		Game.save_game()


func title_menu() -> void:
	in_game = false
	var entries := [["Neues Spiel", new_game]]
	if Game.has_save():
		entries.push_front(["Fortsetzen", load_game])
	if SaveMenu.any_saved():
		entries.append(["Spiel laden", save_menu.show_load.bind(title_menu, true)])
	entries.append(["Beenden", get_tree().quit])
	ui.fade.color.a = 0.0
	ui.show_menu(entries, true)


func new_game() -> void:
	ui.hide_menu()
	Game.reset()
	await enter_game("apartment", "")


func load_game(save := Game.AUTO) -> void:
	ui.hide_menu()
	var data := Game.load_save(save)
	await enter_game(MERGED_ROOMS.get(data["room"], data["room"]), "", Vector2(data["x"], data["y"]))


func enter_game(room_id: String, from: String, pos = null) -> void:
	busy = true
	in_game = true
	select_item("")
	ui.fade.color.a = 1.0
	await _wait_for_model(room_id)
	_load_room(room_id, from, pos)
	await ui.fade_in(0.8)
	await room.on_enter(from)
	room.refresh()
	Game.save_game()
	_free_old_rooms()
	busy = false


func _free_old_rooms() -> void:
	for r in _old_rooms:
		r.queue_free()
	_old_rooms.clear()


## Cheatmenü (F10, nur in Debug-Builds): springt an bestimmte Stellen der Handlung.
func cheat_menu() -> void:
	if ui.actions_open():
		ui.hide_actions()
	var entries := [
		["Geheimtür im Altarraum öffnen", cheat_secret_door],
		["Gegenstände für die Antarktis geben", cheat_antarctica_items],
		["Zurück", ui.hide_menu],
	]
	ui.show_menu(entries)


## Gegenstände aus den noch nicht gebauten Orten (ABC GmbH, Innenerde), zum Ausprobieren der Antarktis.
func cheat_antarctica_items() -> void:
	ui.hide_menu()
	for item in ["thermos", "salt", "fuse", "duct_tape", "runner", "drill_battery_charged", "ladder", "caliper"]:
		Game.add_item(item)


## Paneel ab, Karte im Inventar, in den Altarraum und die Stahltür öffnen; weiter mit Lift und Bahnhof.
func cheat_secret_door() -> void:
	ui.hide_menu()
	player.stop()
	busy = true
	select_item("")
	Game.set_flag("panel_removed")
	Game.add_item("id_card")
	if Game.room_id != "altar_room":
		await change_room("altar_room", Game.room_id)
	room.refresh()
	await room.call("open_steel_door")
	_after_action()


func pause_menu() -> void:
	# sonst käme Martin hinter dem Menü an und die Aktion liefe los, während man speichert oder lädt
	player.stop()
	var entries := [
		["Weiterspielen", ui.hide_menu],
		["Spiel speichern", save_menu.show_save.bind(pause_menu)],
	]
	if SaveMenu.any_saved():
		entries.append(["Spiel laden", save_menu.show_load.bind(pause_menu)])
	entries.append_array([
		["Hauptmenü", func(): Game.save_game(); title_menu()],
		["Beenden", func(): Game.save_game(); get_tree().quit()],
	])
	ui.show_menu(entries)


# Räume

func change_room(room_id: String, from: String) -> void:
	ui.show_hint("")
	# Zähler der Raumwechsel: Dinge, die Zeit brauchen (Farbe trocknen), sind fertig, wenn Martin weg war
	Game.set_flag("rooms_entered", int(Game.value("rooms_entered", 0)) + 1)
	await ui.fade_out()
	await _wait_for_model(room_id)
	_load_room(room_id, from)
	await ui.fade_in()
	await room.close_entry_door(from)
	await room.on_enter(from)
	room.refresh()
	Game.save_game()


func _load_room(room_id: String, from: String, pos = null) -> void:
	if room:
		player.stop()
		player.get_parent().remove_child(player)
		world.remove_child(room)
		_old_rooms.append(room)
	room = ROOMS[room_id].new()
	room.id = room_id
	world.add_child(room)
	room.setup()
	var s := VIEW_H / room.bg_size.y
	room.scale = Vector2(s, s)
	var is_3d := room is Room3D
	if not _players.has(is_3d):
		_players[is_3d] = room.create_player()
	player = _players[is_3d]
	room.add_child(player)
	player.visible = room.show_player
	player.set_suit(room.suit)
	player.room = room
	room.place_player(from, pos)
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(room.bg_size.x * s)
	camera.limit_bottom = int(VIEW_H + 96)
	Game.room_id = room_id
	_follow(true)
	_preload_neighbours()


static func _is_3d(room_id: String) -> bool:
	return ROOMS.has(room_id) and (ROOMS[room_id] as GDScript).get_base_script() == Room3D


func _wait_for_model(room_id: String) -> void:
	if _is_3d(room_id):
		await preloader.wait_for(Room3D.model_path(room_id))


## Modelle dieses Raums und der Nachbarn bereithalten. Nachbarn sind die Räume, aus denen man hierher kommt (entries).
func _preload_neighbours() -> void:
	var paths: Array[String] = []
	for rid: String in [room.id] + room.entries.keys():
		if _is_3d(rid):
			paths.append(Room3D.model_path(rid))
	preloader.keep(paths)


func _follow(instant := false) -> void:
	var w := get_viewport().get_visible_rect().size.x
	var target := clampf(player.global_position.x - w / 2, 0, maxf(0, camera.limit_right - w))
	camera.position.x = target if instant else lerpf(camera.position.x, target, 0.12)


func _process(_dt: float) -> void:
	if room == null or not in_game:
		return
	if editor and editor.active:
		ui.set_hover("")
		return
	_follow()
	if busy or ui.menu_open() or ui.actions_open():
		ui.set_hover("")
		return
	var text := ""
	if ui.hover_item != "":
		text = Game.item_name(ui.hover_item)
		if selected != "" and selected != ui.hover_item:
			text = "Benutze %s mit %s" % [Game.item_name(selected), text]
	elif get_viewport().get_mouse_position().y < VIEW_H:
		var hs = room.hotspot_at(room.get_local_mouse_position())
		if hs:
			text = room.display_name(hs)
			if selected != "":
				text = "Benutze %s mit %s" % [Game.item_name(selected), text]
		elif selected != "":
			text = "Benutze %s mit …" % Game.item_name(selected)
	ui.set_hover(text)


# Eingabe

func _unhandled_input(event: InputEvent) -> void:
	if not in_game:
		return
	if editor and event is InputEventKey and event.pressed and event.keycode == KEY_F9 and not busy \
			and not room is Room3D:
		editor.toggle()
		return
	if OS.is_debug_build() and event is InputEventKey and event.pressed and event.keycode == KEY_F10 \
			and not busy and not (editor and editor.active):
		if ui.menu_open():
			ui.hide_menu()
		else:
			cheat_menu()
		return
	if editor and editor.active:
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if ui.actions_open():
			ui.hide_actions()
		elif ui.menu_open():
			ui.hide_menu()
		elif not busy:
			pause_menu()
		return
	if busy or ui.menu_open() or not (event is InputEventMouseButton and event.pressed):
		return
	if get_viewport().get_mouse_position().y >= VIEW_H:
		return
	var p := room.get_local_mouse_position()
	var hs = room.hotspot_at(p)
	if event.button_index == MOUSE_BUTTON_RIGHT:
		if selected != "":
			select_item("")
		elif hs:
			act(hs, "look")
	elif event.button_index == MOUSE_BUTTON_LEFT:
		# Doppelklick auf eine Tür: ohne Laufen direkt hindurch
		if event.double_click and hs and hs["verb"] == "go" and selected == "":
			room.jump_player(hs)
			act(hs, "use", true)
		# Türen und Durchgänge ohne Menü: direkt gehen
		elif hs and (selected != "" or hs["verb"] == "go"):
			act(hs, "use")
		elif hs:
			ui.show_actions(get_viewport().get_mouse_position(), room.display_name(hs), ["look", hs["verb"]],
				func(v): act(hs, "look" if v == "look" else "use"))
		else:
			select_item("")
			var goal = room.walk_target(p)
			if goal != null:
				player.walk_to(goal)


func select_item(item: String) -> void:
	selected = item
	ui.set_cursor_item(item)


## Zum Hotspot laufen und ansehen, benutzen oder den gewählten Gegenstand darauf anwenden. instant: ohne Drehung
## (Doppelklick auf Türen, Martin steht schon dort).
func act(hs: Dictionary, mode: String, instant := false) -> void:
	var item := selected
	if mode == "use" and not await player.walk_to(hs["walk"]):
		return
	if mode == "use":
		room.face_hotspot(hs, instant)
	else:
		room.face_for_look(hs)
	busy = true
	ui.set_hover("")
	if mode == "use":
		pending_gesture = room.gesture_for(hs, item != "", player.position)
	if mode == "look":
		await room.look(hs["id"])
	elif item != "":
		await room.use_item(hs["id"], item)
	else:
		await room.use(hs["id"])
	pending_gesture = ""
	_after_action()


func on_item_clicked(item: String, button: int) -> void:
	if busy or not in_game:
		return
	if button == MOUSE_BUTTON_RIGHT:
		await look_item(item)
	elif selected == "":
		ui.show_actions(get_viewport().get_mouse_position(), Game.item_name(item), ["look", "use"],
			func(v):
				if v == "look":
					look_item(item)
				else:
					select_item(item))
	elif selected == item:
		select_item("")
	else:
		player.stop()
		busy = true
		var other := selected
		select_item("")
		await items.combine(other, item)
		_after_action()


func look_item(item: String) -> void:
	player.stop()
	busy = true
	await items.look(item)
	_after_action()


func flush_gesture() -> void:
	if pending_gesture != "":
		var g := pending_gesture
		pending_gesture = ""
		await player.gesture(g)


func _after_action() -> void:
	_free_old_rooms()
	select_item("")
	if is_instance_valid(room):
		room.refresh()
	busy = false


# Sprache

func say(speaker: String, text: String, voice_id := "") -> void:
	await flush_gesture()
	if Game.fast:
		print("%s: %s" % [speaker if speaker != "" else "*", text])
		await get_tree().process_frame
		return
	var seconds := clampf(text.length() * 0.065, 1.6, 9.0)
	if voice_id == "":
		voice_id = Game.voice_for(speaker, text)
	if voice_id != "":
		var path := "res://assets/voices/%s.wav" % voice_id
		if ResourceLoader.exists(path):
			voice.stream = load(path)
			voice.play()
			seconds = voice.stream.get_length() + 0.35
	var anchor = room.speaker_anchor(speaker)
	if speaker == "martin" and player.visible:
		anchor = player.head_screen_pos()
	room.set_talking(speaker, true)
	if speaker == "martin":
		player.talking = true
	ui.show_line(text, SPEAKER_COLORS.get(speaker, Color.WHITE), anchor)
	await ui.wait_or_skip(seconds)
	voice.stop()
	ui.hide_line()
	player.talking = false
	if is_instance_valid(room):
		room.set_talking(speaker, false)


## Schrilles Piepen des Rauchmelders, im Code erzeugt.
func beep(seconds := 2.0) -> void:
	if Game.fast:
		return
	var rate := 22050
	var data := PackedByteArray()
	data.resize(int(rate * seconds) * 2)
	for i in int(rate * seconds):
		var t := float(i) / rate
		var on := fmod(t, 0.5) < 0.3
		var v := 0.0
		if on:
			v = 0.35 if fmod(t * 3150.0, 1.0) < 0.5 else -0.35
		data.encode_s16(i * 2, int(v * 32767))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = rate
	s.data = data
	sfx.stream = s
	sfx.play()


# Zwischenschnitte

func night_cut() -> void:
	await ui.fade_out(1.0)
	await ui.big_text("Feierabend.", 1.8)
	await ui.big_text("Nacht im Museum.\n3:00 Uhr", 2.5)
	await ui.big_text("Am nächsten Morgen", 2.0)
	await ui.fade_in(1.0)


func ending() -> void:
	Game.set_flag("ending")
	await ui.fade_out(2.0)
	await ui.big_text("Ende von Teil 1", 3.0)
	await ui.big_text("Teil 2\n\nDer Weg zur purpurnen Karte", 3.0)
	# Teller und Räucherkegel bleiben oben im Altarraum
	for item in ["cone_saucer", "incense_cone", "saucer"]:
		Game.remove_item(item)
	await ui.play_video("res://assets/videos/lift_down.ogv")
	_load_room("museum_station", "altar_room")
	await ui.fade_in(0.8)
	await room.close_entry_door("altar_room")
	await room.on_enter("altar_room")
	room.refresh()
	Game.save_game()


## Einfahrt in Stollen 7 (ABC GmbH): Martin sitzt in der Bombe. Clip in der Halle (erstes Bild = Ausschnitt der
## Kamera), Schwarzblende, Clip in der Kammer (letztes Bild = Ausschnitt beim Ankommen), dann harter Schnitt in den
## Raum.
func descent() -> void:
	ui.show_hint("")
	ui.set_hover("")
	player.visible = false
	await ui.play_video("res://assets/videos/abc_descent_hall.ogv")
	await ui.big_text("58 Meter tiefer", 1.4)
	await ui.play_video("res://assets/videos/abc_descent_chamber.ogv")
	Game.set_flag("rooms_entered", int(Game.value("rooms_entered", 0)) + 1)
	var from := room.id
	_load_room("abc_chamber", from)
	ui.fade.color.a = 0.0
	await room.on_enter(from)
	room.refresh()
	Game.save_game()
