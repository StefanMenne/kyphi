extends Room3D
## Im Zug: Streckenkarte mit allen fünf Zielen. Anfahren lassen sich nur Ziele mit gebautem Bahnhof
## (alle fünf), und nie der Bahnhof, an dem der Zug gerade steht. Martin ist hier nicht zu sehen; die Kamera dreht
## sich um die Mitte des Abteils. Maße wie in kyphi-assets/rooms3d/train_cabin/scene.py.

## Ziel -> [Name, Raum oder "" (noch nicht anfahrbar), Punkt auf der Karte (m)]
const STATIONS := {
	"museum": ["Museum", "museum_station", Vector2(-0.88, 0.44)],
	"abc": ["ABC GmbH", "abc_station", Vector2(0, 0.47)],
	"area52": ["Area 52", "area_52_station", Vector2(0.88, 0.44)],
	"inner_earth": ["Innenerde", "inner_earth_station", Vector2(-0.88, -0.38)],
	"antarctica": ["Antarktis", "antarctica_platform", Vector2(0.88, -0.38)],
}
const MAP_POS := Vector3(0, 1.32, 0.052)
const LEAF := 0.45                       # Weg eines Türblatts
const DOOR_FREE := Color(0.45, 1.0, 0.7)
const DOOR_LOCKED := Color(1.0, 0.16, 0.08)
## Ablauf der Fahrt (s), passend zum Ton: Anfahren, Bremsen, Stillstand
const RIDE_START := 0.8
const RIDE_BRAKE := 6.0
const RIDE_END := 9.5

var _maps: Array[RouteMap] = []
var _eye := Node3D.new()                 # Blickpunkt der Kamera
var _sound := AudioStreamPlayer.new()
var _shake := 0.0


func _init() -> void:
	show_player = false


static func current() -> String:
	return Game.value("station", "museum")


func reachable(sid: String) -> bool:
	return STATIONS[sid][1] != "" and sid != current()


func build() -> void:
	floor_poly = PackedVector2Array([Vector2(-0.05, 3.5), Vector2(0.05, 3.5), Vector2(0.05, 3.6), Vector2(-0.05, 3.6)])
	camera_box = AABB(Vector3(-1.1, 0.35, 0.5), Vector3(2.2, 2.0, 5.6))
	camera.max_dist = 3.2
	camera.view(0.0, 2.0, 2.9)
	entries = {"": [Vector3(0, 0, 3.55), 180.0, ""], "museum_station": [Vector3(0, 0, 3.55), 180.0, ""]}
	_eye.position = Vector3(0, 0, 2.2)
	add_child(_eye)
	mirror_in_floor(["floor"], 0.72)
	for model: Node3D in [_model, _mirror]:
		_maps.append(_add_map(model))
	_maps[1].below_floor()
	add_child(_sound)

	for sid in STATIONS:
		hotspot("st_" + sid, STATIONS[sid][0], "none")
	hotspot("cabin_door", "Tür zum Bahnsteig", "none")
	hotspot("seats", "Sitze", "none")
	hotspot("seats2", "Sitze", "none")
	add_parts("cabin_door", ["leaf_1", "leaf_2"])
	var verbs := {"cabin_door": "go"}
	for sid in STATIONS:
		verbs["st_" + sid] = "go"
		add_parts("st_" + sid, ["core_" + sid])
	set_verbs(verbs)
	_tint("watcher_light", DOOR_LOCKED)


func _add_map(model: Node3D) -> RouteMap:
	var map := RouteMap.new()
	map.position = MAP_POS
	model.add_child(map)
	var points := {}
	for sid in STATIONS:
		points[sid] = [STATIONS[sid][0], STATIONS[sid][2]]
	map.setup(points)
	return map


func place_player(from: String, pos = null) -> void:
	super(from, pos)
	camera.target = _eye
	camera.snap()


func refresh() -> void:
	for map in _maps:
		map.mark(current(), reachable)
	_tint("door_light", DOOR_FREE)


## Farbe eines Teils samt Spiegelbild (beide teilen sich das Material)
func _tint(part: String, color: Color) -> void:
	(_node(part).material_override as StandardMaterial3D).albedo_color = color


func display_name(hs: Dictionary) -> String:
	var hid: String = hs["id"]
	if hid.begins_with("st_") and hid.substr(3) == current():
		return hs["name"] + " (hier)"
	return hs["name"]


func on_enter(_from: String) -> void:
	if not Game.flag("cabin_seen"):
		Game.set_flag("cabin_seen")
		await say("Eine Streckenkarte. Fünf Ziele.")


func look(hid: String) -> void:
	if hid.begins_with("st_"):
		var sid := hid.substr(3)
		if sid == current():
			await say("%s. Da steht der Zug gerade." % STATIONS[sid][0])
		elif reachable(sid):
			await say("%s. Das Ziel leuchtet." % STATIONS[sid][0])
		else:
			await say("%s. Das Ziel ist dunkel." % STATIONS[sid][0])
		return
	match hid:
		"seats", "seats2":
			await say("Bequemer als jeder Stuhl im Museum.")
		"cabin_door":
			await say("Die Tür zum Bahnsteig.")
		_:
			await super(hid)


func use(hid: String) -> void:
	if hid.begins_with("st_"):
		var sid := hid.substr(3)
		if sid == current():
			await say("Da bin ich ja schon.")
		elif not reachable(sid):
			await say("Das Ziel ist dunkel. Dahin fährt der Zug nicht.")
		else:
			await travel(sid)
		return
	match hid:
		"cabin_door":
			await _open_door()
			await go(STATIONS[current()][1])
		"seats", "seats2":
			await say("Sitzen kann ich auch später.")
		_:
			await super(hid)


func travel(sid: String) -> void:
	var from := current()
	if Game.fast:
		Game.set_flag("station", sid)
	elif await _ride(from, sid):
		await _open_door()
	await go(STATIONS[sid][1])


## Die Kabine ruckt an, das Licht flackert und wird schwach, auf der Karte wandert ein Punkt zum Ziel.
## false: mit einem Klick übersprungen
func _ride(from: String, to: String) -> bool:
	_tint("door_light", DOOR_LOCKED)
	_sound.stream = preload("res://assets/sounds/train_ride.ogg")
	_sound.play()
	for map in _maps:
		map.ride(from, to, RIDE_START, RIDE_END - RIDE_START)
	_flicker()
	var t := create_tween()
	t.tween_interval(RIDE_START)
	t.tween_property(self, "_shake", 1.0, 1.5)
	t.tween_interval(RIDE_BRAKE - RIDE_START - 1.5)
	t.tween_property(self, "_shake", 0.0, RIDE_END - RIDE_BRAKE)
	# beim Anfahren drückt es in den Sitz, beim Bremsen nach vorn
	var push := create_tween().set_trans(Tween.TRANS_SINE)
	push.tween_interval(RIDE_START)
	push.tween_property(_eye, "position:z", 2.45, 1.4)
	push.tween_property(_eye, "position:z", 2.2, 2.5)
	push.tween_interval(RIDE_BRAKE - RIDE_START - 3.9)
	push.tween_property(_eye, "position:z", 1.95, 1.4)
	push.tween_property(_eye, "position:z", 2.2, RIDE_END - RIDE_BRAKE - 1.4)
	var started := Time.get_ticks_msec()
	await Game.main.ui.wait_or_skip(RIDE_END)
	Game.set_flag("station", to)
	refresh()
	if Time.get_ticks_msec() - started < RIDE_END * 950.0:
		_sound.stop()
		return false
	await Game.wait(0.5)
	return true


## Licht der Kabine: flackert beim Anfahren, bleibt während der Fahrt gedämpft, kommt beim Halten zurück
func _flicker() -> void:
	var t := create_tween()
	t.tween_interval(RIDE_START)
	for level: Array in [[0.3, 0.05], [0.9, 0.08], [0.2, 0.06], [0.75, 0.1], [0.5, 0.5]]:
		t.tween_method(_set_light, level[0], level[0], level[1])
	t.tween_interval(RIDE_BRAKE - RIDE_START)
	t.tween_method(_set_light, 0.5, 1.0, 1.6)


func _set_light(level: float) -> void:
	for mi: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		if mi.get_parent() is RouteMap or mi.name in ["door_light", "watcher_light"] or mi.name.begins_with("band_"):
			continue
		var m := mi.material_override as StandardMaterial3D
		if m and m.albedo_texture:
			m.albedo_color = Color(level, level, level, m.albedo_color.a)


func _open_door() -> void:
	if Game.fast:
		return
	_sound.stream = preload("res://assets/sounds/train_door.ogg")
	_sound.play()
	slide(["leaf_1"], Vector3(0, 0, -LEAF), 0.8)
	slide(["leaf_2"], Vector3(0, 0, LEAF), 0.8)
	await Game.wait(0.9)


## Zittern des fahrenden Zugs: Millimeter, ungleichmäßig
func _process(dt: float) -> void:
	super(dt)
	var t := Time.get_ticks_msec() / 1000.0
	_eye.position.x = _shake * (0.004 * sin(t * 23.0) + 0.006 * sin(t * 7.3))
	_eye.position.y = _shake * (0.005 * sin(t * 31.0) + 0.004 * sin(t * 11.7))
