extends Room3D
## ABC GmbH: Werkstor (concept/abc_gmbh.md, „Werkstor (Bahnhof)“). Links die Vakuumröhre und der Zug, hinten der Klinkerbau mit
## Vordach: Werkstor mit Schlupftür (Maschinenhalle), Stechuhr und Kartenregale, Türen zu Werkstatt und Lohnbüro, Tafel
## „Unfallfrei“ und Sprengplan; rechts das Sprengstofflager mit dem Buch an der Kette. Tafel, Plan und Buch sind Nahansichten.
## Maße wie in kyphi-assets/rooms3d/abc_station/scene.py.

## Mitte der Zugschleuse in der linken Wand (x, z)
const LOCK := Vector2(-9.0, 11.5)
## Nahansichten: Hotspot -> [Kamera, Blickpunkt]
const VIEWS := {
	"board": [Vector3(4.1, 3.33, 3.5), Vector3(4.1, 3.33, 0.0)],
	"blast_plan": [Vector3(6.62, 1.70, 1.45), Vector3(6.62, 1.70, 0.0)],
	"ledger": [Vector3(9.95, 1.62, 3.92), Vector3(9.95, 1.02, 3.42)],
}
## Hälften des Sprengplans, nur in der Nahansicht anzuklicken: Mitte und Größe
const PLAN_PARTS := {
	"face": [Vector3(6.32, 1.72, 0.045), Vector2(0.48, 0.52)],
	"section": [Vector3(6.88, 1.72, 0.045), Vector2(0.58, 0.52)],
}
const CANOPY := AABB(Vector3(-3.4, 4.5, -1), Vector3(11.3, 2.0, 3.8))
const BUNKER := AABB(Vector3(7.8, 0, -1.5), Vector3(4.0, 3.0, 4.75))
const TOWER := AABB(Vector3(-6.6, 0, -1.5), Vector3(3.0, 8.5, 2.8))

var _lock := TrainLock.new()
## Hotspot der offenen Nahansicht
var _near := ""
var _plan_bodies: Array[RID] = []


func build() -> void:
	camera_box = AABB(Vector3(-8.0, 0.25, 0.5), Vector3(18.2, 7.0, 15.2))
	camera.max_dist = 9.0
	camera.min_pitch = -20.0
	camera.solids = [CANOPY, BUNKER, TOWER]
	camera.view(-10.0, 1.0, 6.0)
	_lock.setup(self, Vector3(LOCK.x, 0, LOCK.y), 90.0)
	floor_poly = PackedVector2Array([
		Vector2(-3.2, 0.65), Vector2(7.45, 0.65), Vector2(7.45, 3.95), Vector2(10.4, 3.95), Vector2(10.4, 5.6), Vector2(9.0, 5.6),
		Vector2(9.0, 11.6), Vector2(10.4, 11.6), Vector2(10.4, 15.3), Vector2(-8.2, 15.3),
		_lock.floor_at(-2.2, 0.8), _lock.floor_at(-2.2, -0.85), _lock.floor_at(2.2, -0.85), _lock.floor_at(2.2, 0.8),
		Vector2(-5.0, 8.4), Vector2(-5.0, 1.8), Vector2(-3.2, 1.8)])
	doors = {"workshop_door": 80.0, "payroll_door": 80.0, "gate": -80.0}
	entries = {
		"": [Vector3(0.5, 0, 6.0), 180.0, ""],
		"train_cabin": [_lock.point(0.0, 3.6), 150.0, ""],
		"abc_workshop": [Vector3(3.15, 0, 0.95), 0.0, "workshop_door"],
		"abc_payroll_office": [Vector3(5.05, 0, 0.95), 0.0, "payroll_door"],
		"abc_machine_hall": [Vector3(-0.25, 0, 0.95), 0.0, "gate"],
	}
	var platform := _lock.floor_at(TrainLock.DOOR_X, 0.5)
	walks = {"train": platform, "train_door": platform, "tube": Vector2(-6.6, 8.7), "carts": Vector2(-5.0, 5.3),
		"workshop_door": Vector2(3.3, 0.75), "payroll_door": Vector2(5.2, 0.75), "gate": Vector2(-0.4, 0.75), "board": Vector2(4.1, 3.2),
		"sign": Vector2(2.3, 5.5), "bunker_door": Vector2(8.8, 3.95), "hatch": Vector2(9.95, 3.95), "ledger": Vector2(9.95, 3.95),
		"blast_plan": Vector2(6.6, 0.75), "face": Vector2(6.6, 0.75), "section": Vector2(6.6, 0.75)}
	# warmes Licht unter dem Vordach und vom Turm, kühles Grundlicht aus dem Gewölbe
	martin_light(Vector3(-60, 160, 0), 0.35, Color(0.75, 0.86, 1.0))
	martin_light(Vector3(-55, 15, 0), 0.40, Color(1.0, 0.88, 0.70))
	for x in [-1.5, 2.0, 5.5]:
		martin_lamp(Vector3(x, 4.2, 1.6), 1.3, 6.0, Color(1.0, 0.75, 0.45))
	martin_lamp(Vector3(9.3, 2.4, 4.0), 1.0, 3.5, Color(1.0, 0.75, 0.45))
	martin_lamp(_lock.point(TrainLock.DOOR_X, -1.6) + Vector3(0, 1.7, 0), 1.3, 4.5, Color(1.0, 0.78, 0.45))
	for part: String in PLAN_PARTS:
		_add_plan_part(part)

	hotspot("tube", "Vakuumröhre")
	hotspot("train", "Zug", "none")
	hotspot("train_door", "Offene Zugtür", "none")
	hotspot("carts", "Loren")
	hotspot("sign", "Leuchtschrift")
	hotspot("bunker_door", "Stahltür mit Warnraute")
	hotspot("hatch", "Ausgabeluke")
	hotspot("ledger", "Sprengstoffbuch", "none")
	hotspot("time_clock", "Stechuhr")
	hotspot("card_racks", "Kartenregale")
	hotspot("blast_plan", "Aushang „Sprengplan Stollen 7“", "none")
	hotspot("face", "Ortsbrust", "none")
	hotspot("section", "Längsschnitt", "none")
	hotspot("workshop_door", "Tür zur Werkstatt", "hip")
	hotspot("payroll_door", "Tür zum Lohnbüro", "hip")
	hotspot("board", "Tafel „Unfallfrei“", "none")
	hotspot("gate", "Werkstor", "hip")
	set_verbs({"train_door": "go", "workshop_door": "go", "payroll_door": "go", "gate": "go"})
	add_click_area(_node("big_gate"), "gate")
	for part in ["tool_counter", "tool_counter_zero"]:
		add_click_area(_node(part), "board")


## Durchsichtige Fläche auf dem Sprengplan, die sich hervorheben lässt
func _add_plan_part(part: String) -> void:
	var quad := QuadMesh.new()
	quad.size = PLAN_PARTS[part][1]
	var clear := StandardMaterial3D.new()
	clear.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	clear.albedo_color = Color.TRANSPARENT
	var node := MeshInstance3D.new()
	node.name = part
	node.mesh = quad
	node.material_override = clear
	node.position = PLAN_PARTS[part][0]
	_model.add_child(node)


func _link_hotspot(hs: Dictionary) -> void:
	super(hs)
	if hs["id"] in PLAN_PARTS:
		_plan_bodies.append((_things[hs["id"]]["body"] as StaticBody3D).get_rid())


func refresh() -> void:
	show_part("tool_counter", not Game.flag("board_zero"))
	show_part("tool_counter_zero", Game.flag("board_zero"))


func display_name(hs: Dictionary) -> String:
	return "Zählwerk" if hs["id"] == "board" and in_close_up() else super(hs)


func is_active(hid: String) -> bool:
	if in_close_up():
		return hid in PLAN_PARTS if _near == "blast_plan" else hid == _near
	return hid not in PLAN_PARTS and super(hid)


## Von weitem geht der Klick durch die Hälften des Plans hindurch auf den ganzen Aushang, in der Nahansicht durch dessen Rahmen
func hotspot_at(mouse: Vector2, through: Array[RID] = []) -> Variant:
	var plan: StaticBody3D = _things["blast_plan"]["body"]
	return super(mouse, through + ([plan.get_rid()] as Array[RID] if in_close_up() else _plan_bodies))


func ground(p: Vector2) -> float:
	return _lock.ground(p) if p.x < LOCK.x else 0.0


func place_player(from: String, pos = null) -> void:
	super(from, pos)
	if from == "train_cabin":
		camera.view(-28.0, -5.0, 5.5)      # über den Platz auf den ganzen Bau
		camera.snap()


func on_enter(from: String) -> void:
	if from == "train_cabin":
		Game.set_flag("abc_visits", int(Game.value("abc_visits", 0)) + 1)
	if not Game.flag("abc_seen"):
		Game.set_flag("abc_seen")
		await say("„ABC GmbH“. Eine Firma, mitten im Berg. Mit Stechuhr.")


## Nahansicht von Tafel, Sprengplan oder Sprengstoffbuch: Martin geht erst hin (beim Ansehen bliebe er sonst stehen)
func look_near(hid: String) -> void:
	if not in_close_up():
		var player: Martin3D = Game.main.player
		if not await player.walk_to(find_hotspot(hid)["walk"]):
			return
		await player.face(_things[hid]["center"])
	_near = hid
	enter_close_up(Transform3D(Basis.IDENTITY, VIEWS[hid][0]).looking_at(VIEWS[hid][1]))
	match hid:
		"board":
			if Game.flag("board_zero"):
				if not Game.flag("board_zero_seen"):
					Game.set_flag("board_zero_seen")
					await say("Unfallfrei seit null Tagen. Ehrlicher war die Tafel nie.")
			elif not Game.flag("accident_known"):
				await say("„Unfallfrei seit 4.012 Tagen.“ Elf Jahre. Respekt.")
			elif not Abc.rescued():
				await say("„Unfallfrei seit 4.012 Tagen.“ Seit elf Tagen liegen zwei Leute im Berg, und die Tafel zählt weiter.")
		"blast_plan":
			if not Game.flag("blast_plan_seen"):
				Game.set_flag("blast_plan_seen")
				await say("Der Sprengplan für Stollen 7. Jedes Bohrloch mit seiner Zündstufe.")


func look(hid: String) -> void:
	match hid:
		"tube":
			await say("Die Vakuumröhre. Auch hier dieselbe Bauart.")
		"train", "train_door":
			await say("Der Zug wartet.")
		"carts":
			await say("Feldbahnloren. Damit holen sie seit 1974 den Berg heraus, Schaufel für Schaufel.")
		"sign":
			await say("„ABC GmbH“. Meterhohe Buchstaben. Wofür sie stehen, steht nirgends.")
		"bunker_door":
			await say("Ein Sprengstofflager. Stahltür, Warnraute, zwei Schlösser.")
		"hatch":
			await say("Die Ausgabeluke. Zu. Hier wird Sprengstoff gegen Unterschrift ausgegeben.")
		"ledger":
			if in_close_up():
				await read_ledger()
			else:
				await say("Das Sprengstoffbuch, an einer Kette. Damit es niemand mitnimmt. Oder umschreibt.")
		"time_clock":
			if not Game.flag("accident_known"):
				await say("Eine Stechuhr. Hier zählt offenbar jede Minute.")
				return
			await say("Eine Stechuhr. Die Karten von Brenner und Mirko sind bis heute gestempelt.")
			if not Abc.rescued():
				await say("Jemand stempelt für die beiden. Seit elf Tagen.")
		"card_racks":
			await say("Stempelkarten, säuberlich nach Nummern.")
		"blast_plan":
			await look_near(hid)
		"face":
			await say("Die Ortsbrust von vorn. Die Löcher in der Mitte zünden zuerst, Stufe 1, dann nach außen bis Stufe 6.")
		"section":
			await say("Der Stollen von der Seite. Gebohrt wird nur waagerecht in die Ortsbrust. Die Firste bleibt unberührt.")
			if Game.flag("wires_seen"):
				await say("Aber in der Kammer hängen Drähte aus der Firste. Die stehen in keinem Plan.")
		"workshop_door":
			await say("„Werkstatt“.")
		"payroll_door":
			await say("„Lohnbüro“.")
		"board":
			if not in_close_up():
				await look_near(hid)
			elif Game.flag("board_zero"):
				await say("Null.")
			else:
				await say("4.012. Ein Zählwerk mit Klappziffern.")
				if Game.flag("accident_known"):
					await say("Offiziell war es ja kein Unfall, sondern ein Ereignis.")
		"gate":
			await say("Das Werkstor. Doppelt so hoch wie eine Tür, mit einer Schlupftür. Dahinter dröhnt es.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"train_door":
			Game.set_flag("station", "abc")
			if not Game.fast:
				await _lock.depart()
			await go("train_cabin")
		"train", "tube":
			await say("Einsteigen geht nur durch die Tür.")
		"carts":
			await say("Die bleiben, wo sie sind.")
		"sign":
			await say("Da komme ich ohne Leiter nicht hinauf.")
		"bunker_door":
			await say("Abgeschlossen. Zum Glück.")
		"hatch":
			await say("Die Luke ist zu. Da sitzt heute niemand.")
		"ledger":
			if in_close_up():
				await read_ledger()
			else:
				await look_near(hid)
		"blast_plan":
			await look_near(hid)
		"face", "section":
			await say("Den lasse ich hängen. Den brauchen die hier noch.")
		"board":
			if not in_close_up():
				await look_near(hid)
			elif Game.flag("board_zero"):
				await say("Die bleibt jetzt so.")
			else:
				await say("Die Ziffern zurückdrehen? Das ist nicht meine Aufgabe. Noch nicht.")
		"time_clock":
			await say("Ich arbeite hier nicht. Noch nicht.")
		"card_racks":
			await say("Fremde Stempelkarten fasse ich nicht an.")
		"workshop_door":
			await go("abc_workshop", hid)
		"payroll_door":
			await go("abc_payroll_office", hid)
		"gate":
			await go("abc_machine_hall", hid)
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["ledger", "detonator_wire"]:
			await look_near(hid)
			await check_wire()
		["blast_plan", "detonator_wire"], ["face", "detonator_wire"], ["section", "detonator_wire"]:
			if not in_close_up():
				await look_near("blast_plan")
			Game.set_flag("stage0_not_in_plan")
			await say("Stufe 0. Die kommt im ganzen Plan nicht vor. Die kleinste Stufe ist 1.")
		["time_clock", _]:
			await say("Die Stechuhr nimmt nur Stempelkarten.")
		_:
			await super(hid, item)


func read_ledger() -> void:
	await Game.note("Ausgabe Sprengmittel – Stollen 5, 6, 7\n\n04.08.  Gelatine-Donarit 25 kg  –  Kowalke\n04.08.  Zünder St. 1–6, 24 St.  –  Kowalke\n18.08.  Sprengschnur 50 m  –  Brenner\n…")
	await say("Ausgaben, Mengen, Unterschriften. Seitenweise.")
	if Game.has("detonator_wire"):
		await say("Wenn ich wüsste, wonach ich suche …")


## Zünderdraht mit Stufenschild im Buch nachschlagen: „6 Zünder Stufe 0, 412“
func check_wire() -> void:
	await say("Stufe 0, Los 2291. Mal sehen, wer so etwas geholt hat …")
	await Game.note("10.  Zünder St. 0, Los 2291, 6 St.  –  Unterschrift: „412“")
	Game.set_flag("ledger_412")
	await say("412. Der Novize von der Antenne. Sechs Wochen vor dem Einsturz holt er sechs Zünder, die in keinem Sprengplan stehen.")
	await say("Wer sie vor elf Tagen gezündet hat, steht hier nicht.")
	await say("Der Einsturz war kein Ereignis. Er war gesprengt.")
