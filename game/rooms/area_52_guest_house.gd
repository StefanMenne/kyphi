extends Room3D
## Area 52: Stube des Gästehauses (concept/area_52.md, „Gästehaus“). Links die Haustür, das Schwarze Brett mit der Vorladung (Nahansicht)
## und das Schlüsselbrett, hinten links der Frühstückstisch mit dem Anwärter unter dem Rauchmelder, rechts am langen Tisch vor dem
## Fenster Dr. Voss (bis zur Anhörung), rechts die Tür zu Zimmer 6.
## Maße wie in kyphi-assets/rooms3d/area_52_guest_house/scene.py.

const VOSS := "res://assets/characters/voss3d/voss.glb"
const CANDIDATE := "res://assets/characters/candidate3d/candidate.glb"
## Füße der Sitzenden
const VOSS_AT := Vector3(2.0, 0, 0.97)
const CANDIDATE_AT := Vector3(-2.75, 0, 0.98)
const CANDIDATE_YAW := 72.0
const DESK := AABB(Vector3(1.14, 0, 0.45), Vector3(1.72, 1.0, 1.3))
const STOVE := AABB(Vector3(-0.55, 0, 0.2), Vector3(0.6, 2.5, 0.5))
## Nahansicht der Vorladung: Kamera, Blickpunkt
const SUMMONS_VIEW := [Vector3(-2.93, 1.55, 2.77), Vector3(-3.6, 1.55, 2.77)]

var voss: Npc3D
var candidate: Npc3D


func build() -> void:
	camera_box = AABB(Vector3(-3.4, 0.25, 0.4), Vector3(6.8, 1.95, 4.6))
	camera.max_dist = 3.8
	camera.solids = [DESK, STOVE]
	# vor Frühstückstisch, Ofen und langem Tisch; vorn um die Truhenbank herum
	floor_poly = PackedVector2Array([Vector2(-3.3, 1.8), Vector2(-1.2, 1.8), Vector2(-1.2, 1.15), Vector2(0.9, 1.15), Vector2(0.9, 2.05),
		Vector2(3.3, 2.05), Vector2(3.3, 4.9), Vector2(2.4, 4.9), Vector2(2.4, 4.4), Vector2(0.3, 4.4), Vector2(0.3, 4.9), Vector2(-3.3, 4.9)])
	doors = {"door": -80.0, "room_door": 80.0}
	entries = {
		"": [Vector3(-0.6, 0, 3.4), 170.0, ""],
		"area_52_cliff_path": [Vector3(-3.15, 0, 4.05), 90.0, "door"],
		"area_52_room_6": [Vector3(3.15, 0, 3.35), -90.0, "room_door"],
	}
	# Vor den Sitzenden steht Martin seitlich, sonst verdeckt er sie
	walks = {"door": Vector2(-3.25, 4.05), "noticeboard": Vector2(-2.9, 2.8), "keys": Vector2(-3.05, 2.02), "house_rules": Vector2(-1.2, 1.25),
		"detector": Vector2(-1.2, 1.8), "table": Vector2(-1.8, 1.9), "candidate_m": Vector2(-1.45, 1.95), "window": Vector2(0.85, 1.3),
		"desk": Vector2(1.3, 2.1), "voss": Vector2(0.85, 1.7), "room_door": Vector2(3.25, 3.35)}
	_env.ambient_light_color = Color(0.92, 0.95, 1.0)
	martin_light(Vector3(-50, 175, 0), 0.45, Color(0.88, 0.94, 1.0))
	martin_light(Vector3(-35, -15, 0), 0.5, Color(1.0, 0.95, 0.87))
	voss = add_npc3d("voss", VOSS, VOSS_AT, 0.0, 0.94)
	voss.set_sitting(true)
	candidate = add_npc3d("candidate_m", CANDIDATE, CANDIDATE_AT, CANDIDATE_YAW)
	candidate.set_sitting(true)
	hotspot("door", "Haustür", "hip")
	hotspot("house_rules", "Hausordnung", "none")
	hotspot("noticeboard", "Schwarzes Brett", "none")
	hotspot("keys", "Schlüsselbrett")
	hotspot("detector", "Rauchmelder", "none")
	hotspot("table", "Frühstückstisch")
	hotspot("candidate_m", "Anwärter", "none")
	hotspot("window", "Fenster", "none")
	hotspot("desk", "Langer Tisch")
	hotspot("voss", "Frau mit Akten", "none")
	hotspot("room_door", "Tür zu Zimmer 6", "hip")
	set_verbs({"door": "go", "room_door": "go", "voss": "talk", "candidate_m": "talk"})
	add_parts("keys", ["key_room_6"])
	add_parts("table", ["breakfast", "bread_basket", "empty_chair", "candidate_chair"])
	add_parts("desk", ["desk_files", "tea_cup", "voss_chair"])
	show_part("tool_detector_led", false)


func refresh() -> void:
	show_part("tool_key_room_6", not Game.flag("took_key_room_6"))
	voss.visible = A52.voss_here()


func is_active(hid: String) -> bool:
	if in_close_up():
		return hid == "noticeboard"
	return (hid != "voss" or voss.visible) and super(hid)


## Nahansicht der Vorladung: Martin geht erst hin
func _read_summons() -> void:
	if in_close_up():
		return
	var player: Martin3D = Game.main.player
	if not await player.walk_to(find_hotspot("noticeboard")["walk"]):
		return
	await player.face(_things["noticeboard"]["center"])
	enter_close_up(Transform3D(Basis.IDENTITY, SUMMONS_VIEW[0]).looking_at(SUMMONS_VIEW[1]))
	if not Game.flag("summons_read"):
		Game.set_flag("summons_read")
		await say("Eine Vorladung. Für mich.")
		await say("Niemand hält mich hier für einen Fremden. Man hält mich für den Saboteur.")


func display_name(hs: Dictionary) -> String:
	if hs["id"] == "voss" and Game.flag("voss_met"):
		return "Dr. Voss"
	return hs["name"]


func on_enter(_from: String) -> void:
	if not Game.flag("guest_house_seen"):
		Game.set_flag("guest_house_seen")
		await say("Ein Gästehaus. Gemütlich, wenn man die Akten auf dem langen Tisch übersieht.")


func look(hid: String) -> void:
	match hid:
		"door":
			await say("Die Haustür zum Klippenweg.")
		"house_rules":
			await Game.note("Hausordnung\n\nRauchen verboten.\nDie Melder sind sehr empfindlich.")
		"noticeboard":
			await _read_summons()
		"keys":
			if Game.flag("took_key_room_6"):
				await say("Ein Haken ist leer. Den Schlüssel zu Zimmer 6 habe ich.")
			else:
				await say("Drei Schlüssel mit Messingschildern. Einer hat die 6.")
		"detector":
			await say("Ein Rauchmelder. Auch hier.")
		"table":
			await say("Tee, Brot, zwei Tassen. Und zwei Leute, die schon zu lange hier frühstücken.")
		"candidate_m":
			await say("Ein rothaariger Mann mit Teetasse. Er sieht aus, als wüsste er über jeden hier etwas.")
		"window":
			await say("Der Leuchtturm. Weiß mit rotem Band.")
		"desk":
			await say("Ein langer Tisch mit Akten in drei ordentlichen Stapeln und einer Teetasse.")
		"voss":
			await say("Eine Frau in Purpur, mit randloser Brille, über ihren Akten. Sie sitzt da, als gehöre ihr das Haus.")
		"room_door":
			await say("Die Tür zu Zimmer 6.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"door":
			await go("area_52_cliff_path", hid)
		"noticeboard":
			await say("Die bleibt hängen. Sie ist ja für alle gedacht.")
		"keys":
			if Game.flag("took_key_room_6"):
				await say("Die anderen Schlüssel gehören nicht mir.")
			else:
				await take("key_room_6", "Zimmer 6 ist gerichtet, stand auf der Vorladung. Dann nehme ich den.")
		"room_door":
			if Game.has("key_room_6"):
				await go("area_52_room_6", hid)
			else:
				await say("Abgeschlossen.")
		"voss":
			await talk_voss()
		"candidate_m":
			await talk_candidate_m()
		"detector", "house_rules":
			await say("Lieber nicht.")
		"table", "desk", "window":
			await say("Das bringt mir nichts.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["room_door", "key_room_6"]:
			await go("area_52_room_6", hid)
		["detector", "masking_tape"]:
			await say("Diesmal nicht. Wenn der verstummt, steht in zwei Minuten jemand in der Tür.")
		["voss", "linen_strip_written"], ["voss", "logbook_copy"], ["voss", "detonator_wire"]:
			await say("Das zeige ich ihr nicht jetzt. Morgen. Im Licht.")
		["voss", _]:
			await Game.say("voss", "Legen Sie das morgen auf den Stein, wenn es etwas taugt.")
		["candidate_m", _]:
			await Game.say("candidate_m", "Ich nehme nichts von Ihnen an. Nichts für ungut.")
		_:
			await super(hid, item)


func talk_voss() -> void:
	if not Game.flag("voss_met"):
		Game.set_flag("voss_met")
		await say("Guten Tag.")
		await Game.say("voss", "666. Sechsundzwanzig Monate keine Fahrt, kein Beitrag. Und dann in einer Woche die Antarktis und Stollen 7.")
		await Game.say("voss", "Sie tauchen auf, wo etwas kaputtgeht.")
		await say("Oder wo etwas wieder ganz wird.")
		await Game.say("voss", "Das klären wir morgen. Im Licht. Dr. Voss, Revision.")
	while true:
		var opts := ["Was werfen Sie mir vor?", "Was passiert bei der Anhörung?", "Auf Wiedersehen."]
		var c: String = opts[await Game.choose(opts)]
		await say(c)
		match c:
			"Was werfen Sie mir vor?":
				await Game.say("voss", "Das steht auf der Vorladung. Es geht um den Absturz von 412 und um Stollen 7. Lesen Sie, dann reden wir.")
			"Was passiert bei der Anhörung?":
				await Game.say("voss", "Sie legen die Hand auf den Stein und sagen die Wahrheit. Das Licht erledigt den Rest.")
			_:
				await Game.say("voss", "Bis morgen, 666. Schlafen Sie gut.")
				return


## Der freie Sitz im Kollegium (Voss' Motiv) und der Melder, die Regeln
func talk_candidate_m() -> void:
	if not Game.flag("cand_m_met"):
		Game.set_flag("cand_m_met")
		await say("Guten Tag.")
		await Game.say("candidate_m", "Sie sind 666? Der mit der Vorladung? Ich kenne Sie nicht.")
		await Game.say("candidate_m", "Ich warte seit Tagen auf die Prüfung zum schwarzen Grad. Die nimmt die Revision ab. Und die hat gerade anderes zu tun.")
	while true:
		var opts := ["Warum hat die Revision gerade anderes zu tun?", "Worauf kommt es bei der Prüfung an?", "Viel Glück."]
		var c: String = opts[await Game.choose(opts)]
		await say(c)
		match c:
			"Warum hat die Revision gerade anderes zu tun?":
				await Game.say("candidate_m", "Im Kollegium ist seit einem halben Jahr ein Sitz frei. Er geht an den, der einen großen Fall löst.")
				await Game.say("candidate_m", "Raten Sie, wer seit einem halben Jahr keinen kleinen mehr anfasst.")
				await Game.say("candidate_m", "Nicht so laut. Der Melder.")
				await Game.say("candidate_m", "Ich sage ja nichts. Ich sage nur, dass sie noch nie einen Fall verloren hat.")
				if not Game.flag("detector_hint"):
					Game.set_flag("detector_hint")
					await say("Der Melder. Im Gästehaus haben die Wände offenbar Ohren.")
			"Worauf kommt es bei der Prüfung an?":
				await Game.say("candidate_m", "Regel drei kennt jeder. Durchgefallen wird an Regel vier.")
				await Game.say("candidate_m", "Wer anklagt und nichts in der Hand hat, geht ohne Karte nach Hause.")
			_:
				return
