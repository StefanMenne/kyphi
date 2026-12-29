extends Room3D
## Area 52: Purpurbucht (concept/area_52.md, „Purpurbucht“). Links die Holztreppe vom Klippenweg, dahinter der Scherbenhügel
## (Schalenscherbe) und die drei Färbebecken an der Klippe, in der Mitte das Übungsfeld aus verglastem Fels mit der Zielbake,
## rechts am Wasser der Gezeitentümpel (Nahansicht mit fünf Gruppen: Napfschnecken, Miesmuscheln, Strandschnecken,
## Kreiselschnecken und die Purpurschnecken: dicke helle Schale mit Knoten, Mündung orangerot). Ohne Schalenscherbe weiß Martin
## nicht, welche; mit der Pinzette nimmt er die richtige. Maße wie in kyphi-assets/rooms3d/build/bay.py.

const STILL_WATER := preload("res://game/room3d/shaders/still_water.gdshader")
const FLOOR := -12.3
## Übungsfeld (x, z), Radius und Höhe über dem Pflaster
const FIELD := Vector2(62.0, -5.0)
const FIELD_RADIUS := 5.0
const FIELD_LIFT := 0.025
## Nahansicht des Tümpels: Kamera, Blickpunkt
const POOL_VIEW := [Vector3(68.0, -11.70, 1.53), Vector3(68.0, -12.44, 1.13)]
## Hotspots nur in der Nahansicht
const INSIDE: Array[String] = ["pool", "limpets", "mussels", "periwinkles", "top_shells", "murex"]
## m; aus größerer Entfernung sieht man die Tiere im Tümpel nicht mehr
const POOL_RANGE := 14.0
## Rand des Pflasters, soweit Martin geht; solange die Zielbake steht, führt an SLOT ein Schlitz zu ihr und um sie herum
const EDGE: PackedVector2Array = [
	Vector2(57.0, 3.4), Vector2(57.0, -0.4), Vector2(55.0, -0.8), Vector2(54.2, -2.4), Vector2(54.4, -3.7), Vector2(55.6, -4.6), Vector2(56.5, -6.2),
	Vector2(56.6, -8.0), Vector2(56.0, -9.6), Vector2(54.8, -10.6), Vector2(54.6, -11.7), Vector2(60.0, -11.7), Vector2(60.5, -13.0), Vector2(63.5, -13.4), Vector2(66.0, -12.2)]
const SLOT := Vector2(66.8, -9.8)
const EDGE_EAST: PackedVector2Array = [
	Vector2(68.3, -7.6), Vector2(68.9, -5.5), Vector2(68.9, -2.4), Vector2(68.2, -1.4), Vector2(66.4, -0.9), Vector2(65.7, 0.3), Vector2(65.7, 1.9), Vector2(66.4, 3.1),
	Vector2(66.2, 4.6), Vector2(60.0, 5.0)]
const TRIPOD_RADIUS := 0.55

var _island := Island.new()
var _birds := Seabirds.new()


func build() -> void:
	_island.setup(self)
	_island.add_surf()
	camera_box = AABB(Vector3(51.6, FLOOR + 0.4, -16.0), Vector3(20.5, 9.0, 24.0))
	camera.max_dist = 9.0
	camera.min_pitch = -12.0
	floor_poly = _edge()
	entries = {
		"": [_at(Vector2(57.7, 0.6)), 125.0, ""],
		"area_52_cliff_path": [_at(Vector2(57.7, 0.6)), 125.0, ""],
	}
	walks = {"bay_stairs": Vector2(57.3, 0.6), "mound": Vector2(56.2, -6.4), "basins": Vector2(57.3, -11.7), "circle": Vector2(60.4, -3.2),
		"beacon": Vector2(61.3, -4.3), "tide_pool": Vector2(65.7, 1.1)}
	for hid in INSIDE:
		walks[hid] = walks["tide_pool"]
	_env.ambient_light_color = Color(0.72, 0.84, 1.0)
	_env.ambient_light_energy = 0.75
	martin_light(Vector3.ZERO, 1.15, Color(1.0, 0.95, 0.84)).basis = Basis.looking_at(Island.SUN)
	_birds.position = Vector3(56, 0, -30)
	add_child(_birds)

	_node("tool_tide_pool").material_override = _gloss(Color(0.03, 0.16, 0.18, 0.14), 1.0, 0.02)
	_node("circle").material_override.next_pass = _gloss(Color(0, 0, 0, 0), 0.10, 0.15)

	for part: String in INSIDE.slice(1) + ["weed", "pool_rock"]:
		_node(part).visibility_range_end = POOL_RANGE
	hotspot("bay_stairs", "Holztreppe", "none")
	hotspot("mound", "Scherbenhügel", "low")
	hotspot("basins", "Becken im Fels")
	hotspot("circle", "Kreis aus schwarzem Glas")
	hotspot("beacon", "Kasten auf Dreibein")
	hotspot("tide_pool", "Gezeitentümpel", "none")
	hotspot("pool", "Gezeitentümpel", "none")
	hotspot("limpets", "Napfschnecken", "none")
	hotspot("mussels", "Miesmuscheln", "none")
	hotspot("periwinkles", "Strandschnecken", "none")
	hotspot("top_shells", "Kreiselschnecken", "none")
	hotspot("murex", "Schnecken mit Knotenschale", "none")
	set_verbs({"bay_stairs": "go"})
	_node("tool_tide_pool").set_meta("glass", true)
	add_parts("tide_pool", INSIDE + ["weed", "pool_rock"])
	add_parts("mound", ["mound_shells"])
	add_parts("bay_stairs", ["stair_posts"])


## Spiegelnde Schicht: Wasser oder Glas
func _gloss(tint: Color, ripple: float, gloss: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = STILL_WATER
	m.set_shader_parameter("waves", _island.wave_texture())
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("ripple", ripple)
	m.set_shader_parameter("gloss", gloss)
	m.set_shader_parameter("sky_picture", Island.SKY)
	m.set_shader_parameter("sky_aspect", float(Island.SKY.get_width()) / Island.SKY.get_height())
	m.set_shader_parameter("sun", -Island.SUN.normalized())
	return m


func _edge() -> PackedVector2Array:
	var p := EDGE.duplicate()
	if beacon_gone():
		p.append(SLOT)
	else:
		var out := (SLOT - FIELD).normalized()
		var side := out.orthogonal() * 0.05
		p.append(SLOT + side)
		for i in 9:
			p.append(FIELD + out.rotated((-0.12 if side.dot(out.orthogonal()) > 0.0 else 0.12) - i * (TAU - 0.24) / 8.0) * TRIPOD_RADIUS)
		p.append(SLOT - side)
	p.append_array(EDGE_EAST)
	return p


func _at(p: Vector2) -> Vector3:
	return Vector3(p.x, ground(p), p.y)


func ground(p: Vector2) -> float:
	if p.distance_to(FIELD) < FIELD_RADIUS:
		return FLOOR + FIELD_LIFT
	return _island.height(p)


func beacon_gone() -> bool:
	return Game.flag("took_target_beacon")


func refresh() -> void:
	show_thing("beacon", not beacon_gone())
	floor_poly = _edge()


func is_active(hid: String) -> bool:
	if (hid in INSIDE) != in_close_up():
		return false
	return hid != "beacon" or not beacon_gone()


func place_player(from: String, pos = null) -> void:
	super(from, pos)
	camera.view(0.0, 9.0, 8.0)
	camera.snap()


func display_name(hs: Dictionary) -> String:
	if hs["id"] == "beacon" and Game.flag("beacon_known"):
		return "Zielbake"
	if hs["id"] == "murex" and Game.flag("shard_known"):
		return "Purpurschnecken"
	return hs["name"]


func on_enter(_from: String) -> void:
	if not Game.flag("bay_seen"):
		Game.set_flag("bay_seen")
		await say("Eine Bucht wie aus dem Reiseführer. Bis auf den schwarzen Kreis.")


func look(hid: String) -> void:
	match hid:
		"bay_stairs":
			await say("Die Treppe hinauf zum Klippenweg.")
		"mound":
			await say("Tausende Schalen. Alle von einer Sorte, alle an derselben Stelle aufgeschlagen.")
			await say("Hier hat jemand vor sehr langer Zeit Purpur gemacht.")
		"basins":
			await say("Flache, in den Stein gehauene Wannen. Am Rand dunkel verfärbt.")
		"circle":
			await say("Ein Kreis aus glasigem Fels, zehn Meter breit. Verglast. Dafür braucht man weit über tausend Grad.")
		"beacon":
			Game.set_flag("beacon_known")
			await say("Ein Kasten mit Tragegriff und Antenne auf einem Dreibein. Ein Schild: „Ziel Probe“.")
		"tide_pool":
			await say("Ein Gezeitentümpel. Darin wimmelt es.")
		"pool":
			await say("Klares Wasser, Tang, und alles, was eine Schale hat.")
		"limpets":
			await say("Napfschnecken. Flach wie Hütchen.")
		"mussels":
			await say("Miesmuscheln.")
		"periwinkles":
			await say("Strandschnecken. Klein, rund, dunkel.")
		"top_shells":
			await say("Kreiselschnecken, gestreift.")
		"murex":
			if Game.flag("shard_known"):
				await say("Dicke Schale, Knotenreihen, die Mündung innen orangerot. Die färbt.")
			else:
				await say("Größere Schnecken mit Knoten auf der Schale.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"bay_stairs":
			await go("area_52_cliff_path")
		"tide_pool":
			await look_into_pool()
		"mound":
			if Game.has("shell_shard"):
				await say("Eine Scherbe reicht mir.")
			else:
				await take("shell_shard", "Eine Scherbe. Dick, mit Knotenreihen, innen orangerot.")
		"basins":
			await say("Leer. Seit zweitausend Jahren.")
		"circle":
			await say("Glatt und kalt. Ich möchte nicht wissen, wie heiß es hier war.")
		"beacon":
			Game.set_flag("beacon_known")
			if not Game.flag("plan_read"):
				await take("target_beacon", "Sie hat einen Tragegriff. Jemand hat damit gerechnet, dass man sie umstellt. Wozu, weiß ich noch nicht.")
			else:
				await take("target_beacon", "Sie hat einen Tragegriff. Jemand hat damit gerechnet, dass man sie umstellt.")
		"pool", "limpets", "mussels", "periwinkles", "top_shells":
			if not Game.flag("shard_known"):
				await say("Ich weiß nicht, welche.")
			else:
				await say("Die färbt nicht. Ich brauche die mit den Knoten.")
		"murex":
			if not Game.flag("shard_known"):
				await say("Ich weiß nicht, welche.")
			else:
				await say("Mit bloßer Hand? Kontamination. Nein. Und die hier färbt.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["circle", "target_beacon"]:
			await Game.main.flush_gesture()
			Game.remove_item("target_beacon")
			Game.set_flag("took_target_beacon", false)
			Game.set_flag("beacon_placed", false)
			refresh()
			await say("Zurück an ihren Platz.")
		["tide_pool", _]:
			if await look_into_pool():
				await use_item("pool", item)
		["basins", "sea_snail"]:
			await say("Für eine Wanne voll Purpur bräuchte ich zehntausend davon.")
		_:
			if not (hid in INSIDE and await _use_in_pool(hid, item)):
				await super(hid, item)


## Gegenstand auf eine Gruppe im Tümpel; false, wenn er dort nichts bewirkt
func _use_in_pool(hid: String, item: String) -> bool:
	match item:
		"shell_shard":
			Game.set_flag("shard_known")
			await say("Dicke Schale, Knotenreihen, die Mündung innen orangerot. Die da.")
			await say("Der Hügel ist der Abfall der antiken Färber. Also liegt dort genau die Art, die färbt.")
		"tweezers":
			if not Game.flag("shard_known"):
				await say("Ich weiß nicht, welche.")
			elif hid != "murex":
				await say("Die färbt nicht. Ich brauche die mit den Knoten.")
			elif Game.has("sea_snail"):
				await say("Eine reicht mir.")
			else:
				await Game.main.flush_gesture(true)
				Game.add_item("sea_snail")
				await say("Mit der Pinzette. Sie riecht nach Knoblauch.")
		"sea_snail":
			await Game.main.flush_gesture()
			Game.remove_item("sea_snail")
			await say("Zurück in den Tümpel.")
		_:
			return false
	return true


## Nahansicht: Martin geht erst hin; false, wenn er unterwegs aufgehalten wird
func look_into_pool() -> bool:
	if not in_close_up():
		var player: Martin3D = Game.main.player
		if not await player.walk_to(find_hotspot("tide_pool")["walk"]):
			return false
		await player.face(_things["tide_pool"]["center"])
		enter_close_up(Transform3D(Basis.IDENTITY, POOL_VIEW[0]).looking_at(POOL_VIEW[1]))
	if not Game.flag("tide_pool_seen"):
		Game.set_flag("tide_pool_seen")
		await say("Dutzende Schnecken und Muscheln. Ich weiß nicht, welche.")
	return true


func leave_close_up() -> void:
	super()
