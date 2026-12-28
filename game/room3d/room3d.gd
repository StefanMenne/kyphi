class_name Room3D
extends Room
## Schauplatz als 3D-Raum. Die Spiellogik (Hotspots, look/use/use_item, take, go) ist dieselbe wie bei Room; Geometrie
## kommt aus assets/rooms3d/<id>.glb (gebaut in kyphi-assets/rooms3d, geladen mit tools/fetch_rooms.gd). Licht und
## Material sind in dessen Texturen eingebrannt, deshalb wird der Raum ohne Lichtberechnung gezeichnet.
##
## Einheiten: Meter; x nach rechts, y nach oben, z zum Betrachter, Rückwand bei z = 0. Lauffläche, Eingänge
## und Laufpunkte sind hier (x, z) bzw. Vector3 in Metern statt Pixeln; es gibt keine game/rooms/<id>.json.
##
## Knoten im GLB: ein Hotspot heißt wie der Knoten <hid> oder tool_<hid>, der Schatten eines Gegenstands
## shadow_<hid>. Der Ursprung eines Türblatts liegt an der Angel.

## Klickflächen sind mindestens so groß (m)
const MIN_CLICK := 0.09
const DOOR_TIME := 0.9
## So weit (m) reichen Klicks auf Hotspots mindestens und auf den Boden höchstens
const CLICK_RANGE := 30.0
const WALK_RANGE := 90.0
const COLUMN_RADIUS := 0.68              # m, Schaft und etwas Abstand für die Kamera
const HIGHLIGHT := Color(1.0, 0.9, 0.5, 0.22)

## Bereich der Kamera (m), vom Raum in build() gesetzt
var camera_box := AABB(Vector3(-2, 0.2, 0.2), Vector3(4, 2, 6))
## Türen: hid -> Winkel des offenen Türblatts in Grad. Immer aus dem Raum hinaus, also von Martin weg (von beiden Seiten),
## sonst schwingt das Blatt durch ihn hindurch.
var doors := {}
var camera := Room3DCamera.new()
## Laufpunkte (x, z), wo der nächste Punkt der Lauffläche nicht passt: hid -> Vector2
var walks := {}

## Hotspots, in denen oder hinter denen andere liegen (Regal, Gitter): ein Klick meint zuerst das, was darin liegt
var containers: Array[String] = []

var _model: Node3D
## Am Boden gespiegeltes zweites Modell (mirror_in_floor) oder null
var _mirror: Node3D
## hid -> {node, shadow (oder null), body, center (Mitte in Weltkoordinaten)}
var _things := {}
## Bilder ohne Raumlicht (zweites Einbrennen, dark() im Bauskript): Material -> [hell, dunkel]
var _dark_textures := {}
var _env := Environment.new()
## Nahansicht (enter_close_up): Kamera, die sonst Martin folgt, und Knopf „Zurück“; null, wenn keine offen ist
var _follow_camera: Room3DCamera
var _back: CanvasLayer
var _hover := ""
var _highlight := StandardMaterial3D.new()
var _columns: Array[MeshInstance3D] = []


static func model_path(room_id: String) -> String:
	return "res://assets/rooms3d/%s.glb" % room_id


func setup() -> void:
	bg_size = Vector2(1344, 768)
	_model = (load(model_path(id)) as PackedScene).instantiate()
	add_child(_model)
	for mi: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		mi.material_override = _baked_material(mi)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_highlight.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_highlight.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_highlight.albedo_color = HIGHLIGHT
	_setup_environment()
	build()
	for hs in hotspots:
		_link_hotspot(hs)
	camera.box = camera_box
	add_child(camera)
	refresh()


func _baked_material(mi: MeshInstance3D) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var source := mi.mesh.surface_get_material(0) as StandardMaterial3D
	m.albedo_texture = source.albedo_texture
	if source.emission_texture:
		_dark_textures[m] = [source.albedo_texture, source.emission_texture]
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if mi.name.begins_with("shadow_"):
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


## Nahansicht: feste Kamera, Martin ist ausgeblendet und läuft nicht. Klicks und Gegenstände wirken wie sonst auf die
## Hotspots; welche hier gelten, sagt is_active() des Raums über in_close_up().
func enter_close_up(view: Transform3D) -> void:
	if in_close_up():
		return
	Game.main.player.stop()
	Game.main.player.hide()
	_follow_camera = camera
	_follow_camera.keys = false
	camera = Room3DCamera.new()
	add_child(camera)
	camera.global_transform = view
	camera.make_current()
	_back = CanvasLayer.new()
	_back.layer = 5      # unter der Oberfläche
	var b := Button.new()
	b.text = "Zurück"
	b.add_theme_font_size_override("font_size", 26)
	b.position = Vector2(bg_size.x / 2.0 - 90, 700)
	b.custom_minimum_size = Vector2(180, 52)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func(): if not Game.main.busy: leave_close_up())
	_back.add_child(b)
	add_child(_back)


## Fährt die Kamera der Nahansicht an eine andere Stelle
func move_close_up(view: Transform3D, time := 0.6) -> void:
	if Game.fast:
		camera.global_transform = view
		return
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(camera, "global_transform", view, time)
	await t.finished


func leave_close_up() -> void:
	if not in_close_up():
		return
	camera.queue_free()
	_back.queue_free()
	camera = _follow_camera
	_follow_camera = null
	camera.make_current()
	Game.main.player.show()


func in_close_up() -> bool:
	return _follow_camera != null


## Umgebungslicht; wirkt nur auf Martin, der Raum ist unbeleuchtet
func _setup_environment() -> void:
	var env := _env
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1.0, 0.95, 0.88)
	env.ambient_light_energy = 0.55
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)


## Raumlicht aus- oder einschalten (nur Räume mit zweitem Einbrennen); ambient: Umgebungslicht auf Martin. Die Lampen
## für Martin schaltet der Raum selbst.
func set_dark(on: bool, ambient: float) -> void:
	for m: StandardMaterial3D in _dark_textures:
		m.albedo_texture = _dark_textures[m][1 if on else 0]
	_env.ambient_light_energy = ambient


## Gerichtetes Licht für Martin (Grad)
func martin_light(rot_deg: Vector3, energy: float, color := Color(1.0, 0.95, 0.87)) -> Light3D:
	var l := DirectionalLight3D.new()
	l.rotation_degrees = rot_deg
	l.light_color = color
	l.light_energy = energy
	add_child(l)
	return l


## Lampe im Raum, deren Schein nur Martin trifft
func martin_lamp(pos: Vector3, energy: float, reach: float, color: Color) -> Light3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = color
	l.light_energy = energy
	l.omni_range = reach
	add_child(l)
	return l


## Dunst in der Tiefe des Raums und Lichthöfe (Breite halo in m) um die Lampen
func add_haze(color: Color, density: float, lamps: Array[Vector3], halo := 2.4) -> void:
	_env.fog_enabled = true
	_env.fog_light_color = color
	_env.fog_density = density
	_env.fog_sky_affect = 0.0
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.disable_fog = true
	m.albedo_color = Color(1.0, 0.86, 0.62, 0.5)
	m.albedo_texture = SoftShadow._blob_texture()
	var quad := QuadMesh.new()
	quad.size = Vector2(halo, halo)
	quad.material = m
	for p in lamps:
		var mi := MeshInstance3D.new()
		mi.mesh = quad
		mi.position = p
		add_child(mi)


## Figur an ihrem Platz (Npc3D); ein Hotspot npc_id gehört zu ihr, npc_id ist zugleich der Sprecher. size: siehe Npc3D
func add_npc3d(npc_id: String, glb: String, p: Vector3, yaw: float, size := 1.0) -> Npc3D:
	var n := Npc3D.new(glb, self, size)
	n.name = npc_id
	add_child(n)
	n.place(p, yaw)
	npcs[npc_id] = n
	return n


## Verbindet einen Hotspot mit seinem Knoten: Klickfläche aus den Maßen des Netzes, Laufpunkt davor
func _link_hotspot(hs: Dictionary) -> void:
	var hid: String = hs["id"]
	if npcs.has(hid):
		var npc: Npc3D = npcs[hid]
		npc.body.set_meta("id", hid)
		_things[hid] = {"node": npc, "shadow": null, "body": npc.body, "center": npc.position + Vector3(0, 1.3, 0)}
		hs["walk"] = floor_point(Vector3(walks[hid].x, 0, walks[hid].y))
		return
	var node := _node(hid) if _node(hid) else _node("tool_" + hid)
	if node == null:
		push_error("Hotspot %s hat keinen Knoten in %s.glb" % [hid, id])
		return
	var center := node.transform * node.mesh.get_aabb().get_center()
	_things[hid] = {"node": node, "shadow": _node("shadow_" + hid), "body": add_click_area(node, hid), "center": center}
	hs["walk"] = floor_point(center) if not walks.has(hid) else floor_point(Vector3(walks[hid].x, 0, walks[hid].y))


## Klickfläche des Hotspots hid aus den Maßen eines Netzes; auch für weitere Teile, die zum selben Hotspot gehören
func add_click_area(node: MeshInstance3D, hid: String) -> StaticBody3D:
	var aabb := node.mesh.get_aabb()
	var box := BoxShape3D.new()
	box.size = (aabb.size + Vector3.ONE * 0.02).max(Vector3.ONE * MIN_CLICK)
	var shape := CollisionShape3D.new()
	shape.shape = box
	shape.position = aabb.get_center()
	var body := StaticBody3D.new()
	body.add_child(shape)
	body.set_meta("id", hid)
	node.add_child(body)
	return body


## Wie add_click_area, aber genau nach der Form des Netzes: flache oder schräge Teile, deren Quader zu viel verdeckt
func add_click_shape(node: MeshInstance3D, hid: String) -> void:
	_click_body(node, hid, [[node.mesh.create_trimesh_shape(), Vector3.ZERO]])


## Klickfläche für verstreute Dinge (Vögel am Hang): je Feld der Größe cell (m) ein Quader um das, was dort steht
func add_click_cells(node: MeshInstance3D, hid: String, cell: float) -> void:
	var boxes := {}
	for v in node.mesh.get_faces():
		var key := Vector2i(floori(v.x / cell), floori(v.z / cell))
		boxes[key] = (boxes[key] as AABB).expand(v) if boxes.has(key) else AABB(v, Vector3.ZERO)
	var shapes := []
	for b: AABB in boxes.values():
		var box := BoxShape3D.new()
		box.size = b.size.max(Vector3.ONE * MIN_CLICK)
		shapes.append([box, b.get_center()])
	_click_body(node, hid, shapes)


## shapes: [Form, Mitte]
func _click_body(node: MeshInstance3D, hid: String, shapes: Array) -> void:
	var body := StaticBody3D.new()
	body.set_meta("id", hid)
	for s in shapes:
		var shape := CollisionShape3D.new()
		shape.shape = s[0]
		shape.position = s[1]
		body.add_child(shape)
	node.add_child(body)


func _node(n: String) -> MeshInstance3D:
	return _model.find_child(n, true, false) as MeshInstance3D


## Polierter Boden: zweites Modell, an y = 0 gespiegelt, darüber der etwas durchsichtige Boden. Aufruf in build();
## except: Teile, die unter den Boden reichen
func mirror_in_floor(floors: Array[String], alpha: float, except: Array[String] = []) -> void:
	_mirror = _model.duplicate()
	_mirror.scale.y = -1.0
	add_child(_mirror)
	for mi: MeshInstance3D in _mirror.find_children("*", "MeshInstance3D", true, false):
		if mi.name in floors or mi.name in except:
			mi.free()
	for n in floors:
		var m := _node(n).material_override as StandardMaterial3D
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color.a = alpha
		m.render_priority = -1      # vor Martins Schatten


## Teil und sein Spiegelbild, soweit vorhanden
func _with_mirror(n: String) -> Array[MeshInstance3D]:
	var found: Array[MeshInstance3D] = []
	for model: Node3D in [_model, _mirror]:
		var node := model.find_child(n, true, false) as MeshInstance3D if model else null
		if node:
			found.append(node)
	return found


## Verschiebt Teile samt Spiegelbild um by
func slide(names: Array[String], by: Vector3, time: float) -> void:
	for n in names:
		for node in _with_mirror(n):
			if time == 0.0:
				node.position += by
			else:
				create_tween().set_trans(Tween.TRANS_SINE).tween_property(node, "position", node.position + by, time)


## Gegenstand samt Schatten und Klickfläche zeigen oder verbergen
func show_thing(hid: String, on: bool) -> void:
	var t: Dictionary = _things[hid]
	show_part(t["node"].name, on)
	(t["body"] as StaticBody3D).collision_layer = 1 if on else 0
	if t["shadow"]:
		(t["shadow"] as Node3D).visible = on


## Teil samt Spiegelbild zeigen oder verbergen
func show_part(n: String, on: bool) -> void:
	for node in _with_mirror(n):
		node.visible = on


## Teil samt Spiegelbild langsam verschwinden lassen
func fade_out(n: String, time: float) -> void:
	var t := create_tween().set_parallel()
	for node in _with_mirror(n):
		var m := node.material_override as StandardMaterial3D
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
		t.tween_property(m, "albedo_color:a", 0.0, time)
	await t.finished
	show_part(n, false)


## Nächster begehbarer Punkt
func floor_point(p: Vector3) -> Vector3:
	var q := clamp_to_floor(Vector2(p.x, p.z))
	return Vector3(q.x, ground(q), q.y)


## Höhe des Bodens an (x, z), auf Treppen als Rampe; gilt auch neben der Lauffläche (Klicks auf den Boden)
func ground(_p: Vector2) -> float:
	return 0.0


## Normale des Bodens an (x, z); nur im Gelände geneigt
func ground_normal(_p: Vector2) -> Vector3:
	return Vector3.UP


## Zahl der Stufen ab dem Fuß der Treppe (Kommazahl), NAN neben der Treppe
func steps(_p: Vector2) -> float:
	return NAN


## Höhe für Martins Füße und Schatten: auf Treppen die Stufe
func ground_step(p: Vector2) -> float:
	return ground(p)


## Höhe, der Martins Füße in der Luft folgen: auf Treppen die Schräge durch die Stufenmitten
func ground_slope(p: Vector2) -> float:
	return ground(p)


## Weg auf der Lauffläche von a nach b (beide darauf) um ihre Ecken herum: Sichtbarkeitsgraph und A*
func way(a: Vector2, b: Vector2) -> PackedVector2Array:
	# etwas größer, damit Punkte und Kanten auf dem Rand als innen gelten
	var area := Geometry2D.offset_polygon(floor_poly, 0.02)[0]
	var points := PackedVector2Array([a, b])
	points.append_array(floor_poly)
	var star := AStar2D.new()
	for i in points.size():
		star.add_point(i, points[i])
		for j in i:
			if Geometry2D.clip_polyline_with_polygon(PackedVector2Array([points[j], points[i]]), area).is_empty():
				star.connect_points(j, i)
	var path := star.get_point_path(0, 1)
	return path.slice(1) if not path.is_empty() else PackedVector2Array([b])


# Schnittstelle zu main.gd

func create_player() -> Node:
	return Martin3D.new()


func place_player(from: String, pos = null) -> void:
	var p: Martin3D = Game.main.player
	var e: Array = entries.get(from, entries[""])
	p.position = floor_point(Vector3(pos.x, 0, pos.y)) if pos != null else e[0]
	p.set_yaw(e[1])
	camera.target = p
	camera.snap()
	camera.make_current()
	if e[2] != "":
		for leaf in _with_mirror(_door_leaf(e[2]).name):
			leaf.rotation.y = deg_to_rad(doors[e[2]])


## Säule, durch die die Kamera hindurchfahren darf: ausgeblendet, solange die Kamera in ihr steckt
func clear_from_inside(part: String) -> void:
	_columns.append(_node(part))


func _update_columns() -> void:
	for node in _columns:
		var d := camera.global_position - node.global_transform * node.get_aabb().get_center()
		node.visible = Vector2(d.x, d.z).length() > COLUMN_RADIUS


func saved_position() -> Vector2:
	var p: Vector3 = Game.main.player.position
	return Vector2(p.x, p.z)


func jump_player(hs: Dictionary) -> void:
	Game.main.player.stop()
	Game.main.player.position = hs["walk"]


func face_hotspot(hs: Dictionary, instant := false) -> void:
	Game.main.player.face(_things[hs["id"]]["center"], instant)


func face_for_look(hs: Dictionary) -> void:
	Game.main.player.stop()
	face_hotspot(hs)


## Boden unter dem Mauszeiger, null wenn der Sehstrahl keinen trifft
func walk_target(mouse: Vector2) -> Variant:
	if in_close_up():
		return null
	var dir := camera.ray(mouse)
	var from := camera.global_position
	var above := 0.0
	while above < minf(camera.far, WALK_RANGE):
		var t := above + 0.1
		if not _over_ground(from + dir * t):
			for i in 6:
				var mid := (above + t) / 2.0
				if _over_ground(from + dir * mid):
					above = mid
				else:
					t = mid
			return from + dir * t
		above = t
	return null


func _over_ground(p: Vector3) -> bool:
	return p.y > ground(Vector2(p.x, p.z))


## through: Körper, durch die der Klick hindurchgeht
func hotspot_at(mouse: Vector2, through: Array[RID] = []) -> Variant:
	if not containers.is_empty():
		var shells: Array[RID] = []
		for hid in containers:
			shells.append((_things[hid]["body"] as StaticBody3D).get_rid())
		var inside = _hit(mouse, through + shells)
		if inside:
			return inside
	return _hit(mouse, through)


func _hit(mouse: Vector2, through: Array[RID]) -> Variant:
	var from := camera.global_position
	var q := PhysicsRayQueryParameters3D.create(from, from + camera.ray(mouse) * maxf(camera.far, CLICK_RANGE))
	q.exclude = through
	var hit := camera.get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return null
	# Im Freien reichen Klickflächen auch unter die Erde (Schächte, Fundamente): dort liegt der Boden davor
	if camera.ground.is_valid() and not _over_ground(hit["position"] + Vector3(0, 0.05, 0)):
		return null
	var hid: String = hit["collider"].get_meta("id")
	return find_hotspot(hid) if is_active(hid) else null


func gesture_for(hs: Dictionary, with_item: bool, _feet = null) -> String:
	if in_close_up() or (hs["gesture"] == "none" and not with_item):
		return ""
	if hs["gesture"] in ["low", "hip", "high"]:
		return hs["gesture"]
	var up: float = (_things[hs["id"]]["center"] as Vector3).y / Martin3D.HEIGHT
	return "low" if up < GESTURE_LOW else ("hip" if up < GESTURE_HIGH else "high")


func close_entry_door(from: String) -> void:
	var door: String = entries.get(from, ["", "", ""])[2]
	if door != "":
		_swing(door, 0.0)


# Aktionen: wie in Room, aber der Gegenstand wandert in die Hand und die Tür schwingt auf

func take(item: String, line := "") -> void:
	var g := _pop_gesture()
	if g != "" and not Game.fast and not _things.has(item):
		await Game.main.player.gesture(g)      # steckt in etwas anderem, ist selbst nicht zu sehen
	elif g != "" and not Game.fast:
		var node: Node3D = _things[item]["node"]
		var home := node.transform
		var parent := node.get_parent()
		await Game.main.player.gesture(g, func():
			if _things[item]["shadow"]:
				_things[item]["shadow"].hide()
			node.reparent(Game.main.player.hand)
			var t := create_tween().set_parallel()
			t.tween_property(node, "position", Vector3(0, 0.08, 0), 0.15)
			t.tween_property(node, "scale", Vector3.ONE * 0.5, 0.15))
		node.hide()
		node.reparent(parent)
		node.transform = home
	Game.add_item(item)
	Game.set_flag("took_" + item)
	refresh()
	if line != "":
		await say(line)


## Gegenteil von take(): Martin trägt den Gegenstand sichtbar an seinen Platz zurück und stellt ihn ab. grip: Lage in
## der Hand
func put_back(item: String, grip: Transform3D) -> void:
	var player: Martin3D = Game.main.player
	var hs: Dictionary = find_hotspot(item)
	Game.remove_item(item)
	if Game.fast:
		await player.walk_to(hs["walk"])
		refresh()
		return
	var node: Node3D = _things[item]["node"]
	var home := node.transform
	var parent := node.get_parent()
	node.reparent(player.hand)
	node.transform = grip
	node.show()
	await player.walk_to(hs["walk"])
	await player.face(_things[item]["center"])
	await player.gesture(gesture_for(hs, true), func():
		node.reparent(parent)
		create_tween().set_trans(Tween.TRANS_SINE).tween_property(node, "transform", home, 0.2)
		if _things[item]["shadow"]:
			_things[item]["shadow"].show())
	refresh()


func go(room_id: String, door := "") -> void:
	var g := _pop_gesture()
	if door != "" and not Game.fast:
		await Game.main.player.gesture(g if g != "" else "hip", _swing.bind(door, doors[door]))
	await Game.main.change_room(room_id, id)


func _pop_gesture() -> String:
	var g: String = Game.main.pending_gesture
	Game.main.pending_gesture = ""
	return g


func _door_leaf(door: String) -> Node3D:
	return _things[door]["node"]


func _swing(door: String, deg: float) -> void:
	for leaf in _with_mirror(_door_leaf(door).name):
		create_tween().set_trans(Tween.TRANS_SINE).tween_property(leaf, "rotation:y", deg_to_rad(deg), DOOR_TIME)


# Maus: Hervorheben, Kamera

func _process(_dt: float) -> void:
	_update_columns()
	var main: Node = Game.main
	var blocked: bool = main.room != self or main.busy or main.ui.menu_open() or main.ui.actions_open()
	camera.keys = main.room == self and not main.ui.menu_open()
	var mouse := get_local_mouse_position()
	var hs = null if blocked or mouse.y >= bg_size.y or main.ui.hover_item != "" else hotspot_at(mouse)
	var hid: String = hs["id"] if hs else ""
	if hid == _hover:
		return
	if _hover != "":
		highlight(_hover, false)
	_hover = hid
	if hid != "":
		highlight(hid, true)


func highlight(hid: String, on: bool) -> void:
	var node: Node3D = _things[hid]["node"]
	var parts: Array = (node as Npc3D).meshes if node is Npc3D else [node]
	for mi: MeshInstance3D in parts:
		mi.material_overlay = _highlight if on else null


func _unhandled_input(e: InputEvent) -> void:
	if Game.main.ui.menu_open():
		return
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
		camera.orbit(e.relative)
	elif e is InputEventMouseButton and e.pressed and e.position.y < bg_size.y:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera.zoom(0.9)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera.zoom(1.1)
