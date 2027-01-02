extends Room3D
## Innenerde: Bahnhof (concept/inner_earth.md, „Bahnhof“ und „Wetterschleuse“). Hinten der Versorgungsblock als
## Terrassentempel: Küche auf dem Bahnsteig, darüber und jeweils zurückgesetzt Hydroponik und Kantine, links eine gerade
## Treppe mit Absatz. Links die Vakuumröhre und der Zug, rechts Maschinenraumtür, Steuerkasten und Wetterschleuse.
## Maße wie in kyphi-assets/rooms3d/inner_earth_station/scene.py.
##
## Wetterschleuse: Tor 1 (vorn, Rolltor) "closed", "open" oder "on_ladder" (sitzt auf der Malerleiter), Tor 2
## (hinten) zu oder offen. Die Steuerung hält Tor 1 auch auf der Leiter für geschlossen (Kraftabschaltung) und
## öffnet dann Tor 2: Wetterkurzschluss, Wetteralarm (alle Türleuchten rot, alle Türen gesperrt).

const FLOORS: Array[String] = ["floor_1", "floor_2", "floor_3", "floor_4", "floor_5"]
## reichen unter den Boden: Zugschleuse (TrainLock.NOT_MIRRORED) und Treppe hinter Tor 2
const NOT_MIRRORED: Array[String] = ["chamber", "chassis", "airlock_down"]
## Mitte der Zugschleuse in der linken Wand (x, z)
const LOCK := Vector2(-9.0, 17.3)
## z der Fassaden von Küche und Hydroponik, dahinter liegt der Boden eine Ebene höher
const WALL_1 := 8.8
const WALL_2 := 4.4
## Treppe: x von, bis; z der untersten Kante beider Läufe
const ST0 := -6.9
const ST1 := -5.1
const FOOT_1 := 14.38
const FOOT_2 := 7.2
const DOOR_X := -1.0
const GATE := Vector2(7.35, 15.6)
## so weit rollt ein Tor hoch, auf der Leiter bleibt es darüber stehen (m)
const GATE_UP := 3.95
const GATE_ON_LADDER := 1.40
const GATE_TIME := 2.6
const GRILLE_OPEN := -115.0
const GLASS_ALPHA := 0.16
## Türleuchten: Mitte der Kappen; im Wetteralarm rot
const LAMP_Y := 2.22
const LAMP_OUT := 0.31
const BEACON_IDLE := 0.45

var _lock := TrainLock.new()
var _flight_1 := Stairs.new(FOOT_1, 17, ST0, ST1)
var _flight_2 := Stairs.new(FOOT_2, 17, ST0, ST1, _flight_1.height())
var _halos: Array[MeshInstance3D] = []
## Höhe, auf der die Tore stehen oder auf die sie gerade rollen: Knotenname -> m
var _gate_up := {"tool_gate1": 0.0, "tool_gate2": 0.0}
## Martin ist im Raum: ab jetzt rollen die Tore sichtbar
var _entered := false


static func gate1() -> String:
	return Game.value("gate1", "closed")


static func gate2_open() -> bool:
	return Game.flag("gate2_open")


## Wetterkurzschluss: beide Tore offen (Tor 1 nur scheinbar zu)
static func weather_alarm() -> bool:
	return gate2_open() and gate1() == "on_ladder"


func build() -> void:
	var up := _flight_1.height()
	camera_box = AABB(Vector3(-7.4, 0.25, 0.4), Vector3(14.3, 9.0, 20.7))
	camera.max_dist = 9.0
	camera.min_pitch = -20.0
	camera.view(-14.0, -3.0, 6.5)
	_camera_solids(up)
	mirror_in_floor(FLOORS, 0.76, NOT_MIRRORED)
	_lock.setup(self, Vector3(LOCK.x, 0, LOCK.y), 90.0)
	_show_glass()
	# Bahnsteig, links bis in die Schleuse, dann die Treppe hinauf bis zur oberen Terrasse und über die untere zurück
	floor_poly = PackedVector2Array([
		Vector2(-4.6, 9.3), Vector2(6.8, 9.3), Vector2(6.8, 20.4), Vector2(-8.2, 20.4),
		_lock.floor_at(-2.2, 0.8), _lock.floor_at(-2.2, -0.85), _lock.floor_at(2.2, -0.85), _lock.floor_at(2.2, 0.8),
		Vector2(-6.5, 15.1), Vector2(-6.5, 0.5), Vector2(6.8, 0.5), Vector2(6.8, 3.7), Vector2(-4.6, 3.7),
		Vector2(-4.6, 1.3), Vector2(-5.5, 1.3), Vector2(-5.5, 7.4), Vector2(-4.6, 7.4), Vector2(-4.6, 4.9), Vector2(6.8, 4.9),
		Vector2(6.8, 8.1), Vector2(-5.5, 8.1), Vector2(-5.5, 15.1), Vector2(-4.6, 15.1)])
	doors = {"kitchen_door": 80.0, "hydro_door": 80.0, "canteen_door": 80.0, "machine_door": 80.0}
	entries = {
		"": [Vector3(-3.0, 0, 16.0), 160.0, ""],
		# schon ein Stück vor der Schleuse, sonst passt die Kamera nicht hinter Martin
		"train_cabin": [_lock.point(0.0, 3.6), 150.0, ""],
		"inner_earth_kitchen": [Vector3(DOOR_X, 0, WALL_1 + 0.9), 0.0, "kitchen_door"],
		"inner_earth_hydroponics": [Vector3(DOOR_X, up, WALL_2 + 0.9), 0.0, "hydro_door"],
		"inner_earth_canteen": [Vector3(DOOR_X, 2 * up, 0.9), 0.0, "canteen_door"],
		"inner_earth_air_shaft": [Vector3(0.55, 2 * up, 0.8), 0.0, ""],
		"inner_earth_machine_room": [Vector3(6.4, 0, 10.9), -90.0, "machine_door"],
		"inner_earth_disc_hall": [Vector3(6.2, 0, 16.2), -90.0, ""],
	}
	var platform := _lock.floor_at(TrainLock.DOOR_X, 0.5)
	walks = {"train": platform, "train_door": platform, "tube": Vector2(-7.4, 15.1),
		"kitchen_door": Vector2(DOOR_X + 0.15, WALL_1 + 0.75), "hydro_door": Vector2(DOOR_X + 0.15, WALL_2 + 0.75),
		"canteen_door": Vector2(DOOR_X + 0.15, 0.75), "locked_door": Vector2(4.15, 0.75), "grille": Vector2(0.55, 0.7),
		"machine_door": Vector2(6.6, 11.05), "control_box": Vector2(6.7, 12.6), "gate": Vector2(6.4, 16.1), "beacon": Vector2(3.4, 15.6)}
	# kühles Licht der Hängeleuchten, warmer Schein von den Fassaden und aus dem Zug
	martin_light(Vector3(-65, 15, 0), 0.4, Color(0.75, 0.87, 1.0))
	for lamp in [Vector3(-1, 2.4, WALL_1 + 0.4), Vector3(-1, up + 2.4, WALL_2 + 0.4), Vector3(-1, 2 * up + 2.6, 0.4)]:
		martin_lamp(lamp, 1.1, 6.0, Color(1.0, 0.72, 0.42))
	martin_lamp(_lock.point(TrainLock.DOOR_X, -1.6) + Vector3(0, 1.7, 0), 1.3, 4.5, Color(1.0, 0.78, 0.45))
	_build_halos(up)
	_set_beacon(BEACON_IDLE)

	hotspot("tube", "Vakuumröhre")
	hotspot("train", "Zug", "none")
	hotspot("train_door", "Offene Zugtür", "none")
	hotspot("kitchen_door", "Tür zur Küche", "hip")
	hotspot("hydro_door", "Tür zur Hydroponik", "hip")
	hotspot("canteen_door", "Tür zur Kantine", "hip")
	hotspot("locked_door", "Tür", "hip")
	hotspot("grille", "Lüftungsgitter", "low")
	hotspot("machine_door", "Tür mit Hochspannungszeichen", "hip")
	hotspot("control_box", "Steuerkasten", "hip")
	hotspot("gate", "Rolltor", "hip")
	hotspot("beacon", "Rundumleuchte")
	add_parts("train_door", ["leaf_left", "leaf_right"])
	add_parts("canteen_door", ["canteen_portal"])
	add_parts("kitchen_door", ["kitchen_portal"])
	add_parts("locked_door", ["locked_portal"])
	add_parts("machine_door", ["machine_portal"])
	set_verbs({"train_door": "go", "kitchen_door": "go", "hydro_door": "go", "canteen_door": "go",
		"machine_door": "go"})


## Terrassen und Treppe: die Kamera bleibt davor
func _camera_solids(up: float) -> void:
	camera.solids.append(AABB(Vector3(ST1, 0, WALL_2), Vector3(12.7, up, WALL_1 - WALL_2)))
	camera.solids.append(AABB(Vector3(ST1, 0, 0), Vector3(12.7, 2 * up, WALL_2)))
	for flight: Stairs in [_flight_1, _flight_2]:
		for i in range(0, flight.count, 3):
			var top := flight.base + (i + 1) * Stairs.RISE
			camera.solids.append(AABB(Vector3(ST0, 0, flight.foot - (i + 3) * Stairs.TREAD), Vector3(ST1 - ST0, top, 3 * Stairs.TREAD)))
	camera.solids.append(AABB(Vector3(ST0, 0, FOOT_2), Vector3(ST1 - ST0, up, _flight_1.top() - FOOT_2)))
	camera.solids.append(AABB(Vector3(ST0, 0, 0), Vector3(ST1 - ST0, 2 * up, _flight_2.top())))


## Glasfelder der Geländer
func _show_glass() -> void:
	for node in _with_mirror("tool_glass"):
		var m := node.material_override as StandardMaterial3D
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.albedo_color.a = GLASS_ALPHA


## Lichthof um jede Türleuchte, Farbe setzt refresh()
func _build_halos(up: float) -> void:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_texture = SoftShadow._blob_texture()
	var quad := QuadMesh.new()
	quad.size = Vector2(0.62, 0.62)
	quad.material = m
	for at: Vector3 in [Vector3(DOOR_X, 0, WALL_1), Vector3(DOOR_X, up, WALL_2), Vector3(DOOR_X, 2 * up, 0), Vector3(4.0, 2 * up, 0),
			Vector3(GATE.x, 0, 10.9)]:
		var halo := MeshInstance3D.new()
		halo.mesh = quad
		var on_right := at.x == GATE.x
		halo.position = at + (Vector3(-LAMP_OUT, LAMP_Y, 0) if on_right else Vector3(0, LAMP_Y, LAMP_OUT))
		halo.rotation.y = -PI / 2 if on_right else 0.0
		add_child(halo)
		_halos.append(halo)


func ground(p: Vector2) -> float:
	if p.x < LOCK.x:
		return _lock.ground(p)
	if _flight_1.covers(p):
		return _flight(p).ground(p)
	if p.x < ST0 or p.y > WALL_1:
		return 0.0
	return _flight_1.height() * (1 if p.y > WALL_2 else 2)


func ground_step(p: Vector2) -> float:
	return _flight(p).ground_step(p) if _flight_1.covers(p) else ground(p)


func ground_slope(p: Vector2) -> float:
	return _flight(p).slope(p) if _flight_1.covers(p) else ground(p)


func steps(p: Vector2) -> float:
	return _flight(p).steps(p) if _flight_1.covers(p) else NAN


func _flight(p: Vector2) -> Stairs:
	return _flight_1 if p.y > (_flight_1.top() + FOOT_2) / 2.0 else _flight_2


func place_player(from: String, pos = null) -> void:
	super(from, pos)
	_entered = true
	match from:
		"train_cabin":
			camera.view(-22.0, -3.0, 4.5)      # auf Treppe und Terrassen
			camera.snap()
		"inner_earth_disc_hall", "inner_earth_machine_room":
			camera.view(-50.0, 2.0, 5.5)
			camera.snap()


func refresh() -> void:
	var ladder := Game.flag("ladder_in_gate")
	show_part("tool_ladder", ladder)
	_node("shadow_ladder").visible = ladder
	show_part("tool_gate1_lit", gate1() != "open")
	show_part("tool_gate2_lit", not gate2_open())
	_roll("tool_gate1", {"closed": 0.0, "on_ladder": GATE_ON_LADDER, "open": GATE_UP}[gate1()])
	_roll("tool_gate2", GATE_UP if gate2_open() else 0.0)
	for node in _with_mirror("tool_grille_cover"):
		node.rotation.y = deg_to_rad(GRILLE_OPEN if Game.flag("station_grille_open") else 0.0)
	var alarm := weather_alarm()
	show_part("door_lamps", not alarm)
	show_part("tool_door_lamps_red", alarm)
	for halo in _halos:
		(halo.mesh.surface_get_material(0) as StandardMaterial3D).albedo_color = Color(1, 0.08, 0.05, 0.6) if alarm else Color(0.1, 0.8, 0.25, 0.3)


## Tor auf eine Höhe rollen; beim Betreten des Raums sofort
func _roll(gate: String, height: float) -> void:
	if height == _gate_up[gate]:
		return
	_gate_up[gate] = height
	var moving := _entered and not Game.fast
	for node in _with_mirror(gate):
		if moving:
			create_tween().set_trans(Tween.TRANS_SINE).tween_property(node, "position:y", height, GATE_TIME)
		else:
			node.position.y = height
	if moving:
		_flash()


func _set_beacon(k: float) -> void:
	for node in _with_mirror("beacon"):
		(node.material_override as StandardMaterial3D).albedo_color = Color(k, k, k)


func _flash() -> void:
	var t := create_tween().set_loops(5)
	t.tween_method(_set_beacon, BEACON_IDLE, 1.0, GATE_TIME / 10.0)
	t.tween_method(_set_beacon, 1.0, BEACON_IDLE, GATE_TIME / 10.0)


func display_name(hs: Dictionary) -> String:
	if hs["id"] == "gate" and gate1() != "closed":
		return "Wetterschleuse"
	return hs["name"]


func on_enter(from: String) -> void:
	if not Game.flag("inner_earth_seen"):
		Game.set_flag("inner_earth_seen")
		await say("Noch ein Bahnhof. Diesmal mit Kantine, so wie es aussieht.")
	if weather_alarm() and from != "":
		await narrate("[Alle Türleuchten sind rot. Irgendwo heult ein Lüfter.]")


func look(hid: String) -> void:
	match hid:
		"tube":
			await say("Die Vakuumröhre. Dieselbe Bauart wie unter dem Museum.")
		"train":
			await say("Der Zug wartet in der Schleuse.")
		"train_door":
			await say("Die Zugtür steht offen.")
		"kitchen_door":
			await say("Die Tür zur Küche. Dahinter klappern Töpfe.")
		"hydro_door":
			if Game.flag("hydroponics_door_unlocked"):
				await say("Die Tür zur Hydroponik. Von innen habe ich sie entriegelt.")
			else:
				await say("Die Tür zur Hydroponik. Außen kein Griff, nur ein Schloss.")
		"canteen_door":
			await say("Die Kantine. Es riecht nach Kantine.")
		"locked_door":
			await say("Eine Tür ohne Schild. Abgeschlossen.")
		"grille":
			if Game.flag("station_grille_open"):
				await say("Der offene Luftschacht. Gerade breit genug für mich.")
			else:
				await say("Ein Lüftungsgitter mit gelbem Rahmen. Zwei Flügelmuttern.")
		"machine_door":
			await say("Eine Stahltür mit Hochspannungszeichen. Dahinter brummt etwas Großes.")
		"control_box":
			await say("Zwei Taster, „Tor 1“ und „Tor 2“, und zwei Meldeleuchten „geschlossen“.")
			await narrate("[%s]" % lamp_state().strip_edges())
		"gate":
			await look_gate()
		"beacon":
			await say("Eine gelbe Rundumleuchte. Die geht an, wenn sich das Tor bewegt.")
		_:
			await super(hid)


func lamp_state() -> String:
	var t1 := gate1() != "open"
	var t2 := not gate2_open()
	return " Tor 1: %s. Tor 2: %s." % ["leuchtet" if t1 else "aus", "leuchtet" if t2 else "aus"]


func look_gate() -> void:
	match gate1():
		"closed":
			await say("Ein Rolltor, doppelt so hoch wie eine Tür. Eine Wetterschleuse, wie im Bergbau.")
		"open":
			if Game.flag("ladder_in_gate"):
				await say("Meine Leiter steht in der Toröffnung. Dahinter die Kammer und Tor 2.")
			else:
				await say("Eine leere Kammer, so tief wie ein Lastwagen. Hinten ein zweites Rolltor.")
		"on_ladder":
			if gate2_open():
				await say("Beide Tore offen. Der Luftzug reißt einem fast die Jacke weg.")
				await say("Hinter Tor 2 führt eine Treppe nach unten.")
			else:
				await say("Das Tor sitzt auf meiner Leiter. Die Steuerung meldet: geschlossen.")


func use(hid: String) -> void:
	match hid:
		"train_door":
			Game.set_flag("station", "inner_earth")
			if not Game.fast:
				await _lock.depart()
			await go("train_cabin")
		"train", "tube":
			await say("Einsteigen geht nur durch die Tür.")
		"kitchen_door":
			if weather_alarm():
				await say("Gesperrt. Die Leuchte ist rot.")
			else:
				await go("inner_earth_kitchen", "kitchen_door")
		"hydro_door":
			if weather_alarm():
				await say("Gesperrt. Die Leuchte ist rot.")
			elif Game.flag("hydroponics_door_unlocked"):
				await go("inner_earth_hydroponics", "hydro_door")
			else:
				await say("Verschlossen. Von außen komme ich da nicht rein.")
		"canteen_door":
			if weather_alarm():
				await say("Gesperrt. Die Leuchte ist rot.")
			else:
				await go("inner_earth_canteen", "canteen_door")
		"locked_door":
			await say("Abgeschlossen.")
		"machine_door":
			if weather_alarm():
				await say("Gesperrt. Die Leuchte ist rot.")
			elif Game.flag("machine_door_unlocked"):
				await go("inner_earth_machine_room", "machine_door")
			else:
				await say("Verschlossen. Und Hochspannung.")
		"grille":
			await use_grille()
		"control_box":
			await use_control_box()
		"gate":
			await use_gate()
		"beacon":
			await say("Zu hoch.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["gate", "ladder"]:
			await place_ladder()
		["control_box", "masking_tape"]:
			await say("Die Taster festkleben? Die Steuerung lässt trotzdem nie beide Tore auf.")
		_:
			await super(hid, item)


func use_grille() -> void:
	if not Game.flag("station_grille_open"):
		await Game.main.flush_gesture()
		Game.set_flag("station_grille_open")
		refresh()
		await say("Zwei Flügelmuttern. Fester angezogen als nötig, aber es geht.")
		return
	await go("inner_earth_air_shaft")


func use_control_box() -> void:
	var c := await Game.choose(["Taster „Tor 1“", "Taster „Tor 2“", "Nichts drücken"])
	match c:
		0:
			await press_gate1()
		1:
			await press_gate2()


func press_gate1() -> void:
	if gate2_open():
		await narrate("[Nichts. Solange Tor 2 offen ist, bewegt sich Tor 1 nicht.]")
		return
	await Game.main.flush_gesture()
	match gate1():
		"closed":
			Game.set_flag("gate1", "open")
			refresh()
			await narrate("[Die Rundumleuchte dreht sich. Das Rolltor rattert nach oben.]")
		"open":
			if Game.flag("ladder_in_gate"):
				Game.set_flag("gate1", "on_ladder")
				refresh()
				await narrate("[Das Rolltor rattert herunter, setzt mit einem Knirschen auf der Leiter auf und bleibt stehen.]")
				await narrate("[Am Steuerkasten geht die Leuchte „Tor 1 geschlossen“ an.]")
				if not Game.flag("ladder_trick_seen"):
					Game.set_flag("ladder_trick_seen")
					await say("Die Leiter hält mehr aus, als die Steuerung denkt.")
			else:
				Game.set_flag("gate1", "closed")
				refresh()
				await narrate("[Das Rolltor rattert herunter.]")
		"on_ladder":
			Game.set_flag("gate1", "open")
			refresh()
			await narrate("[Das Rolltor rattert wieder nach oben. Die Leiter steht noch.]")


func press_gate2() -> void:
	if gate1() == "open":
		await narrate("[Nichts. Die Leuchte „Tor 1 geschlossen“ ist aus.]")
		return
	await Game.main.flush_gesture()
	Game.set_flag("gate2_open", not gate2_open())
	refresh()
	if gate2_open():
		await narrate("[Hinter Tor 1 rattert das zweite Tor nach oben.]")
		if weather_alarm():
			await narrate("[Ein Brausen. Kalter Wind fegt durch die Kammer. Alle Türleuchten springen auf Rot.]")
			if not Game.flag("weather_alarm_seen"):
				Game.set_flag("weather_alarm_seen")
				await say("Wetterkurzschluss. Jetzt zieht die Luft den kurzen Weg.")
	else:
		await narrate("[Tor 2 rattert herunter.]")
		if gate1() == "on_ladder":
			await narrate("[Das Brausen legt sich. Die Türleuchten werden wieder grün.]")


func place_ladder() -> void:
	match gate1():
		"closed":
			await say("Erst muss das Tor auf.")
		"on_ladder":
			await say("Die Leiter steht schon drin.")
		_:
			if Game.flag("ladder_in_gate"):
				await say("Die Leiter steht schon drin.")
				return
			await Game.main.flush_gesture()
			Game.remove_item("ladder")
			Game.set_flag("ladder_in_gate")
			refresh()
			await say("Aufgeklappt, links in die Öffnung. Rechts komme ich noch vorbei.")


func use_gate() -> void:
	match gate1():
		"closed":
			await say("Das öffnet nur der Steuerkasten.")
		"open":
			if Game.flag("ladder_in_gate"):
				await Game.main.flush_gesture(true)
				Game.set_flag("ladder_in_gate", false)
				Game.add_item("ladder")
				refresh()
				await say("Die Leiter nehme ich wieder mit.")
			else:
				await say("Hinten ist nur Tor 2. Allein komme ich da nicht weiter.")
		"on_ladder":
			if gate2_open():
				# Wetterkurzschluss: rechts neben der Leiter durch die Kammer und Tor 2 in die Anlage
				await say("Rechts an der Leiter vorbei, durch die Kammer. Tor 2 steht offen.")
				await go("inner_earth_disc_hall")
			else:
				await say("Die Leiter steckt unter dem Tor fest. Erst muss das Tor wieder hoch.")
