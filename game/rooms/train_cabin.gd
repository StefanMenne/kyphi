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
const GLASS := Vector2(2.64, 1.5)        # Glaswand
const EYE := Vector3(0, 0, 2.2)          # Blickpunkt der Kamera im Stand

var _maps: Array[RouteMap] = []
var _eye := Node3D.new()                 # Blickpunkt der Kamera
var _sound := AudioStreamPlayer.new()
var _tunnel := TrainTunnel.new()
var _riding := false
var _lens: float                         # Bildhöhe der Kamera im Stand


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
	_eye.position = EYE
	_lens = camera.size
	add_child(_eye)
	mirror_in_floor(["floor"], 0.72)
	for model: Node3D in [_model, _mirror]:
		_maps.append(_add_map(model))
	_maps[1].below_floor()
	add_child(_sound)
	_tunnel.add_window(_model, MAP_POS - Vector3(0, 0, 0.003), GLASS, false)
	_tunnel.add_window(_mirror, MAP_POS - Vector3(0, 0, 0.003), GLASS, true)
	_tunnel.light_up(_model.find_children("*", "MeshInstance3D", true, false).filter(_catches_light), ["floor"])
	add_child(_tunnel)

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


## Die Karte verblasst, die Glaswand gibt den Blick in den Tunnel frei (TrainTunnel); am Ende leuchtet das neue Ziel.
## false: mit einem Klick übersprungen
func _ride(from: String, to: String) -> bool:
	_tint("door_light", DOOR_LOCKED)
	for map in _maps:
		map.ride(from, to, 0.0, TrainTunnel.PUSH)
	_sound.stream = preload("res://assets/sounds/train_ride.ogg")
	_sound.play()
	_tunnel.start()
	_riding = true
	var started := Time.get_ticks_msec()
	await Game.main.ui.wait_or_skip(TrainTunnel.END)
	var whole := Time.get_ticks_msec() - started > TrainTunnel.END * 950.0
	_riding = false
	_tunnel.stop()
	_pose(-1.0)
	Game.set_flag("station", to)
	refresh()
	if not whole:
		_sound.stop()
	return whole


## Karte, Kabinenlicht und Kamera zur Zeit t der Fahrt, -1 = Stillstand
func _pose(t: float) -> void:
	var gone := TrainTunnel.clear(t)
	for map in _maps:
		map.fade(1.0 - gone)
	_set_light(1.0 - 0.72 * gone)
	if t < 0.0:
		_eye.position = EYE
		camera.view(0.0, 2.0, 2.9)
		camera.size = _lens
		return
	# Beschleunigen drückt in den Sitz (weg von der Glaswand), Bremsen nach vorn; dazwischen näher an die Scheibe
	var push := smoothstep(TrainTunnel.PUSH, TrainTunnel.BANG[0], t) * (1.0 - smoothstep(TrainTunnel.TOP, TrainTunnel.TOP + 2.0, t))
	var brake := smoothstep(TrainTunnel.BRAKE, TrainTunnel.BRAKE + 1.5, t) * (1.0 - smoothstep(TrainTunnel.STOP - 1.5, TrainTunnel.STOP, t))
	var hold := TrainTunnel.rush(t)
	var back := smoothstep(TrainTunnel.STOP - 0.5, TrainTunnel.END, t)
	camera.view(0.0, lerpf(-1.5, 2.0, back), lerpf(2.9, lerpf(0.55, 2.9, back), smoothstep(0.0, TrainTunnel.PUSH, t)))
	camera.size = _lens * (1.0 + 0.16 * hold - 0.05 * brake)
	# Zittern wächst bis zum Knall, der schlägt durch; bei Höchsttempo ist es ruhig
	var shake := 0.9 * push * (1.0 - hold) + 0.12 * hold + 0.5 * brake
	var hit := 0.0
	for at in TrainTunnel.BANG:
		if t > at:
			hit += exp(-(t - at) * 5.0) * sin((t - at) * 42.0)
	_eye.position = EYE + Vector3(shake * (0.004 * sin(t * 23.0) + 0.005 * sin(t * 37.3)),
		shake * (0.005 * sin(t * 31.0) + 0.004 * sin(t * 47.7)) + 0.035 * hit, 0.35 * push - 0.30 * brake - 0.95 * hold + 0.10 * absf(hit))


func _set_light(level: float) -> void:
	for mi: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		var m := mi.material_override as StandardMaterial3D
		if _catches_light(mi) and not mi.name.begins_with("band_") and m.albedo_texture:
			m.albedo_color = Color(level, level, level, m.albedo_color.a)


## Eingebrannte Teile der Kabine, keine Karte und keine Leuchten
func _catches_light(mi: MeshInstance3D) -> bool:
	return mi.material_override is StandardMaterial3D and not mi.get_parent() is RouteMap \
		and not mi.name in ["door_light", "watcher_light", "screen"]


func _open_door() -> void:
	if Game.fast:
		return
	_sound.stream = preload("res://assets/sounds/train_door.ogg")
	_sound.play()
	slide(["leaf_1"], Vector3(0, 0, -LEAF), 0.8)
	slide(["leaf_2"], Vector3(0, 0, LEAF), 0.8)
	await Game.wait(0.9)


func _process(dt: float) -> void:
	super(dt)
	if _riding:
		_pose(_tunnel.time)
