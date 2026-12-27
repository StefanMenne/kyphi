extends Room3D
## Innenerde: Maschinenraum (concept/inner_earth.md, „Maschinenraum“ und „Pigment abschleifen“). Links die Tür zum Bahnhof (von
## innen zu entriegeln), Werkbank mit Schublade und Schleifleinen, darüber das Ende des Lüftungskanals. An der Rückwand drei
## Antriebe: Die äußeren laufen, der mittlere steht; sein Schleifring ist eine Nahansicht im selben Raum.
## Maße wie in kyphi-assets/rooms3d/inner_earth_machine_room/scene.py.
##
## Pigment: Schleifleinen mit Kreppband um den Ring kleben, eine Ersatzbürste in den Halter, ein Fundtütchen unter den Halter auf den
## Rost, dann die Drehvorrichtung einschalten. Ohne Tütchen fällt der Staub durch den Rost in die fettige Wanne.
## Zustand: ring_cloth, ring_brush, ring_brush_worn (Stummel im Halter), ring_bag ("", "empty", "full"), dust_lost.

const STATION := preload("res://game/rooms/inner_earth_station.gd")
const FLOORS: Array[String] = ["floor_1", "floor_2", "floor_3", "floor_4", "floor_5"]
const RUNNING := ["left_drive", "right_drive"]
const DRIVES := ["left_drive", "middle_drive", "right_drive"]
## Nur in der Nahansicht anzuklicken; der Anhänger geht überall
const RING_PARTS := ["drum", "holder", "grating", "button"]
const GRATE := Rect2(-0.85, 0.12, 5.2, 2.03)     # Gitterrost im Boden (x, z)
const GRATE_Y := 0.008
const RING_AT := Vector3(1.78, 1.24, 0.9)         # Blickpunkt der Nahansicht
const RING_YAW := 20.0
const RING_PITCH := 13.0
const RING_DIST := 1.7
const HOUSING := Vector3(1.44, 2.46, 1.24)        # Klickfläche eines Gehäuses, ohne Sockel und Hohlkehle
const COVER_CLOSED := 115.0                       # Grad, im Modell offen
const GRILLE_OPEN := -170.0
const DRAWER_OUT := 0.30                          # m, im Modell offen
const WORN := 0.05                                # m, so viel schleift sich von der Bürste ab
const DUST_AT := Vector3(1.945, 1.155, 0.89)      # Berührpunkt von Bürste und Ring
const TURN_TIME := 6.0                            # s
const RUN_SPEED := 9.0                            # rad/s
const BLINK := 0.45                               # s
const BAG_ALPHA := 0.72

var _dust := CPUParticles3D.new()
var _flicker: Array[Light3D] = []
var _homes := {}
var _time := 0.0
var _turning := false


func setup() -> void:
	super()
	# Die Hohlkehlen ragen vor, der Ring ist rund: engere Klickflächen, sonst verdecken sie Anhänger, Tür und Halter
	for hid: String in DRIVES:
		var box := BoxShape3D.new()
		box.size = HOUSING
		_set_shape(hid, box, Transform3D(Basis.IDENTITY, HOUSING / 2.0 - Vector3(HOUSING.x / 2.0, 0, 0)))
	var ring := CylinderShape3D.new()
	ring.radius = 0.36
	ring.height = 0.42
	_set_shape("drum", ring, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3.ZERO))


func _set_shape(hid: String, shape: Shape3D, at: Transform3D) -> void:
	var node := (_things[hid]["body"] as StaticBody3D).get_child(0) as CollisionShape3D
	node.shape = shape
	node.transform = at


func build() -> void:
	camera_box = AABB(Vector3(-4.5, 0.25, 1.0), Vector3(9.0, 3.05, 5.1))
	camera.max_dist = 5.5
	camera.min_pitch = -20.0
	mirror_in_floor(FLOORS, 0.80, ["grating_1", "grating_2"])
	# vor Werkbank und Gehäusen, um die offene Gehäusetür herum
	floor_poly = PackedVector2Array([
		Vector2(-4.4, 1.1), Vector2(-1.05, 1.1), Vector2(-1.05, 1.7), Vector2(0.68, 1.7), Vector2(0.68, 2.4), Vector2(1.38, 2.4),
		Vector2(1.38, 1.7), Vector2(3.95, 1.7), Vector2(3.95, 6.0), Vector2(-4.4, 6.0)])
	doors = {"door": 80.0}
	entries = {
		"": [Vector3(-1.5, 0, 3.4), 60.0, ""],
		"inner_earth_station": [Vector3(-3.9, 0, 4.0), 90.0, "door"],
		"inner_earth_air_shaft": [Vector3(-1.9, 0, 1.45), 50.0, ""],
	}
	walks = {"door": Vector2(-4.25, 3.95), "bench": Vector2(-3.1, 1.1), "drawer": Vector2(-2.55, 1.35), "emery_roll": Vector2(-2.5, 1.35),
		"bin": Vector2(-1.7, 1.1), "duct": Vector2(-2.6, 1.4), "grille": Vector2(-1.75, 1.1), "left_drive": Vector2(0.0, 1.7),
		"middle_drive": Vector2(1.85, 1.75), "right_drive": Vector2(3.4, 1.7), "cover": Vector2(1.6, 1.75), "tag": Vector2(2.2, 1.7),
		"relief": Vector2(0.0, 5.0), "switchgear": Vector2(3.9, 3.7), "drum": Vector2(1.85, 1.75), "holder": Vector2(1.85, 1.75),
		"grating": Vector2(1.85, 1.75), "button": Vector2(2.2, 1.7)}
	martin_light(Vector3(-60, 20, 0), 0.6, Color(0.95, 0.98, 1.0))
	martin_light(Vector3(-20, -150, 0), 0.25, Color(1.0, 0.82, 0.62))
	for x in [0.0, 3.4]:
		_flicker.append(martin_lamp(Vector3(x, 1.4, 1.4), 0.8, 2.2, Color(0.45, 0.7, 1.0)))
	for part in ["tool_bag", "tool_bag_full"]:
		for node in _with_mirror(part):
			var m := node.material_override as StandardMaterial3D
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
			m.albedo_color.a = BAG_ALPHA
	for part in ["tool_drawer", "tool_brush"]:
		_homes[part] = _node(part).position
	_setup_dust()
	hotspot("door", "Tür zum Bahnhof", "hip")
	hotspot("duct", "Lüftungskanal")
	hotspot("grille", "Gitter am Kanal", "none")
	hotspot("bench", "Werkbank")
	hotspot("drawer", "Schublade")
	hotspot("emery_roll", "Rolle Schleifleinen")
	hotspot("bin", "Abfalleimer")
	hotspot("left_drive", "Antrieb")
	hotspot("right_drive", "Antrieb")
	hotspot("middle_drive", "Mittlerer Antrieb")
	hotspot("cover", "Gehäusetür")
	hotspot("tag", "Anhänger")
	hotspot("relief", "Relief")
	hotspot("switchgear", "Schaltschrank")
	hotspot("drum", "Schleifring")
	hotspot("holder", "Bürstenhalter")
	hotspot("grating", "Gitterrost")
	hotspot("button", "Taster der Drehvorrichtung")
	set_verbs({"door": "go", "grille": "go", "emery_roll": "take"})


func _setup_dust() -> void:
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.007, 0.007)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.albedo_color = Color(0.02, 0.02, 0.022)
	mesh.material = m
	_dust.mesh = mesh
	_dust.position = DUST_AT
	_dust.amount = 260
	_dust.lifetime = 0.55
	_dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_dust.emission_box_extents = Vector3(0.012, 0.004, 0.028)
	_dust.direction = Vector3.DOWN
	_dust.spread = 8.0
	_dust.initial_velocity_min = 0.02
	_dust.initial_velocity_max = 0.12
	_dust.gravity = Vector3(0, -2.8, 0)
	_dust.emitting = false
	add_child(_dust)


func ground(p: Vector2) -> float:
	return GRATE_Y if GRATE.has_point(p) else 0.0


func bag() -> String:
	return Game.value("ring_bag", "")


func refresh() -> void:
	_turn_to("tool_cover", "rotation:y", COVER_CLOSED if Game.flag("cover_closed") else 0.0)
	_turn_to("tool_grille", "rotation:z", GRILLE_OPEN if Game.flag("machine_grille_open") else 0.0)
	for node in _with_mirror("tool_drawer"):
		var z: float = _homes["tool_drawer"].z - (0.0 if Game.flag("drawer_open") else DRAWER_OUT)
		create_tween().set_trans(Tween.TRANS_SINE).tween_property(node, "position:z", z, 0.4)
	show_part("tool_cloth", Game.flag("ring_cloth"))
	show_part("tool_bag", bag() == "empty")
	show_part("tool_bag_full", bag() == "full")
	show_part("tool_dust_lost", Game.flag("dust_lost"))
	if not _turning:
		show_part("tool_brush", Game.flag("ring_brush") or Game.flag("ring_brush_worn"))
		_wear(0.0 if Game.flag("ring_brush") else WORN)
	for hs in hotspots:
		(_things[hs["id"]]["body"] as StaticBody3D).collision_layer = 1 if is_active(hs["id"]) else 0


func _turn_to(part: String, property: String, deg: float) -> void:
	for node in _with_mirror(part):
		create_tween().set_trans(Tween.TRANS_SINE).tween_property(node, property, deg_to_rad(deg), 0.5)


## Schiebt die Bürste um by (m) längs ihrer Achse in den Ring: Sie sieht kürzer aus
func _wear(by: float) -> void:
	for node in _with_mirror("tool_brush"):
		node.position = _homes["tool_brush"] - node.basis.x.normalized() * by


func is_active(hid: String) -> bool:
	return hid == "tag" or (hid in RING_PARTS) == in_close_up()


func display_name(hs: Dictionary) -> String:
	if hs["id"] == "grating" and bag() != "":
		return "Fundtütchen" if bag() == "empty" else "Fundtütchen mit Kohlestaub"
	return hs["name"]


func _process(dt: float) -> void:
	super(dt)
	_time += dt
	for i in RUNNING.size():
		for node in _with_mirror(RUNNING[i] + "_ring"):
			node.rotation.z -= RUN_SPEED * dt
		# Bürstenfeuer: zwei Bilder im Wechsel, ab und zu keins
		var spark := randi() % 5
		show_part(RUNNING[i] + "_sparks_1", spark in [0, 1])
		show_part(RUNNING[i] + "_sparks_2", spark in [2, 3])
		_flicker[i].light_energy = 0.35 if spark == 4 else randf_range(0.6, 1.0)
	show_part("tool_alarm", STATION.weather_alarm() and fmod(_time, 2.0 * BLINK) < BLINK)


func on_enter(from: String) -> void:
	if from == "inner_earth_air_shaft":
		Game.set_flag("machine_grille_open")
		refresh()
	if not Game.flag("machine_room_seen"):
		Game.set_flag("machine_room_seen")
		await say("Drei Antriebe, zwei davon laufen. Und hinter der Wand dreht sich etwas, das noch viel größer ist.")


func look(hid: String) -> void:
	match hid:
		"door":
			if Game.flag("machine_door_unlocked"):
				await say("Die Tür zum Bahnhof. Entriegelt.")
			else:
				await say("Die Tür zum Bahnhof. Innen ein roter Drehknauf.")
		"duct":
			await say("Der gelbe Lüftungskanal. Hier endet er.")
		"grille":
			await say("Das Gitter, durch das ich gekommen bin.")
		"bench":
			await say("Eine Werkbank. Schraubstock, Schleifleinen, eine Schublade.")
		"drawer":
			await say("Die Schublade ist voller Kohlebürsten. Ersatzteile für die Antriebe.")
		"emery_roll":
			await say("Eine Rolle Schleifleinen. Grobe Körnung.")
		"bin":
			await say("Gebrauchte Streifen Schleifleinen. Jeder so lang wie der Umfang eines Rings, in einer Spur schwarz, an beiden Enden Reste von Klebeband.")
		"left_drive", "right_drive":
			await say("Hinter dem Rundfenster dreht sich ein kupferner Ring, dass die Funken fliegen. Die Tür ist verriegelt.")
		"middle_drive", "cover":
			if Game.flag("cover_closed"):
				await say("Der mittlere Antrieb steht. Die Gehäusetür ist zu.")
			else:
				await say("Der mittlere Antrieb steht. Das Gehäuse ist offen.")
		"tag":
			await say("Ein Anhänger. Darauf steht: „Scheibe 3 – Revision. Techniker nach Area 52 versetzt.“")
			await say("Dann kommt hier so bald keiner vorbei.")
		"relief":
			await say("Drei Ringe um eine Sonne. Wie ein Kreisel, der sich nicht umwerfen lässt.")
		"switchgear":
			await say("Ein Schaltschrank. Die Zeiger stehen weit rechts. Das ist Strom für eine ganze Stadt.")
		"drum":
			if Game.flag("ring_cloth"):
				await say("Schleifleinen um den Ring, Körnung nach außen, mit Kreppband festgeklebt.")
			else:
				await say("Ein Schleifring aus Kupfer, groß wie ein Autorad. Spiegelglatt.")
		"holder":
			if Game.flag("ring_brush"):
				await say("Die Ersatzbürste sitzt im Halter. Die Feder drückt sie auf den Ring.")
			elif Game.flag("ring_brush_worn"):
				await say("Von der Bürste ist nur noch ein Stummel übrig.")
			else:
				await say("Zwei Bürstenhalter aus Messing, beide leer. Die Federn sind zurückgeklappt.")
		"grating":
			match bag():
				"empty":
					await say("Mein Fundtütchen, genau unter dem Halter.")
				"full":
					await say("Das Tütchen ist voll feinem schwarzem Staub.")
				_:
					await say("Unter dem Rost eine Wanne mit altem Staub. Verklebt mit Lagerfett.")
		"button":
			await say("Ein grüner Taster. Drehvorrichtung, für die Wartung. Dreht die Welle langsam.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"door":
			await use_door()
		"grille", "duct":
			await Game.main.flush_gesture()
			Game.set_flag("machine_grille_open")
			refresh()
			await narrate("[Über die Werkbank hinauf und durch das Gitter in den Kanal.]")
			await go("inner_earth_air_shaft")
		"drawer":
			await take_brush()
		"emery_roll":
			if Game.has("emery_cloth"):
				await say("Ein Streifen reicht mir.")
			else:
				await cut_cloth()
		"bin":
			await say("Gebrauchtes Schleifleinen. Das nützt mir nichts mehr.")
		"left_drive", "right_drive":
			await say("Verriegelt. Und das ist auch gut so.")
		"middle_drive":
			if Game.flag("cover_closed"):
				await open_cover()
			else:
				await enter_ring_view()
		"cover":
			if Game.flag("cover_closed"):
				await open_cover()
			else:
				await Game.main.flush_gesture()
				Game.set_flag("cover_closed")
				refresh()
				await narrate("[Klack.]")
		"tag":
			await say("Den lasse ich hängen. Revision ist Revision.")
		"bench":
			await say("Das bringt mir nichts.")
		"switchgear":
			await say("Hochspannung. Nichts für einen Restaurator.")
		"drum":
			await say("Glattes Kupfer. Daran schleift sich nichts ab.")
		"holder":
			if Game.flag("ring_brush"):
				await Game.main.flush_gesture()
				Game.set_flag("ring_brush", false)
				Game.add_item("spare_brush")
				refresh()
			elif Game.flag("ring_brush_worn"):
				await say("Von der Bürste ist nur noch ein Stummel übrig.")
			else:
				await say("Leer. Da gehört eine Bürste hinein.")
		"grating":
			await use_grating()
		"button":
			await turn()
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["left_drive", _], ["right_drive", _]:
			await say("An einen laufenden Antrieb gehe ich nicht. Nicht mit Kupfer und Hochspannung.")
		["middle_drive", _], ["cover", _]:
			if Game.flag("cover_closed"):
				await open_cover()
			await enter_ring_view()
		["drum", "emery_cloth"], ["holder", "emery_cloth"]:
			await attach_cloth()
		["drum", "masking_tape"]:
			if Game.has("emery_cloth"):
				await attach_cloth()
			else:
				await say("Klebeband auf blankes Kupfer? Was soll das bringen?")
		["holder", "spare_brush"], ["drum", "spare_brush"]:
			if Game.flag("ring_brush"):
				await say("Da steckt schon eine.")
				return
			Game.remove_item("spare_brush")
			Game.set_flag("ring_brush")
			Game.set_flag("ring_brush_worn", false)
			refresh()
			await say("Rein in den Halter. Die Feder drückt sie an den Ring.")
		["grating", "evidence_bag"], ["holder", "evidence_bag"]:
			if bag() != "":
				await say("Da liegt schon eins.")
				return
			Game.set_flag("ring_bag", "empty")
			refresh()
			await say("Offen auf den Rost, genau unter den Halter.")
		["grating", "spatula"]:
			await say("Der alte Staub ist fettig. Fett trocknet nicht.")
		["drum", "spatula"], ["holder", "spatula"]:
			await say("Mit dem Spatel bekomme ich nur Krümel. So schleife ich bis morgen.")
		_:
			await super(hid, item)


# Raum

func open_cover() -> void:
	await Game.main.flush_gesture()
	Game.set_flag("cover_closed", false)
	refresh()
	await narrate("[Die Gehäusetür schwingt auf.]")


func cut_cloth() -> void:
	await Game.main.flush_gesture()
	Game.add_item("emery_cloth")
	await say("Ich schneide mir einen Streifen ab, so lang wie die im Eimer.")


func take_brush() -> void:
	if not Game.flag("drawer_open"):
		await Game.main.flush_gesture()
		Game.set_flag("drawer_open")
		refresh()
	if Game.has("spare_brush"):
		await say("Eine habe ich schon. Ersatz gibt es hier genug.")
		return
	await Game.main.flush_gesture()
	Game.add_item("spare_brush")
	await say("Eine Kohlebürste. Davon liegen hier Dutzende.")


func use_door() -> void:
	if not Game.flag("machine_door_unlocked"):
		await Game.main.flush_gesture()
		Game.set_flag("machine_door_unlocked")
		await say("Ein Dreh am Knauf. Entriegelt.")
	if STATION.weather_alarm():
		await say("Sie geht trotzdem nicht auf. Wetteralarm.")
		return
	await go("inner_earth_station", "door")


# Nahansicht des Schleifrings

func enter_ring_view() -> void:
	var turn_view := Basis(Vector3.UP, deg_to_rad(RING_YAW)) * Basis(Vector3.RIGHT, deg_to_rad(-RING_PITCH))
	enter_close_up(Transform3D(turn_view, RING_AT + turn_view.z * RING_DIST))
	refresh()


func leave_close_up() -> void:
	super()
	refresh()


func attach_cloth() -> void:
	if Game.flag("ring_cloth"):
		await say("Das Leinen ist schon drauf.")
		return
	if not Game.has("masking_tape"):
		await say("Von allein hält das Leinen nicht auf dem Ring.")
		return
	Game.remove_item("emery_cloth")
	Game.set_flag("ring_cloth")
	refresh()
	await say("Einmal herum, Körnung nach außen, Kreppband drauf. „VORSICHT – FRISCH RESTAURIERT“.")


func use_grating() -> void:
	match bag():
		"full":
			Game.set_flag("ring_bag", "")
			Game.add_item("evidence_bag_coal")
			refresh()
			await say("Kohlestaub. Graphit und Kupfer. Fein wie Mehl.")
		"empty":
			Game.set_flag("ring_bag", "")
			refresh()
		_:
			await say("Durch den Rost komme ich an die Wanne nicht heran. Und den fettigen Staub will ich auch nicht.")


func turn() -> void:
	var grinds := Game.flag("ring_cloth") and Game.flag("ring_brush")
	var t := _spin(grinds)
	if not Game.flag("ring_cloth"):
		await narrate("[Die Welle dreht sich langsam. Blankes Kupfer gleitet vorbei.]")
	elif not grinds:
		await narrate("[Das Schleifleinen dreht sich. Nichts berührt es.]")
	else:
		await narrate("[Die Welle dreht sich. Die Bürste schabt über das Leinen, ein feiner schwarzer Staub rieselt herab.]")
	if t and t.is_running():
		await t.finished
	_turning = false
	_dust.emitting = false
	if not grinds:
		return
	Game.set_flag("ring_brush", false)
	Game.set_flag("ring_brush_worn")
	if bag() == "empty":
		Game.set_flag("ring_bag", "full")
		refresh()
		await say("Die Bürste ist eingeschliffen. Und der Staub liegt im Tütchen.")
	else:
		Game.set_flag("dust_lost")
		refresh()
		await say("Und alles durch den Rost in die Wanne. Zum Fett.")


## Dreht den Ring zweimal; grinds: Die Bürste nutzt sich dabei ab, Staub rieselt
func _spin(grinds: bool) -> Tween:
	if Game.fast:
		return null
	_turning = true
	_dust.emitting = grinds
	var t := create_tween().set_parallel()
	for part in ["drum", "tool_cloth"]:
		for node in _with_mirror(part):
			t.tween_property(node, "rotation:z", node.rotation.z - 2.0 * TAU, TURN_TIME).set_trans(Tween.TRANS_SINE)
	if grinds:
		t.tween_method(_wear, 0.0, WORN, TURN_TIME)
	return t
