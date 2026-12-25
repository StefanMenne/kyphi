extends Room3D
## Innenerde: Luftschacht aus Martins Sicht (concept/inner_earth.md, „Luftschacht“). Oberer Lauf vom Gitter zum Bahnhof über die
## Klappe zur Hydroponik zum Steigschacht, ein Stockwerk hinab, unterer Lauf über den Rost der Küchenhaube zum Gitter des
## Maschinenraums. Maße wie in kyphi-assets/rooms3d/inner_earth_air_shaft/scene.py.
##
## Martin ist nicht zu sehen, die Kamera kriecht. Er hält an vier Stellen (shaft_pos: "station", "flap", "bottom", "end") und
## kann sich dort umsehen. Über den Haubenrost kommt er nur bei Dunst in der Küche (Wetteralarm), sonst sieht ihn der Koch.

const STATION := preload("res://game/rooms/inner_earth_station.gd")
const COOK := "res://assets/characters/cook3d/cook.glb"
const ORDER := ["station", "flap", "bottom", "end"]
const UP := 3.0                          # Boden des oberen Laufs
const EYE := 0.34                        # Augen über dem Boden
const RISER := 1.75
const COOK_POS := Vector3(3.15, -2.98, 0.35)
## Suppe in den drei Töpfen: Mitte der Oberfläche
const SOUP: Array[Vector3] = [Vector3(3.93, -1.80, -0.72), Vector3(3.93, -1.85, -0.08), Vector3(3.93, -1.78, 0.62)]
const FORWARD := -90.0                   # Blickrichtung (Grad) zum Maschinenraum hin
const BACK := 90.0
const COVER_OPEN := -115.0               # Grad, das Endgitter klappt nach unten auf
const CRAWL_SPEED := 1.0                 # m/s
const TURN_SPEED := 110.0                # Grad/s

## Haltepunkte: [Auge, Blickrichtung, Neigung nach unten]
const STOPS := {
	"station": [Vector3(-1.85, UP + EYE, 0), FORWARD, 6.0],
	"flap": [Vector3(-0.62, UP + EYE, 0), FORWARD, 24.0],
	"bottom": [Vector3(2.42, EYE, 0), FORWARD, 50.0],
	"end": [Vector3(5.1, EYE, 0), FORWARD, 0.0],
}
## Weg von einem Haltepunkt zum nächsten; zur Klappe kommt Martin von beiden Seiten und hält jeweils davor
const WAYS := {
	"station flap": [["flap"]],
	"flap station": [[Vector3(-1.85, UP + EYE, 0), BACK, 4.0]],
	"flap bottom": [[Vector3(1.1, UP + EYE, 0), FORWARD, 34.0], [Vector3(RISER, UP + EYE, 0.1), 0.0, 24.0],
		[Vector3(RISER, EYE, 0.1), 0.0, 4.0], ["bottom"]],
	"bottom flap": [[Vector3(RISER, EYE, 0.1), 0.0, -36.0], [Vector3(RISER, UP + EYE, 0.1), 0.0, 0.0],
		[Vector3(0.74, UP + EYE, 0), BACK, 24.0]],
	"bottom end": [[Vector3(3.5, EYE, 0), FORWARD, 22.0], ["end"]],
	"end bottom": [[Vector3(3.5, EYE, 0), BACK, 16.0], [Vector3(2.42, EYE, 0), BACK, -12.0]],
}
## Weitere Teile, die beim Anklicken zu einem Hotspot gehören
const ALSO := {"upper_duct": ["upper_duct_2"], "lower_duct": ["lower_duct_2"], "station_grille": ["view_station", "station_leaf"],
	"flap": ["view_hydroponics", "flap_leaf"], "end_grille": ["view_machine_room", "tool_end_cover"],
	"hood_grating": ["hood", "range", "pots", "kitchen_floor", "kitchen_walls"]}
const DUCTS := ["upper_duct", "lower_duct", "riser"]
const FLICKER: Array[String] = ["lower_duct_2", "end_grille", "tool_end_cover", "view_machine_room"]

var cook: Npc3D
var _eye := Node3D.new()                 # Blickpunkt der Kamera
var _haze: Array[GeometryInstance3D] = []
var _crawl_sound := AudioStreamPlayer.new()
var _pots_sound := AudioStreamPlayer3D.new()
var _crawling := 0.0                     # 0..1, wie stark die Kamera beim Kriechen wippt
var _next_flicker := 0.0


func _init() -> void:
	show_player = false


static func spot() -> String:
	return Game.value("shaft_pos", "station")


static func haze() -> bool:
	return STATION.weather_alarm()


func build() -> void:
	floor_poly = PackedVector2Array([Vector2(-0.05, -0.05), Vector2(0.05, -0.05), Vector2(0.05, 0.05), Vector2(-0.05, 0.05)])
	camera_box = AABB(Vector3(-3, -1, -1), Vector3(10, 6, 2))
	camera.first_person = true
	camera.min_pitch = -75.0
	camera.max_pitch = 75.0
	entries = {"": [Vector3.ZERO, 0.0, ""], "inner_earth_station": [Vector3.ZERO, 0.0, ""],
		"inner_earth_hydroponics": [Vector3.ZERO, 0.0, ""], "inner_earth_machine_room": [Vector3.ZERO, 0.0, ""]}
	add_child(_eye)
	martin_light(Vector3(-65, 20, 0), 0.6, Color(0.94, 1.0, 0.97))
	martin_lamp(Vector3(3.6, -1.0, 0.1), 0.9, 2.4, Color(1.0, 0.80, 0.54))
	walks = {"cook": Vector2.ZERO}
	cook = add_npc3d("cook", COOK, COOK_POS, 90.0)
	for at in SOUP:
		add_child(Steam.new(at))
	# Dunst: dicht unter dem Rost, im Kanal dünner
	_haze = [Steam.new(Vector3(3.4, -0.45, 0), Vector3(0.85, 0.05, 0.4), 22, 0.5, 0.65, 0.2),
		Steam.new(Vector3(3.4, -0.05, 0), Vector3(1.0, 0.02, 0.25), 20, 0.42, 0.38, 0.2)]
	for s: Steam in _haze:
		((s.mesh as QuadMesh).material as StandardMaterial3D).albedo_color *= Color(0.97, 0.95, 0.92)
		s.draw_on_top()
		add_child(s)
	add_child(_veil())
	_crawl_sound.stream = _looped(preload("res://assets/sounds/duct_crawl.ogg"))
	_crawl_sound.volume_db = -8.0
	add_child(_crawl_sound)
	_pots_sound.stream = _looped(preload("res://assets/sounds/kitchen_pots.ogg"))
	_pots_sound.position = Vector3(3.6, -0.6, 0)
	_pots_sound.volume_db = -4.0
	_pots_sound.unit_size = 1.5
	_pots_sound.max_distance = 7.0
	_pots_sound.autoplay = true
	add_child(_pots_sound)
	hotspot("station_grille", "Gitter zum Bahnhof", "none")
	hotspot("upper_duct", "Oberer Kanal", "none")
	hotspot("flap", "Klappe zur Hydroponik", "none")
	hotspot("riser", "Steigschacht", "none")
	hotspot("lower_duct", "Unterer Kanal", "none")
	hotspot("hood_grating", "Rost über der Küche", "none")
	hotspot("cook", "Koch", "none")
	hotspot("end_grille", "Gitter am Ende", "none")
	set_verbs({"station_grille": "go", "flap": "go", "riser": "go", "end_grille": "go", "upper_duct": "go", "lower_duct": "go",
		"hood_grating": "go"})


## Gleichmäßiger Schleier unter dem Dunst: Zwischen den Schwaden darf man nicht sehen, dass der Koch ausgeblendet ist
func _veil() -> MeshInstance3D:
	var plane := PlaneMesh.new()
	plane.size = Vector2(1.96, 1.7)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(0.66, 0.62, 0.56, 0.93)
	plane.material = m
	var mi := MeshInstance3D.new()
	mi.mesh = plane
	mi.position = Vector3(3.38, -0.5, 0)
	_haze.append(mi)
	return mi


func setup() -> void:
	super()
	for hid: String in ALSO:
		for part: String in ALSO[hid]:
			add_click_area(_node(part), hid)


func _looped(stream: AudioStreamOggVorbis) -> AudioStreamOggVorbis:
	stream.loop = true
	return stream


## Die Kamera steckt mitten in den Kanälen: Klickfläche ist das Netz selbst, von beiden Seiten
func add_click_area(node: MeshInstance3D, hid: String) -> StaticBody3D:
	var net := node.mesh.create_trimesh_shape()
	net.backface_collision = true
	var shape := CollisionShape3D.new()
	shape.shape = net
	var body := StaticBody3D.new()
	body.add_child(shape)
	body.set_meta("id", hid)
	node.add_child(body)
	return body


## Die Kanäle umgeben die Kamera; sie aufzuhellen, würde das ganze Bild ändern
func highlight(hid: String, on: bool) -> void:
	if hid not in DUCTS:
		super(hid, on)


func refresh() -> void:
	_show_haze()
	cook.visible = not haze()
	cook.body.collision_layer = 0 if haze() else 1
	_node("tool_end_cover").rotation.z = deg_to_rad(COVER_OPEN if Game.flag("machine_grille_open") else 0.0)


## Nur im unteren Lauf: Der Dunst wird über die Wände hinweg gezeichnet
func _show_haze() -> void:
	for s in _haze:
		s.visible = haze() and _eye.position.y + Room3DCamera.LOOK_AT_Y < 1.2


func place_player(from: String, pos = null) -> void:
	var at: String = {"inner_earth_station": "station", "inner_earth_hydroponics": "flap", "inner_earth_machine_room": "end"}.get(from, spot())
	Game.set_flag("shaft_pos", at)
	super(from, pos)
	var stop: Array = STOPS[at]
	_look(stop[0], BACK if from == "inner_earth_machine_room" else stop[1], stop[2])
	camera.target = _eye
	camera.snap()
	refresh()


func _look(eye: Vector3, yaw: float, pitch: float) -> void:
	_eye.position = eye - Vector3(0, Room3DCamera.LOOK_AT_Y, 0)
	camera.view(yaw, pitch, 0.0)


func walk_target(_mouse: Vector2) -> Variant:
	return null


func on_enter(_from: String) -> void:
	if not Game.flag("air_shaft_seen"):
		Game.set_flag("air_shaft_seen")
		await say("Eng, staubig, und es zieht. Ein echter Bergwerksschacht.")


func look(hid: String) -> void:
	match hid:
		"station_grille":
			await say("Kaltes, weißes Licht. Dahinter die Terrasse am Bahnhof.")
		"upper_duct":
			await say("Der obere Kanal. Gerade so hoch, dass ich auf allen vieren durchpasse.")
		"flap":
			await say("Rosaviolettes Licht von unten. Die Klappe zur Hydroponik.")
		"riser":
			await say("Ein Steigschacht mit Sprossen, ein Stockwerk tief.")
		"lower_duct":
			await say("Der untere Kanal. Mittendrin nur ein Rost, und darunter die Küche.")
		"hood_grating":
			if haze():
				await say("Durch den Rost quillt Dampf. Darin sieht mich keiner.")
			else:
				await say("Ein Gitterrost. Darunter brodelt der Herd. Und am Herd steht der Koch.")
		"cook":
			await say("Der Koch. Er müsste nur einmal nach oben schauen.")
		"end_grille":
			await say("Blaues Flackern. Dahinter brummt etwas Großes.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"station_grille":
			await crawl_to("station")
			await _lean(Vector3(-2.3, UP + EYE, 0), BACK, 8.0)
			await go("inner_earth_station")
		"upper_duct":
			await crawl_to("station" if spot() == "flap" else "flap")
		"flap":
			await crawl_to("flap")
			await _lean(Vector3(-0.3 if _eye.position.x < 0.0 else 0.4, UP + EYE, 0), camera.aim().x, 58.0)
			await narrate("[Durch die Klappe, über die Regalsprossen hinunter.]")
			await go("inner_earth_hydroponics")
		"riser":
			await crawl_to("flap" if spot() in ["bottom", "end"] else "bottom")
		"lower_duct", "hood_grating":
			await crawl_to("end" if spot() != "end" else "bottom")
		"cook":
			await refuse("Bloß nicht auf mich aufmerksam machen.")
		"end_grille":
			await crawl_to("end")
			if spot() != "end":
				return
			await _open_cover()
			await _lean(Vector3(5.6, EYE, 0), FORWARD, 6.0)
			await narrate("[Durch das Gitter, über die Werkbank hinunter.]")
			await go("inner_earth_machine_room")
		_:
			await super(hid)


## Kriecht zur Stelle to, ein Klick überspringt eine Strecke. Über den Haubenrost, hin wie zurück, nur bei Dunst.
func crawl_to(to: String) -> void:
	while spot() != to:
		var i := ORDER.find(spot())
		var next: String = ORDER[i + signi(ORDER.find(to) - i)]
		if "end" in [spot(), next] and not haze():
			await refuse("Über den offenen Rost, direkt über dem Herd? Da sieht mich der Koch.")
			return
		var points := []
		for p: Array in WAYS["%s %s" % [spot(), next]]:
			points.append(STOPS[p[0]] if p.size() == 1 else p)
		await _crawl(points)
		Game.set_flag("shaft_pos", next)


func _open_cover() -> void:
	if Game.flag("machine_grille_open"):
		return
	Game.set_flag("machine_grille_open")
	if not Game.fast:
		var t := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_property(_node("tool_end_cover"), "rotation:z", deg_to_rad(COVER_OPEN), 0.6)
		await t.finished
	refresh()


## Ein Stück vor, bis dicht an die Öffnung
func _lean(eye: Vector3, yaw: float, pitch: float) -> void:
	await _crawl([[eye, yaw, pitch]])


## Kamerafahrt durch die Punkte [Auge, Blickrichtung, Neigung]
func _crawl(points: Array) -> void:
	var last: Array = points[-1]
	if Game.fast:
		_look(last[0], last[1], last[2])
		return
	var t := create_tween()
	var total := 0.0
	var at := _eye.position + Vector3(0, Room3DCamera.LOOK_AT_Y, 0)
	var aim := camera.aim()
	for p: Array in points:
		var want := Vector2(aim.x + wrapf(p[1] - aim.x, -180.0, 180.0), p[2])
		var time := maxf(maxf(at.distance_to(p[0]) / CRAWL_SPEED, (want - aim).length() / TURN_SPEED), 0.1)
		var from := at
		var from_aim := aim
		t.tween_method(func(k: float):
			var a := from_aim.lerp(want, smoothstep(0.0, 0.7, k))
			_look(from.lerp(p[0], k), a.x, a.y), 0.0, 1.0, time)
		total += time
		at = p[0]
		aim = want
	_crawling = 1.0
	_crawl_sound.play(randf_range(0.0, 5.0))
	var started := Time.get_ticks_msec()
	await Game.main.ui.wait_or_skip(total)
	t.kill()
	_crawling = 0.0
	_crawl_sound.stop()
	_look(at, aim.x, aim.y)
	if Time.get_ticks_msec() - started < total * 950.0:
		camera.snap()


func _process(dt: float) -> void:
	super(dt)
	_show_haze()
	var t := Time.get_ticks_msec() / 1000.0
	# Hände und Knie: leichtes Heben und Wiegen
	camera.v_offset = lerpf(camera.v_offset, _crawling * 0.012 * absf(sin(t * 4.2)), minf(dt * 8.0, 1.0))
	camera.h_offset = lerpf(camera.h_offset, _crawling * 0.010 * sin(t * 4.2), minf(dt * 8.0, 1.0))
	# Bürstenfeuer der Schleifringe
	_next_flicker -= dt
	if _next_flicker < 0.0:
		_next_flicker = randf_range(0.05, 0.16)
		var level := randf_range(0.78, 1.0)
		for part in FLICKER:
			(_node(part).material_override as StandardMaterial3D).albedo_color = Color(level, level, minf(level * 1.06, 1.0))
