extends Room3D
## Werkstatt: die meisten Werkzeuge liegen hier.

## Gegenstand -> [Name, Geste]
const TOOLS := {
	"ladder": ["Malerleiter", "hip"],
	"brush": ["Pinsel", "high"],
	"spatula": ["Spatel", "high"],
	"drill": ["Akkuschrauber", "high"],
	"uv_lamp": ["UV-Lampe", "high"],
	"tweezers": ["Pinzette", "high"],
	"evidence_bag": ["Fundtütchen", "high"],
	"caliper": ["Messschieber", "high"],
	"saucer": ["Untertasse", "high"],
	"masking_tape": ["Kreppband", "high"],
}


func build() -> void:
	# vor den Möbeln steht nichts: ein Rechteck reicht
	floor_poly = PackedVector2Array([Vector2(-2.0, 1.3), Vector2(2.35, 1.3), Vector2(2.35, 3.05), Vector2(-2.0, 3.05)])
	camera_box = AABB(Vector3(-2.33, 0.2, 0.2), Vector3(4.89, 2.27, 6.1))
	doors = {"lobby_door": -80.0, "altar_door": 80.0}
	entries = {
		"": [Vector3(0, 0, 1.9), 0.0, ""],
		"lobby": [Vector3(-1.8, 0, 1.45), 60.0, "lobby_door"],
		"altar_room": [Vector3(2.05, 0, 1.45), -60.0, "altar_door"],
	}
	# Deckenlicht weich von vorn, dazu der Schein der beiden Tischlampen
	martin_light(Vector3(-24, -28, 0), 0.5)
	martin_light(Vector3(-12, 38, 0), 0.34)
	for p in [Vector3(-0.7, 1.1, 0.6), Vector3(1.1, 1.2, 0.6)]:
		martin_lamp(p, 0.7, 1.7, Color(1.0, 0.74, 0.45))
	hotspot("boxes", "Kisten")
	hotspot("boxes2", "Kisten")
	hotspot("shelf", "Regal")
	hotspot("pegboard", "Lochwand")
	hotspot("bench", "Werkbank")
	hotspot("poster", "Vermessungsblatt", "none")
	for item in TOOLS:
		hotspot(item, TOOLS[item][0], TOOLS[item][1])
		set_verbs({item: "take"})
	hotspot("lobby_door", "Tür zur Lobby", "hip")
	hotspot("altar_door", "Tür zum Altarraum", "hip")
	add_parts("bench", ["bench_props", "under_bench"])
	for hid in ["shelf", "pegboard"]:
		add_niche(hid)
	set_verbs({"lobby_door": "go", "altar_door": "go"})


func refresh() -> void:
	for item in TOOLS:
		show_thing(item, not Game.flag("took_" + item))


func is_active(hid: String) -> bool:
	if hid in TOOLS:
		return not Game.flag("took_" + hid)
	return true


func look(hid: String) -> void:
	match hid:
		"boxes", "boxes2":
			await say("Verpackungsmaterial und Restaurierungsabfälle.")
		"shelf":
			await say("Lösemittel, Pigmente, Schellack. Alles ordentlich beschriftet.")
		"pegboard":
			await say("Die Lochwand. Jedes Werkzeug hat seinen Platz.")
		"bench":
			await say("Meine Werkbank.")
		"poster":
			await say("Das Vermessungsblatt zum Opferaltar. Wunderschön gezeichnet. Nur die Maße kann kein Mensch lesen.")
		"ladder":
			await say("Die Malerleiter.")
		"saucer":
			await say("Eine Untertasse. Darauf mische ich Retuschierfarben.")
		"masking_tape":
			await say("Kreppband: „VORSICHT – FRISCH RESTAURIERT“. Davon habe ich reichlich.")
		"drill":
			await say("Der Akkuschrauber. Für Spezialschrauben habe ich keinen passenden Bit.")
		"lobby_door":
			await say("Die Tür zur Lobby.")
		"altar_door":
			await say("Die Tür zum Altarraum.")
		_:
			if hid in TOOLS:
				await say(ItemLogic.LOOK.get(hid, "Werkzeug."))
			else:
				await super(hid)


func use(hid: String) -> void:
	match hid:
		"lobby_door":
			await go("lobby", "lobby_door")
		"altar_door":
			await go("altar_room", "altar_door")
		"poster":
			await say("Das bleibt hängen. Es ist das Einzige hier, das ich nicht restaurieren muss.")
		"boxes", "boxes2", "shelf", "pegboard", "bench":
			await say("Was ich brauche, liegt offen herum.")
		_:
			if hid in TOOLS:
				await take(hid)
			else:
				await super(hid)
