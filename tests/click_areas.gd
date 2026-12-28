extends Node
## Klickflächen der 3D-Räume: Ist anzuklicken, was man sieht, und nur das? Zeichnet jeden Raum mit einer Farbe je Hotspot und
## vergleicht das Bild Punkt für Punkt mit hotspot_at(), je Hotspot in der Ansicht von seinem Laufpunkt aus.
## godot --path . res://tests/click_areas.tscn   (braucht ein Fenster; Rückgabewert 1 bei Fehler)
## ROOM=<raum>,<raum>: nur diese; PART=1/3: jeder dritte Raum ab dem ersten, für gleichzeitige Läufe; VERBOSE=1: alle Werte
## und Teile ohne Hotspot, die in den Maßen eines Hotspots liegen (gehören sie dazu? add_parts()); SHOTS=<Ordner>: die eingefärbten Bilder

const STEP := 20                 # Abstand der geprüften Bildpunkte
const REACH := 12                # so weit daneben darf ein Klick noch gelten (RoomPicker.NEAR)
const MIN_SEEN := 15             # so viele geprüfte Punkte, damit ein Anteil etwas aussagt
const MISSING := 0.12            # höchstens so viel Sichtbares ohne Reaktion
const BESIDE := 0.10             # höchstens so viele Klicks neben dem Ding
const BESIDE_FIGURE := 0.25      # Figuren: Quader je Knochen, etwas großzügiger
## Hotspots, die absichtlich anders gelten: Raum -> Hotspots
const EXCEPT := {"inner_earth_disc_hall": ["discs"]}

var main: Node
var errors := 0
var verbose := OS.get_environment("VERBOSE") != ""
var _paint := {}


func _ready() -> void:
	main = load("res://game/main.tscn").instantiate()
	add_child(main)
	_run.call_deferred()


func _run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	main.ui.hide_menu()
	main.ui.visible = false
	main.set_process_unhandled_input(false)
	Game.saving = false
	var only := OS.get_environment("ROOM").split(",", false)
	var part := OS.get_environment("PART").split("/", false)
	var rooms: Array = main.ROOMS.keys().filter(func(rid): return main.ROOMS[rid].get_base_script() == Room3D and (only.is_empty() or rid in only))
	for i in rooms.size():
		if part.is_empty() or i % int(part[1]) == int(part[0]) - 1:
			await _check_room(rooms[i])
	print("ERGEBNIS: ", "OK" if errors == 0 else "%d Fehler" % errors)
	get_tree().quit(1 if errors else 0)


func _check_room(rid: String) -> void:
	var t0 := Time.get_ticks_msec()
	Game.reset()
	main.in_game = true
	main._load_room(rid, "")
	await get_tree().create_timer(0.2).timeout
	var room: Room3D = main.room
	if room.camera.first_person:
		return
	main.player.visible = false
	room.set_process(false)
	var ids: Array = room.hotspots.map(func(hs): return hs["id"]).filter(func(hid): return room.is_active(hid))
	var count := {}      # hid -> [gesehen, ohne Reaktion, daneben]
	var lost := {}
	for hid in ids:
		count[hid] = [0, 0, 0]
	room.camera.set_process(false)
	for hid in ids:
		var walk: Vector3 = room.find_hotspot(hid)["walk"]
		var to: Vector3 = room._things[hid]["center"] - walk
		main.player.position = walk
		room.camera.view(rad_to_deg(atan2(-to.x, -to.z)), 10.0, 5.0)
		room.camera.snap()
		await _compare(room, ids, count, lost, hid)
	for hid in ids:
		var c: Array = count[hid]
		var bad: bool = c[0] >= MIN_SEEN and (c[1] > c[0] * MISSING or c[2] > c[0] * (BESIDE_FIGURE if room.npcs.has(hid) else BESIDE))
		if bad and not hid in EXCEPT.get(rid, []):
			errors += 1
			print("!! FEHLER: ", rid, " ", hid, " gesehen, ohne Reaktion, daneben: ", c)
		elif verbose:
			print("ok ", rid, " ", hid, " ", c)
	if verbose:
		for k in lost:
			if lost[k] > MIN_SEEN:
				print("TEIL ", rid, " ", k, " ", lost[k])
	print("%s: %d Hotspots, %.1f s" % [rid, ids.size(), (Time.get_ticks_msec() - t0) / 1000.0])


func _compare(room: Room3D, ids: Array, count: Dictionary, lost: Dictionary, view: String) -> void:
	var image := await _painted(room, ids)
	if OS.get_environment("SHOTS"):
		image.save_png(OS.get_environment("SHOTS").path_join("click_%s_%s.png" % [room.id, view]))
	var k := image.get_width() / 1344.0
	for y in range(STEP / 2, 768, STEP):
		for x in range(STEP / 2, 1344, STEP):
			var seen := _id_at(image, Vector2(x, y) * k, ids)
			var hs = room.hotspot_at(Vector2(x, y))
			var click: String = hs["id"] if hs else ""
			if seen != "":
				count[seen][0] += 1
				if click == "":
					count[seen][1] += 1
			if click != "" and click != seen and not _near(image, Vector2(x, y) * k, k, click, ids) and not _has_glass(room, click):
				count[click][2] += 1
			if verbose and click == "":
				_note_part(room, Vector2(x, y), ids, lost)


## Bild des Raums, jeder Hotspot in seiner Farbe, alles andere schwarz
func _painted(room: Room3D, ids: Array) -> Image:
	var before := []
	for mi: MeshInstance3D in room.find_children("*", "MeshInstance3D", true, false):
		if not mi.is_visible_in_tree():
			continue
		before.append([mi, mi.material_override, mi.material_overlay, mi.visible])
		var figure := mi.get_parent()
		while figure and not figure is Npc3D:
			figure = figure.get_parent()
		var hid: String = String(figure.name) if figure else room._picker.owner_of(mi)
		if figure and not mi in (figure as Npc3D).meshes:
			hid = ""      # Schatten, Mund
			mi.visible = false
		if room._picker.is_glass(mi) or (figure == null and not mi in room._picker._parts):      # Glas, Schatten, Lichthöfe
			mi.visible = false
		mi.material_override = _color_material(ids.find(hid))
		mi.material_overlay = null
	for mm: MultiMeshInstance3D in room.find_children("*", "MultiMeshInstance3D", true, false):
		before.append([mm, mm.material_override, mm.material_overlay, mm.visible])
		mm.visible = false
	var env := room._env
	var old := [env.tonemap_mode, env.fog_enabled, env.adjustment_enabled, env.glow_enabled, env.background_mode]
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.fog_enabled = false
	env.adjustment_enabled = false
	env.glow_enabled = false
	env.background_mode = Environment.BG_COLOR
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	for b in before:
		b[0].material_override = b[1]
		b[0].material_overlay = b[2]
		b[0].visible = b[3]
	env.tonemap_mode = old[0]
	env.fog_enabled = old[1]
	env.adjustment_enabled = old[2]
	env.glow_enabled = old[3]
	env.background_mode = old[4]
	return image


func _color(i: int) -> Color:
	return Color(0.2 + 0.2 * (i % 5), 0.2 + 0.2 * (i / 5 % 5), 1.0 if i % 2 else 0.4)


func _color_material(i: int) -> StandardMaterial3D:
	if not _paint.has(i):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.disable_fog = true
		m.albedo_color = _color(i) if i >= 0 else Color.BLACK
		_paint[i] = m
	return _paint[i]


func _id_at(image: Image, p: Vector2, ids: Array) -> String:
	if not Rect2(Vector2.ZERO, image.get_size()).has_point(p):
		return ""
	var c := image.get_pixelv(p)
	if c.b < 0.3:
		return ""
	for i in ids.size():
		var d := _color(i)
		if absf(c.r - d.r) + absf(c.g - d.g) + absf(c.b - d.b) < 0.08:
			return ids[i]
	return ""


func _near(image: Image, p: Vector2, k: float, hid: String, ids: Array) -> bool:
	for r in range(3, REACH + 1, 3):
		for i in 12:
			if _id_at(image, p + Vector2.from_angle(i * TAU / 12.0) * r * k, ids) == hid:
				return true
	return false


func _has_glass(room: Room3D, hid: String) -> bool:
	return room._picker.has_niche(hid) or room._picker.parts_of(hid).any(room._picker.is_glass)


## Teil ohne Hotspot unter dem Punkt, das in den Maßen eines Hotspots liegt
func _note_part(room: Room3D, at: Vector2, ids: Array, lost: Dictionary) -> void:
	var from := room.camera.global_position
	var dir := room.camera.ray(at)
	var far := INF
	var part: MeshInstance3D
	for s in room._picker._seen:
		if s[0] is MeshInstance3D and s[1] == "":
			var hit := (s[5] as TriangleMesh).intersect_ray(s[4] * from, (s[4].basis * dir).normalized())
			if not hit.is_empty() and from.distance_to(s[0].global_transform * hit["position"]) < far:
				far = from.distance_to(s[0].global_transform * hit["position"])
				part = s[0]
	if part == null:
		return
	for hid in ids:
		var node: Node3D = room._things[hid]["node"]
		if node is MeshInstance3D and node.get_aabb().grow(0.03).has_point(node.global_transform.affine_inverse() * (from + dir * far)):
			var k := "%s <- %s" % [hid, part.name]
			lost[k] = lost.get(k, 0) + 1
