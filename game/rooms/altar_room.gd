extends Room3D
## Altarraum: Rauchmelder, Asche, Ruß, Altarschrank, Westwand mit Paneel 4 und Stahltür.
## Maße wie in kyphi-assets/rooms3d/altar_room/scene.py.

const UV := Color(0.30, 0.22, 0.62)
const UV_SHELLAC := Color(0.35, 1.0, 0.45, 0.3)
const PODIUM_H := 2.38
## Freitreppe: z oben, z unten
const STAIRS_TOP := 7.4
const STAIRS_FOOT := 12.16
## halbe Breite von Treppe und Podest
const STAIRS_X := 4.2
const PODIUM_X := 8.0

## Fuß der aufgestellten Leiter, Arbeitsstellen an der Decke (Fingerspitzen)
const LADDER := Vector3(1.3, PODIUM_H, 5.35)
const AT_DETECTOR := Vector3(1.33, PODIUM_H + 2.97, 5.37)
const AT_SOOT := Vector3(1.05, PODIUM_H + 3.03, 5.2)
## Blick auf die Leiter, solange Martin darauf steht: Drehung, Neigung (Grad), Abstand (m), Höhe über dem Podest (m)
const LADDER_VIEW := [24.0, -6.0, 4.6, 1.6]

var _climb: StepLadderClimb
var _stairs := Stairs.new(STAIRS_FOOT, 14, -STAIRS_X, STAIRS_X)
var smoke := CPUParticles3D.new()


func build() -> void:
	# Halle vorn, Treppe, oben um den Baldachin herum (vor ihm und an den Seiten)
	floor_poly = PackedVector2Array([
		Vector2(-9.4, 12.7), Vector2(-3.75, 12.7), Vector2(-3.75, 4.3), Vector2(-2.75, 4.3), Vector2(-2.75, 6.55),
		Vector2(2.75, 6.55), Vector2(2.75, 4.3), Vector2(3.75, 4.3), Vector2(3.75, 12.7), Vector2(9.4, 12.7),
		Vector2(9.4, 16.0), Vector2(-9.4, 16.0)])
	camera_box = AABB(Vector3(-9.7, 0.25, 0.4), Vector3(19.4, 9.0, 17.9))
	camera.max_dist = 11.0
	camera.min_pitch = -14.0
	camera.view(0.0, 1.0, 7.5)
	# vor dem Baldachin: Rauchmelder und Ruß über Martins Kopf sichtbar
	camera.lifts = [[Rect2(-3.0, 4.0, 6.0, 4.0), 2.3, -3.0]]
	_camera_solids()
	for i in 12:
		clear_from_inside("pillar_%d" % (i + 1))
	doors = {"workshop_door": -80.0, "steel_door": 80.0}
	entries = {
		"": [Vector3(0, 0, 14.5), 180.0, ""],
		"workshop": [Vector3(-9.0, 0, 14.33), 90.0, "workshop_door"],
		"museum_station": [Vector3(9.0, 0, 16.0), -90.0, "steel_door"],
	}
	walks = {"altar": Vector2(-2.75, 4.5), "podium": Vector2(-6.1, 12.7), "podium2": Vector2(4.6, 12.7),
		"cabinet": Vector2(6.1, 12.7), "pillar_1": Vector2(-7.1, 12.7), "pillar_4": Vector2(7.1, 12.7),
		"ladder": Vector2(1.3, 6.55), "detector": Vector2(1.3, 6.55)}
	# kühles Oberlicht, warme Strahler von vorn
	martin_light(Vector3(-55, -20, 0), 0.35, Color(0.8, 0.88, 1.0))
	martin_light(Vector3(-20, 25, 0), 0.4, Color(1.0, 0.86, 0.68))
	_setup_smoke()

	hotspot("podium", "Podest")
	hotspot("podium2", "Podest")
	for i in 12:
		hotspot("pillar_%d" % (i + 1), "Säulen")
	hotspot("cabinet", "Altarschrank", "hip")
	hotspot("altar", "Opferaltar")
	hotspot("ash", "Räucheraltar mit Asche")
	hotspot("soot", "Ruß an der Decke", "high")
	hotspot("detector", "Rauchmelder", "high")
	hotspot("ladder", "Leiter", "hip")
	for i in 5:
		# von hinten nach vorn nummeriert, wie im Notizbuch
		hotspot("panel_%d" % (i + 1), "Paneel %d" % (i + 1), "high")
	hotspot("steel_door", "Stahltür mit Kartenleser", "hip")
	hotspot("workshop_door", "Tür zur Werkstatt", "hip")
	add_parts("ash", ["incense_altar"])
	set_verbs({"workshop_door": "go"})


## Podest, Treppe, Altäre und Baldachin
func _camera_solids() -> void:
	var solid := func(a: Vector3, b: Vector3): camera.solids.append(AABB(a, b - a))
	solid.call(Vector3(-PODIUM_X, 0, 0), Vector3(PODIUM_X, PODIUM_H, STAIRS_TOP))
	for s in [-1.0, 1.0]:
		var x: float = minf(s * STAIRS_X, s * PODIUM_X)
		solid.call(Vector3(x, 0, STAIRS_TOP), Vector3(x + PODIUM_X - STAIRS_X, PODIUM_H, STAIRS_FOOT + 0.1))
	for i in 13:
		var z := STAIRS_FOOT - i * Stairs.TREAD
		solid.call(Vector3(-STAIRS_X, 0, z - Stairs.TREAD), Vector3(STAIRS_X, (i + 1) * Stairs.RISE, z))
	solid.call(Vector3(-3.2, PODIUM_H, 0.5), Vector3(3.2, PODIUM_H + 1.55, 3.8))
	solid.call(Vector3(-2.6, PODIUM_H + 3.0, 3.5), Vector3(2.6, PODIUM_H + 3.75, 6.5))
	solid.call(Vector3(-7.7, PODIUM_H + 4.9, 0), Vector3(7.7, PODIUM_H + 6.3, 7.5))


func ground(p: Vector2) -> float:
	if absf(p.x) > PODIUM_X or (absf(p.x) > STAIRS_X and p.y > STAIRS_FOOT):
		return 0.0
	if absf(p.x) > STAIRS_X:
		return PODIUM_H
	return _stairs.ground(p)


func ground_step(p: Vector2) -> float:
	return _stairs.ground_step(p) if _stairs.covers(p) else ground(p)


func ground_slope(p: Vector2) -> float:
	return _stairs.slope(p) if _stairs.covers(p) else ground(p)


func steps(p: Vector2) -> float:
	return _stairs.steps(p) if _stairs.covers(p) else NAN


func _setup_smoke() -> void:
	smoke.amount = 40
	smoke.lifetime = 2.5
	smoke.direction = Vector3.UP
	smoke.spread = 8.0
	smoke.gravity = Vector3(0, 0.06, 0)
	smoke.initial_velocity_min = 0.12
	smoke.initial_velocity_max = 0.22
	smoke.local_coords = false
	smoke.scale_amount_min = 0.5
	smoke.scale_amount_max = 1.3
	smoke.emitting = false
	var g := Gradient.new()
	g.offsets = [0.0, 0.2, 1.0]
	g.colors = [Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0)]
	smoke.color_ramp = g
	var puff := QuadMesh.new()
	puff.size = Vector2(0.13, 0.13)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.vertex_color_use_as_albedo = true
	m.albedo_color = Color(0.9, 0.9, 0.92, 0.5)
	m.albedo_texture = SoftShadow._blob_texture()
	puff.material = m
	smoke.mesh = puff
	add_child(smoke)


func refresh() -> void:
	# alte Spielstände: ladder_placed hieß früher ladder_up
	if Game.flag("ladder_placed"):
		Game.set_flag("ladder_placed", false)
		Game.set_flag("ladder_up")
	show_thing("ladder", Game.flag("ladder_up"))
	show_thing("panel_4", not Game.flag("panel_removed"))
	_node("tool_plugs_4").visible = not Game.flag("plugs_removed") and not Game.flag("panel_removed")
	_node("tool_tape").visible = not Game.flag("tape_removed") or Game.flag("detector_retaped")


func _process(dt: float) -> void:
	super(dt)
	smoke.emitting = Game.has("cone_saucer")
	# die Untertasse vor der Brust
	var p: Node3D = Game.main.player
	smoke.position = p.position + p.basis.z * 0.42 + Vector3(0, 1.15, 0)


func is_active(hid: String) -> bool:
	match hid:
		"steel_door":
			return Game.flag("panel_removed")
		"ladder":
			return Game.flag("ladder_up")
		"panel_4":
			return not Game.flag("panel_removed")
	return true


func on_enter(_from: String) -> void:
	if not Game.flag("altar_seen"):
		Game.set_flag("altar_seen")
		await say("Asche auf dem Altar und Ruß an der Decke. Offenes Feuer ist hier streng verboten. Und der Rauchmelder hat nichts gemerkt? Interessant.")


func look(hid: String) -> void:
	match hid:
		"podium", "podium2":
			await say("Das Podest. Nachgebaut nach den Grabungsfotos, Stufe für Stufe.")
		"cabinet":
			await say("Der Altarschrank. Eine Nachbildung, ins Podest eingebaut. Ich lagere darin Material.")
		"altar":
			await say("Der Opferaltar. Sechs mal drei Meter, mein aktuelles Projekt.")
		"ash":
			if Game.has("incense_cone"):
				await kyphi()
			else:
				await say("Feine Asche auf dem Räucheraltar. Sie riecht süßlich, nach Harz und Honig.")
		"soot":
			await say("Ruß an der Decke, direkt über dem Altar. Hier hat etwas gebrannt.")
		"detector":
			if Game.flag("detector_retaped"):
				await say("Abgeklebt. Diesmal von mir.")
			elif Game.flag("tape_removed"):
				await say("Der Rauchmelder ist wieder frei.")
			elif Game.flag("detector_seen"):
				await say("Abgeklebt. Darunter klebt ein langes graues Haar." if not Game.flag("hair_secured") else "Noch abgeklebt.")
			else:
				await say("Der Rauchmelder. Bei dem Ruß hätte er längst anschlagen müssen.")
		"ladder":
			await say("Die Malerleiter, auf dem Podest unter dem Rauchmelder.")
		"steel_door":
			await say("Eine neue Stahltür mit Kartenleser. Kein Logo, keine Nummer. Die hat nicht das Museum eingebaut.")
		"workshop_door":
			await say("Die Tür zur Werkstatt.")
		_:
			if hid.begins_with("panel_"):
				if Game.flag("plugs_removed") and hid == "panel_4":
					await say("Dreikant-Sicherheitsschrauben. Hinter einer Wandverkleidung aus den Zwanzigern.")
				else:
					await say("Eichenpaneele, angeblich aus den 1920er-Jahren. Holzzapfen verdecken die Schraubenköpfe.")
			elif hid.begins_with("pillar_"):
				await say("Die Säulen. Bemalt, nicht original, aber gut gemacht.")
			else:
				await super(hid)


func use(hid: String) -> void:
	match hid:
		"workshop_door":
			if Game.has("cone_saucer"):
				await say("Mit dem brennenden Kegel? Nicht durchs Museum.")
				return
			if Game.flag("ladder_up") and Game.flag("dictaphone_hidden") and not Game.flag("night_done"):
				await say("Und die Leiter bleibt unter dem Melder stehen? Die würde mich verraten. Die muss weg.")
				return
			await go("workshop", "workshop_door")
		"cabinet":
			await cabinet()
		"detector":
			await on_ladder(detector)
		"soot":
			if not Game.flag("ladder_up"):
				await say("Viel zu hoch.")
			else:
				await say("Mit bloßen Fingern? Dafür gibt es Werkzeug.")
		"ladder":
			await take_ladder()
		"ash":
			await say("Nicht anfassen. Das ist ein Befund.")
		"steel_door":
			if Game.flag("steel_door_open"):
				await go("museum_station", "steel_door")
			else:
				await say("Verschlossen. Daneben ein Kartenleser.")
		_:
			if hid.begins_with("panel_"):
				await say("Fest verschraubt.")
			else:
				await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["detector", "ladder"], ["soot", "ladder"], ["podium", "ladder"], ["podium2", "ladder"], ["altar", "ladder"], ["ash", "ladder"]:
			await set_up_ladder()
		["detector", "tweezers"]:
			await on_ladder(take_hair)
		["detector", "masking_tape"]:
			await on_ladder(retape)
		["soot", "spatula"]:
			await on_ladder(scrape_soot)
		["cabinet", "dictaphone"]:
			await hide_dictaphone()
		["ash", "spatula"], ["ash", "brush"]:
			if Game.has("index_card"):
				await say("Asche ist zu grob. Für feine Linien bräuchte ich etwas Feineres. Ruß zum Beispiel.")
			else:
				await say("Nicht anfassen. Das ist ein Befund.")
		["ash", "incense_cone"]:
			await kyphi()
		["steel_door", "id_card"], ["steel_door", "id_card_black"]:
			await open_steel_door()
		_:
			if hid.begins_with("panel_"):
				await panel(int(hid.substr(6)), item)
			else:
				await super(hid, item)


## Die Leiter steht immer auf dem Podest unter dem Rauchmelder; aufstellen und mitnehmen sind eigene Aktionen.
func set_up_ladder() -> void:
	await Game.main.flush_gesture()
	Game.remove_item("ladder")
	Game.set_flag("ladder_up")
	Game.main.sounds.event("ladder")
	refresh()
	if not Game.flag("ladder_set_up_once"):
		Game.set_flag("ladder_set_up_once")
		await say("So. Direkt unter den Melder.")


func take_ladder() -> void:
	await Game.main.flush_gesture(true)
	Game.set_flag("ladder_up", false)
	Game.add_item("ladder")
	refresh()
	if not Game.flag("ladder_taken_once"):
		Game.set_flag("ladder_taken_once")
		await say("Die nehme ich wieder mit.")


## Arbeit an der Decke: nur von der aufgestellten Leiter aus. Gibt es dort etwas zu tun, steigt action hinauf (climb_up).
func on_ladder(action: Callable) -> void:
	if not Game.flag("ladder_up"):
		if Game.has("ladder"):
			await say("Zu hoch. Erst die Leiter aufstellen.")
		else:
			await say("Viel zu hoch. Ich brauche die Leiter aus der Werkstatt.")
		return
	await action.call()
	await climb_down()


## Steht die Leiter, geht Martin für alles an der Decke gleich zu ihr
func stand(hs: Dictionary, with_item: bool) -> Vector3:
	if Game.flag("ladder_up") and hs["id"] in ["soot", "detector"]:
		_facing[hs["id"]] = Vector3.FORWARD
		return LADDER + StepLadderClimb.START_AT
	return super(hs, with_item)


## Auf die Leiter steigen; herunter geht es am Ende von on_ladder() oder mit climb_down()
func climb_up() -> void:
	Game.main.pending_gesture = ""
	if Game.fast:
		return
	var player: Martin3D = Game.main.player
	_climb = StepLadderClimb.new(LADDER)
	await player.walk_to(_climb.start(), false, true)
	await player.face(LADDER)
	# die Kamera folgt Martin nicht hinauf, sondern zeigt Leiter und Decke
	camera.hold(LADDER + Vector3(0, LADDER_VIEW[3], 0.3), LADDER_VIEW[0], LADDER_VIEW[1], LADDER_VIEW[2])
	player.mount_ladder(_climb)
	await _climb.up()


func climb_down() -> void:
	if _climb == null:
		return
	await _climb.down()
	Game.main.player.leave_ladder(_climb)
	_climb = null
	camera.release()


## Oben an der Decke zugreifen; done läuft, wenn die Hand dort ist
func work_above(at: Vector3, done: Callable) -> void:
	if _climb:
		await _climb.touch(at, done)
	else:
		done.call()


func scrape_soot() -> void:
	await climb_up()
	await work_above(AT_SOOT, func(): Game.swap_item("spatula", "spatula_soot"))
	await say("Ein bisschen Ruß. Könnte nützlich sein.")


# Kapitel 1: Der abgeklebte Rauchmelder

func detector() -> void:
	if not Game.flag("detector_seen"):
		Game.set_flag("detector_seen")
		await climb_up()
		await say("Der Melder ist mit Klebeband abgedeckt. Und darunter klebt ein langes graues Haar.")
	elif not Game.flag("hair_secured"):
		await say("Mit bloßen Händen?")
		await say("Kontamination. Nein.", "martin/contamination")
	elif not Game.flag("tape_removed"):
		await climb_up()
		await work_above(AT_DETECTOR, func():
			Game.main.sounds.event("tape")
			Game.set_flag("tape_removed")
			refresh())
		await say("Und das Klebeband kommt ab. Brandschutz geht vor.")
		await climb_down()
		await say("Hier ist nachts jemand. Und er bereitet sich vor. Ich will wissen, wer.")
	else:
		await say("Der Melder ist frei.")


func take_hair() -> void:
	if not Game.flag("detector_seen"):
		await detector()
	elif Game.flag("hair_secured"):
		await say("Das Haar habe ich schon.")
	elif not Game.has("evidence_bag"):
		await say("Und wohin damit? Ich brauche ein Fundtütchen.")
	else:
		await climb_up()
		await work_above(AT_DETECTOR, func():
			Game.main.sounds.take()
			Game.set_flag("hair_secured")
			# Fundtütchen sind ein ganzer Stapel: die leeren bleiben (Kohlestaub in der Innenerde)
			Game.add_item("evidence_bag_hair"))
		await say("Pinzette, Fundtütchen. Gesichert.")
		await climb_down()
		await say("Ein paar leere hab ich noch.")


func retape() -> void:
	if not Game.flag("tape_removed"):
		await say("Der ist noch abgeklebt.")
	elif Game.flag("detector_retaped"):
		await say("Hält.")
	elif not Game.flag("recording_heard"):
		await say("Ich habe das Band gerade erst abgezogen. Brandschutz.")
	else:
		await climb_up()
		await work_above(AT_DETECTOR, func():
			Game.main.sounds.event("tape")
			Game.set_flag("detector_retaped")
			refresh())
		await say("„VORSICHT – FRISCH RESTAURIERT“. Passt.")


# Kapitel 2 und 3: Diktiergerät im Altarschrank

func hide_dictaphone() -> void:
	if not Game.flag("tape_removed"):
		await say("Erst will ich wissen, was mit dem Rauchmelder los ist.")
	elif not Game.flag("dictaphone_powered"):
		await say("Ohne Batterien nimmt es nichts auf.")
	elif not Game.flag("vox"):
		await say("Restkapazität: vier Stunden. Von 18 Uhr bis morgen früh reicht das nicht.")
	else:
		await Game.main.flush_gesture()
		Game.remove_item("dictaphone")
		Game.set_flag("dictaphone_hidden")
		await say("Zwischen die Farbdosen. Da sucht keiner.")
		await say("Wenn da nachts niemand ist, habe ich morgen eine sehr leere Datei und ein sehr gutes Gewissen.", "martin/empty_file")
		await say("Feierabend. Ab nach Hause.")


func cabinet() -> void:
	if Game.flag("dictaphone_hidden") and not Game.flag("night_done"):
		await say("Das Diktiergerät liegt gut versteckt. Jetzt nach Hause.")
	elif Game.flag("night_done") and not Game.flag("dictaphone_retrieved"):
		await Game.main.flush_gesture(true)
		Game.set_flag("dictaphone_retrieved")
		Game.add_item("dictaphone")
		await say("Da ist es. Abhören am Laptop, zu Hause.")
	else:
		await say("Mein Material. Nichts, was mir gerade weiterhilft.")


# Kapitel 6: Kyphi, Feuer, Luftzug

func kyphi() -> void:
	Game.set_flag("kyphi_known")
	await say("Honig, Wacholder, Harz … das ist Kyphi. Tempelräucherwerk. Dasselbe wie in der Asche.", "martin/kyphi")


## Wird aus ItemLogic aufgerufen, wenn Kegel, Untertasse und Feuerzeug zusammenkommen.
func light_cone() -> void:
	Game.remove_item("incense_cone")
	Game.swap_item("saucer", "cone_saucer")
	Game.main.sounds.event("lighter")
	await say("Dann wollen wir mal sehen, wohin der Rauch zieht.")
	if Game.flag("tape_removed") and not Game.flag("detector_retaped"):
		await alarm()
	elif not Game.flag("lit_once"):
		Game.set_flag("lit_once")
		await say("Großartig. Jetzt bin ich einer von denen.", "martin/one_of_them")


## Kapitel 6b: Der Melder schlägt an, Frau Ackermann kommt, immer knapper.
func alarm() -> void:
	var n: int = int(Game.value("alarms")) + 1
	Game.set_flag("alarms", n)
	Game.main.beep(2.5)
	Game.main.ui.flash(Color(1, 0.1, 0.05), 5)
	await narrate("[Der Rauchmelder schrillt.]")
	await Game.wait(0.8)
	match n:
		1:
			await Game.say("ackermann", "Herr Kessler! Offenes Feuer! Im Altarraum! Haben Sie den Verstand verloren?", "ackermann/alarm_1")
		2:
			await Game.say("ackermann", "Schon WIEDER? Ich habe einen Kater, Herr Kessler. Der wartet nicht.", "ackermann/alarm_2")
		3:
			await Game.say("ackermann", "Ordnung. Muss. Sein.", "ackermann/alarm_3")
		_:
			await say("Frau Ackermann. Kein Wort. Nur dieser Blick.")
	if n <= 3:
		await Game.say("ackermann", "So. Alarm aus. Kegel aus.")
	Game.main.sfx.stop()
	Game.swap_item("cone_saucer", "saucer")
	Game.add_item("incense_cone")
	if n == 1:
		await say("Der Melder. Natürlich. Den muss ich wieder abkleben.")


func panel(n: int, item: String) -> void:
	match item:
		"cone_saucer":
			await Game.main.flush_gesture()
			if n == 4:
				Game.set_flag("panel4_found")
				await say("Der Rauch … er wird in die Fuge gezogen.")
				await say("Dahinter ist ein Hohlraum. Mit Luftzug. Wie die Schraffur im Notizbuch.")
			else:
				await say("Der Rauch steigt gerade nach oben.")
		"uv_lamp":
			await Game.main.flush_gesture()
			await _uv_glow()
			if n == 4:
				Game.set_flag("plugs_found")
				await say("Alter Schellack leuchtet grünlich. Aber vier Zapfen bleiben dunkel. Die sind neu.")
				await say("Die Zwanzigerjahre hatten keinen Weißleim.", "martin/no_white_glue")
			else:
				await say("Alles grünlich. Alter Schellack, wie es sich gehört.")
		"spatula", "spatula_soot":
			if n == 4 and Game.flag("plugs_found"):
				if Game.flag("plugs_removed"):
					await say("Die Zapfen sind schon draußen.")
					return
				await Game.main.flush_gesture()
				Game.set_flag("plugs_removed")
				Game.set_flag("screws_found")
				await say("Raus mit euch …")
				await say("Darunter: Dreikant-Sicherheitsschrauben. Dafür passt kein normaler Bit.")
			else:
				await say("Welche Zapfen? Die sehen alle gleich alt aus.")
		"drill":
			if n == 4 and Game.flag("plugs_removed"):
				await say("Kein normaler Bit passt auf Dreikantschrauben.")
			else:
				await say("Ich bohre doch keine Löcher in ein Paneel aus den Zwanzigern.")
		"drill_bit":
			if n == 4 and Game.flag("plugs_removed"):
				await say("Hollmann, du alter Fuchs. Du hast es gewusst.", "martin/old_fox")
				await Game.main.flush_gesture()
				Game.main.sounds.event("screwdriver")
				await say("Die Schrauben kommen raus. Und das Paneel … lässt sich abnehmen.")
				Game.set_flag("panel_removed")
				refresh()
			else:
				await say("Hier sind keine Schrauben zu sehen.")
		_:
			await super.use_item("panel_%d" % n, item)


## UV-Lampe: Der Raum wird dunkel, alter Schellack leuchtet grünlich; die neuen Zapfen an Paneel 4 bleiben dunkel.
func _uv_glow() -> void:
	if Game.fast:
		return
	var shellac := _highlight.duplicate() as StandardMaterial3D
	shellac.albedo_color = Color(UV_SHELLAC, 0.0)
	for i in 5:
		(_things["panel_%d" % (i + 1)]["node"] as MeshInstance3D).material_overlay = shellac
	var all: Array = _model.find_children("*", "MeshInstance3D", true, false)
	var tint := func(c: Color):
		for mi: MeshInstance3D in all:
			if not mi.name.begins_with("shadow_"):
				(mi.material_override as StandardMaterial3D).albedo_color = c
	var tw := create_tween()
	tw.tween_method(tint, Color.WHITE, UV, 0.3)
	tw.parallel().tween_property(shellac, "albedo_color:a", UV_SHELLAC.a, 0.3)
	tw.tween_interval(1.6)
	tw.tween_method(tint, UV, Color.WHITE, 0.4)
	tw.parallel().tween_property(shellac, "albedo_color:a", 0.0, 0.4)
	tw.tween_callback(func():
		for i in 5:
			(_things["panel_%d" % (i + 1)]["node"] as MeshInstance3D).material_overlay = null)
	await Game.wait(0.4)


# Kapitel 8: Die Tür mit dem Kartenschlitz

func open_steel_door() -> void:
	await say("Mal sehen, ob sie hier passt.")
	await Game.main.flush_gesture()
	Game.main.sounds.event("card_door")
	await Game.wait(1.0)
	await say("… Grün.")
	await say("Hollmann hat ihnen die Karte abgenommen. Und dafür bezahlt.", "martin/black_card")
	Game.set_flag("steel_door_open")
	_swing("steel_door", doors["steel_door"])
	await Game.wait(0.8)
	await narrate("[Dahinter eine enge Aufzugskabine. Kühle Luft und der Geruch von Kyphi steigen herauf.]")
	await narrate("[Aus der Tiefe dringt ein an- und abschwellendes Rauschen, wie von einem Zug, der sehr schnell vorbeifährt.]")
	await Game.main.ending()
