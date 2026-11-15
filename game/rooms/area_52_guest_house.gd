extends Room
## Area 52: Gästehaus (concept/area_52.md, „Gästehaus“). Anderthalb Bildschirme, Martin normal groß. Haustür links,
## Schwarzes Brett mit der Vorladung (Vollbild area_52_summons), Schlüsselbrett (Schlüssel zu Zimmer 6, Ebene
## key_taken), Rauchmelder, Hausordnung, Frühstückstisch mit den zwei Anwärtern, am langen Tisch vor dem Fenster
## Dr. Voss (bis zur Anhörung), Tür zu Zimmer 6 rechts.

var voss: Npc
var cand_f: Npc
var cand_m: Npc


func _init() -> void:
	asset_dir = "area_52_guest_house"


func build() -> void:
	tint = Color(1.0, 0.99, 0.97)
	voss = add_npc("voss")
	cand_f = add_npc("candidate_f")
	cand_m = add_npc("candidate_m")
	hotspot("door", "Haustür", "none")
	hotspot("house_rules", "Hausordnung")
	hotspot("noticeboard", "Schwarzes Brett")
	hotspot("keys", "Schlüsselbrett")
	hotspot("detector", "Rauchmelder")
	hotspot("table", "Frühstückstisch")
	hotspot("candidate_f", "Anwärterin", "none")
	hotspot("candidate_m", "Anwärter", "none")
	hotspot("window", "Fenster")
	hotspot("desk", "Langer Tisch")
	hotspot("voss", "Frau mit Akten", "none")
	hotspot("room_door", "Tür zu Zimmer 6", "none")
	set_verbs({"door": "go", "room_door": "go", "voss": "talk", "candidate_f": "talk", "candidate_m": "talk",
		"noticeboard": "go"})


func refresh() -> void:
	layers["key_taken"].visible = Game.flag("took_key_room_6")
	voss.visible = A52.voss_here()
	for who in ["voss", "candidate_f", "candidate_m"]:
		var hs = find_hotspot(who)
		hs["area"] = Rect2(npcs[who].position, npcs[who].texture.get_size())


func is_active(hid: String) -> bool:
	if hid == "voss":
		return voss.visible
	return true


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
			await go("area_52_summons")
		"keys":
			if Game.flag("took_key_room_6"):
				await say("Ein Haken ist leer. Den Schlüssel zu Zimmer 6 habe ich.")
			else:
				await say("Drei Schlüssel mit Messingschildern. Einer hat die 6.")
		"detector":
			await say("Ein Rauchmelder. Auch hier.")
		"table":
			await say("Tee, Brot, zwei Tassen. Und zwei Leute, die schon zu lange hier frühstücken.")
		"candidate_f":
			await say("Eine junge Frau mit Dutt. Sie liest in einem kleinen grauen Heft und bewegt dabei die Lippen.")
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
			await go("area_52_cliff_path")
		"noticeboard":
			await go("area_52_summons")
		"keys":
			if Game.flag("took_key_room_6"):
				await refuse("Die anderen Schlüssel gehören nicht mir.")
			else:
				await take("key_room_6", "Zimmer 6 ist gerichtet, stand auf der Vorladung. Dann nehme ich den.")
		"room_door":
			if Game.has("key_room_6"):
				await go("area_52_room_6")
			else:
				await refuse("Abgeschlossen.")
		"voss":
			await talk_voss()
		"candidate_f":
			await talk_candidate_f()
		"candidate_m":
			await talk_candidate_m()
		"detector", "house_rules":
			await refuse("Lieber nicht.")
		"table", "desk", "window":
			await refuse("Das bringt mir nichts.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["room_door", "key_room_6"]:
			await go("area_52_room_6")
		["detector", "masking_tape"]:
			await refuse("Diesmal nicht. Wenn der verstummt, steht in zwei Minuten jemand in der Tür.")
		["voss", "linen_strip_written"], ["voss", "logbook_copy"], ["voss", "detonator_wire"]:
			await refuse("Das zeige ich ihr nicht jetzt. Morgen. Im Licht.")
		["voss", _]:
			await Game.say("voss", "Legen Sie das morgen auf den Stein, wenn es etwas taugt.")
		["candidate_f", _], ["candidate_m", _]:
			await Game.say("candidate_m", "Wir nehmen nichts von Ihnen an. Nichts für ungut.")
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
		return
	var opts := ["Was werfen Sie mir vor?", "Was passiert bei der Anhörung?", "Auf Wiedersehen."]
	var c: String = opts[await Game.choose(opts)]
	await say(c)
	match c:
		"Was werfen Sie mir vor?":
			await Game.say("voss", "Steht auf der Vorladung. Der Absturz von 412 und Stollen 7. Lesen Sie, dann reden wir.")
		"Was passiert bei der Anhörung?":
			await Game.say("voss", "Sie legen die Hand auf den Stein und sagen die Wahrheit. Das Licht erledigt den Rest.")
		_:
			await Game.say("voss", "Bis morgen, 666. Schlafen Sie gut.")


func talk_candidate_f() -> void:
	await say("Guten Tag.")
	if not Game.flag("cand_f_met"):
		Game.set_flag("cand_f_met")
		await Game.say("candidate_f", "Sie sind 666? Der mit der Vorladung? Wir kennen Sie nicht.")
		return
	await Game.say("candidate_f", "Regel drei kennt jeder. Durchgefallen wird an Regel vier.")
	await Game.say("candidate_f", "Wer anklagt und nichts in der Hand hat, geht ohne Karte nach Hause.")


func talk_candidate_m() -> void:
	await say("Guten Tag.")
	if not Game.flag("cand_m_met"):
		Game.set_flag("cand_m_met")
		await Game.say("candidate_m", "Wir warten seit Tagen auf die Prüfung zum schwarzen Grad. Die nimmt die Revision ab. Und die hat gerade anderes zu tun.")
		return
	await Game.say("candidate_m", "Im Kollegium ist seit einem halben Jahr ein Sitz frei. Er geht an den, der einen großen Fall löst.")
	await Game.say("candidate_m", "Raten Sie, wer seit einem halben Jahr keinen kleinen mehr anfasst.")
	await Game.say("candidate_f", "Pst. Der Melder.")
	await Game.say("candidate_m", "Ich sage ja nichts. Ich sage nur, dass sie noch nie einen Fall verloren hat.")
	if not Game.flag("detector_hint"):
		Game.set_flag("detector_hint")
		await say("Der Melder. Im Gästehaus haben die Wände offenbar Ohren.")
