extends Room3D
## Antarktis: Schleuse (Teil 2). Im Spind hängt der XXL-Kälteanzug (er bleibt immer hier: Martin zieht ihn
## am Spind an, bevor er hinausgeht, und hängt ihn danach zurück; gewechselt wird bei dunklem Bild). Die Anzugheizung braucht einen geladenen Akku (der aus dem Akkuschrauber ist leer).
## Das Außentor ist festgefroren; Salz hilft bei -68 °C nicht, nur die Torheizung, und der fehlt Sicherung F7.
## Läuft sie, taut das Eis (Knoten tool_gate_ice) sichtbar ab, sobald Martin hereinkommt.
## Im Wartungsschrank steht der Glykol-Kanister (gebraucht erst in Prüfung 3).
## Maße wie in kyphi-assets/rooms3d/antarctica_airlock/scene.py.

const GATE_X := -0.55
const DOOR_Z := 2.7
const MELT_TIME := 4.0
## Inneres des Spinds: Mitte und halbe Breite, Rückwand und Tiefe, unten und oben (m)
const LOCKER_X := Vector2(1.93, 0.436)
const LOCKER_Z := Vector2(0.053, 0.77)
const LOCKER_Y := Vector2(0.103, 2.24)
const CHANGE_TIME := 1.8          # s dunkel beim Umziehen

signal _arrived

## Martin trägt den Anzug, der Spind ist leer
var _suit_on := false
var _lining := Node3D.new()


func build() -> void:
	camera_box = AABB(Vector3(-2.75, 0.25, 0.9), Vector3(5.0, 3.0, 6.8))
	camera.max_dist = 5.5
	camera.view(4.0, 3.0, 4.0)
	mirror_in_floor(["floor"], 0.72, ["outside"])
	# vor Portal und Spinden, neben den Schneewehen
	floor_poly = PackedVector2Array([Vector2(-2.3, 1.35), Vector2(1.95, 1.35), Vector2(1.95, 6.6), Vector2(-2.3, 6.6)])
	doors = {"platform_door": -75.0, "gate": 78.0}
	entries = {
		"": [Vector3(0, 0, 3.2), 180.0, ""],
		"antarctica_platform": [Vector3(-2.1, 0, DOOR_Z), 75.0, "platform_door"],
		"antarctica_antenna": [Vector3(GATE_X, 0, 1.6), 0.0, "gate"],
	}
	walks = {"gate": Vector2(GATE_X, 1.35), "suit": Vector2(1.75, 1.5), "locker": Vector2(1.7, 3.7)}
	# kaltes Licht von oben, warmer Schein aus dem Spind des Anzugs, rote Warnlampe
	martin_light(Vector3(-55, 20, 0), 0.45, Color(0.72, 0.87, 1.0))
	martin_light(Vector3(-35, -140, 0), 0.25, Color(0.6, 0.8, 1.0))
	martin_lamp(Vector3(1.93, 1.9, 0.8), 1.1, 2.4, Color(1.0, 0.75, 0.42))
	martin_lamp(Vector3(-2.6, 1.6, 1.0), 0.8, 1.6, Color(1.0, 0.15, 0.1))

	hotspot("platform_door", "Tür zum Bahnsteig", "hip")
	hotspot("gate", "Außentor", "hip")
	hotspot("cabinet", "Wartungsschrank")
	hotspot("glycol_canister", "Kanister")
	hotspot("raincoat", "Spind mit Regenjacke")
	hotspot("suit", "Kälteanzug im Spind")
	hotspot("locker", "Großer Schrank")
	add_parts("gate", ["gate_frame", "tool_gate_ice"])
	add_parts("platform_door", ["platform_frame"])
	for hid in ["cabinet", "raincoat", "suit"]:
		add_niche(hid)
	set_verbs({"platform_door": "go", "gate": "go"})
	_line_locker()


func refresh() -> void:
	show_thing("glycol_canister", not Game.flag("took_glycol_canister"))
	show_thing("suit", not _suit_on)
	_lining.visible = _suit_on
	show_part("tool_suit_tape", Game.flag("suit_taped") and not _suit_on)
	show_part("tool_gate_ice", not Game.flag("gate_thawed"))


## Auskleidung des leeren Spinds: In seine Wände ist der Schatten des Anzugs eingebrannt, sie deckt ihn zu. Der Verlauf
## ahmt die Lampe oben im Spind nach.
func _line_locker() -> void:
	add_child(_lining)
	var tall := LOCKER_Y.y - LOCKER_Y.x
	var deep := LOCKER_Z.y - LOCKER_Z.x
	var y := (LOCKER_Y.x + LOCKER_Y.y) / 2.0
	var z := (LOCKER_Z.x + LOCKER_Z.y) / 2.0
	_panel(Vector3(LOCKER_X.x, y, LOCKER_Z.x), Vector3.ZERO, Vector2(2.0 * LOCKER_X.y, tall), Color(0.40, 0.33, 0.26), Color(0.13, 0.11, 0.10))
	for s in [-1.0, 1.0]:
		_panel(Vector3(LOCKER_X.x + s * LOCKER_X.y, y, z), Vector3(0, -90.0 * s, 0), Vector2(deep, tall), Color(0.30, 0.24, 0.19), Color(0.09, 0.08, 0.07))
	_panel(Vector3(LOCKER_X.x, LOCKER_Y.x, z), Vector3(-90, 0, 0), Vector2(2.0 * LOCKER_X.y, deep), Color(0.10, 0.09, 0.08), Color(0.05, 0.05, 0.05))


func _panel(at: Vector3, turn: Vector3, panel_size: Vector2, top: Color, bottom: Color) -> void:
	var g := Gradient.new()
	g.colors = [top, bottom]
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 8
	t.fill_to = Vector2(0, 1)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = t
	var q := QuadMesh.new()
	q.size = panel_size
	q.material = m
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.position = at
	mi.rotation_degrees = turn
	_lining.add_child(mi)


func is_active(hid: String) -> bool:
	return hid != "glycol_canister" or not Game.flag("took_glycol_canister")


## Von draußen kommt er im Anzug herein
func place_player(from: String, pos = null) -> void:
	super(from, pos)
	if from == "antarctica_antenna" and pos == null and not Game.fast:
		_wear(true)


func on_enter(_from: String) -> void:
	if _suit_on:
		await _change(false)
	if not Game.flag("airlock_seen"):
		Game.set_flag("airlock_seen")
		await say("Die Schleuse nach draußen. Hier ist es schon so kalt, dass mir die Nase zufriert.")
	if Game.flag("gate_fuse_in"):
		await thaw()


## Die Torheizung läuft: Das Eis am Tor verschwindet
func thaw() -> void:
	if Game.flag("gate_thawed"):
		return
	Game.set_flag("gate_thawed")
	Game.main.sounds.event("ice")
	if not Game.fast:
		await fade_out("tool_gate_ice", MELT_TIME)
	refresh()
	await say("Das Außentor. Die Torheizung hat das Eis gelöst.")


func look(hid: String) -> void:
	match hid:
		"platform_door":
			await say("Die Tür zurück zum Bahnsteig.")
		"gate":
			if Game.flag("gate_thawed"):
				await say("Das Außentor. Die Torheizung hat das Eis gelöst.")
			else:
				await say("Das Außentor, dick mit Eis überzogen. Das Handrad ist festgefroren.")
		"cabinet":
			await say("Ein Wartungsschrank: Haken, Seile, Werkzeug.")
		"glycol_canister":
			await say("Ein Kanister: „Frostschutz (Glykol) – Pistenraupe“.")
		"raincoat":
			await say("Eine Regenjacke. In der Antarktis. Jemand hat Humor.")
		"suit":
			if Game.flag("suit_taped"):
				await say("Der Kälteanzug, mit Gewebeband abgebunden. Sieht furchtbar aus. Hält aber.")
			else:
				await say("Ein Kälteanzug. Größe XXL. Der einzige, der noch da ist. Mit Heizung und Klettergurt.")
		"locker":
			await say("Verschlossen. Laut Aufkleber: Ersatzteile Pistenraupe.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"platform_door":
			await go("antarctica_platform", "platform_door")
		"gate":
			await gate()
		"glycol_canister":
			await take("glycol_canister", "Den nehme ich mal mit. Frostschutz kann man immer brauchen.")
		"suit":
			if _can_go_out():
				await gate()
			elif Game.flag("suit_heated"):
				await say("Den ziehe ich an, wenn ich rausgehe.")
			else:
				await say("Ohne Heizung ist der Anzug nur eine dicke Decke. Bei minus 68 reicht das nicht.")
		"raincoat":
			await say("Die nützt hier niemandem.")
		"cabinet":
			await say("Das Werkzeug lasse ich hier. Die Seile auch.")
		"locker":
			await say("Zu.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["suit", "duct_tape"]:
			if Game.flag("suit_taped"):
				await say("Noch mehr Band, und ich komme gar nicht mehr hinein.")
				return
			await Game.main.flush_gesture()
			Game.main.sounds.event("tape")
			Game.set_flag("suit_taped")
			refresh()
			await say("Ärmel, Hüfte, Beine. Abgebunden wie ein Rollbraten.")
			await say("Jetzt flattert da nichts mehr.")
		["suit", "drill"], ["suit", "drill_bit"]:
			if Game.flag("drill_battery_out"):
				await say("Den Akku habe ich schon herausgenommen.")
				return
			await Game.main.flush_gesture(true)
			Game.set_flag("drill_battery_out")
			Game.add_item("drill_battery")
			await say("Die Anzugheizung hat ein Akkufach. Der Akku vom Akkuschrauber passt!")
			await say("… und ist leer. Den muss ich irgendwo laden.")
		["suit", "drill_battery"]:
			await say("Leer. Damit wird nichts warm.")
		["suit", "drill_battery_charged"]:
			await Game.main.flush_gesture()
			Game.remove_item("drill_battery_charged")
			Game.set_flag("suit_heated")
			await say("Klick. Die Heizung läuft. Jetzt kann ich raus.")
		["gate", "salt"]:
			await say("Salz taut Eis nur bis minus 21 Grad. Draußen sind es minus 68.")
		["gate", "glycol_canister"]:
			await say("Glykol bei minus 68? Das wird Gelee.")
		["gate", "thermos"]:
			await say("Für ein ganzes Tor reicht der Tee nicht.")
		_:
			await super(hid, item)


func gate() -> void:
	if not Game.flag("gate_fuse_in"):
		await say("Festgefroren. Das Tor hat eine Heizung, aber die ist aus.")
		return
	await thaw()
	if not Game.flag("suit_heated"):
		await say("Das Eis ist weg. Aber ohne Heizung im Anzug halte ich da draußen keine fünf Minuten.")
		return
	if not Game.fast:
		await _change(true)
		await _walk(super.stand(find_hotspot("gate"), false))
		await Game.main.player.face(_things["gate"]["center"])
	await go("antarctica_antenna", "gate")


func _can_go_out() -> bool:
	return Game.flag("gate_fuse_in") and Game.flag("suit_heated")


## Hinaus geht es über den Spind, gleich an die Stelle, an der er sich umzieht
func stand(hs: Dictionary, with_item: bool) -> Vector3:
	if hs["id"] in ["gate", "suit"] and not with_item and _can_go_out():
		var at: Vector3 = find_hotspot("suit")["walk"]
		_facing[hs["id"]] = _things["suit"]["center"] - at
		return at
	return super(hs, with_item)


## Am Spind in den Anzug oder heraus; ein Klick überspringt Weg und Pause
func _change(on: bool) -> void:
	var player: Martin3D = Game.main.player
	Game.main.pending_gesture = ""
	await _walk(find_hotspot("suit")["walk"])
	await player.face(_things["suit"]["center"])
	var reached := [false]
	var reach := func() -> void:
		await player.gesture("hip", func(): Game.main.sounds.event("suit_on" if on else "suit_off"))
		reached[0] = true
	reach.call()
	await Game.main.ui.wait_or_skip(0.7)
	await Game.main.ui.fade_out(0.35)
	await Game.main.ui.wait_or_skip(CHANGE_TIME)
	player.end_gesture()
	while not reached[0]:       # sonst endet die Geste erst, wenn er schon wieder geht
		await get_tree().process_frame
	_wear(on)
	player.face(_things["gate"]["center"], true)
	await Game.main.ui.fade_in(0.35)


func _wear(on: bool) -> void:
	_suit_on = on
	Game.main.player.set_suit(on)
	refresh()


func _walk(to: Vector3) -> void:
	var player: Martin3D = Game.main.player
	var walk := func() -> void:
		await player.walk_to(to, false, true)
		await get_tree().process_frame      # steht er schon dort, hört sonst noch niemand zu
		_arrived.emit()
	walk.call()
	await Game.main.ui.until_or_skip(_arrived)
	player.stop()
	player.position = to
