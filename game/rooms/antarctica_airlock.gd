extends Room3D
## Antarktis: Schleuse (Teil 2). Im Spind hängt der XXL-Kälteanzug (er bleibt immer hier: Martin zieht ihn
## nur draußen an). Die Anzugheizung braucht einen geladenen Akku (der aus dem Akkuschrauber ist leer).
## Das Außentor ist festgefroren; Salz hilft bei -68 °C nicht, nur die Torheizung, und der fehlt Sicherung F7.
## Läuft sie, taut das Eis (Knoten tool_gate_ice) sichtbar ab, sobald Martin hereinkommt.
## Im Wartungsschrank steht der Glykol-Kanister (gebraucht erst in Prüfung 3).
## Maße wie in kyphi-assets/rooms3d/antarctica_airlock/scene.py.

const GATE_X := -0.55
const DOOR_Z := 2.7
const MELT_TIME := 4.0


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


func refresh() -> void:
	show_thing("glycol_canister", not Game.flag("took_glycol_canister"))
	show_part("tool_suit_tape", Game.flag("suit_taped"))
	show_part("tool_gate_ice", not Game.flag("gate_thawed"))


func is_active(hid: String) -> bool:
	return hid != "glycol_canister" or not Game.flag("took_glycol_canister")


func on_enter(_from: String) -> void:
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
			if Game.flag("suit_heated"):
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
	await go("antarctica_antenna", "gate")
