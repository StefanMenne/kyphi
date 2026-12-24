extends Room3D
## Antarktis: Kontrollraum (Teil 2). Pjotr neben seinem Kaffeeautomaten, in dem die Sicherung F7 steckt;
## der Sicherungskasten mit dem leeren Platz F7 (Torheizung der Schleuse); die Schalttafel der Leiterheizung
## der Antenne (6 Ebenen, je Aus/Low/High). Die richtige Einstellung zeigen die Windfahnen im Fernrohr:
## kein Wind = Aus, normaler Wind = Low, Sturm = High. Die Sicherung trägt genau die Last der richtigen
## Einstellung (Low = 1, High = 2); mehr, und sie fliegt raus und alle Schalter springen auf Aus.
## Maße wie in kyphi-assets/rooms3d/antarctica_control_room/scene.py.

const LEVELS := 6
const PJOTR := "res://assets/characters/pjotr3d/pjotr.glb"
const FLOORS: Array[String] = ["floor_1", "floor_2", "floor_3", "floor_4"]
## Mitte der Schalttafel an der rechten Wand
const PANEL := Vector3(3.4, 1.46, 3.15)
## Klappe des Automaten, offen (Grad)
const FLAP_OPEN := -100.0

var pjotr: Npc3D
var board: HeatingBoard


## Windstufen der Ebenen 1-6 (0 kein Wind, 1 normal, 2 Sturm); einmal je Spiel festgelegt.
static func wind() -> Array:
	if not Game.flags.has("wind_levels"):
		var w := []
		while true:
			w = []
			for i in LEVELS:
				w.append(randi() % 3)
			if 0 in w and 1 in w and 2 in w:
				break
		Game.set_flag("wind_levels", w)
	return Game.value("wind_levels")


static func heating() -> Array:
	return Game.value("heating", [0, 0, 0, 0, 0, 0])


static func budget() -> int:
	var b := 0
	for w in wind():
		b += int(w)
	return b


## Unterste Ebene (1-6), deren Heizung nicht zum Wind passt, sonst 0.
static func first_frozen() -> int:
	var w := wind()
	var h := heating()
	for i in LEVELS:
		if int(h[i]) != int(w[i]):
			return i + 1
	return 0


func build() -> void:
	camera_box = AABB(Vector3(-3.0, 0.25, 1.3), Vector3(6.0, 3.0, 5.6))
	camera.max_dist = 5.5
	camera.min_pitch = -14.0
	for i in 2:
		clear_from_inside("pillar_%d" % (i + 1))
	mirror_in_floor(FLOORS, 0.80)
	# frei zwischen Automat und Tischen links, Kabeln rechts, Pult und Drehstuhl hinten, Schränken vorn
	floor_poly = PackedVector2Array([
		Vector2(-2.0, 2.5), Vector2(-0.15, 2.5), Vector2(-0.15, 1.85), Vector2(-0.75, 1.85), Vector2(-0.75, 1.75),
		Vector2(0.0, 1.75), Vector2(0.0, 2.65), Vector2(1.9, 2.65), Vector2(2.35, 4.1), Vector2(2.9, 4.8), Vector2(2.9, 6.6),
		Vector2(-2.4, 6.6), Vector2(-2.4, 5.0), Vector2(-2.2, 4.7), Vector2(-2.2, 3.5), Vector2(-2.0, 3.4)])
	doors = {"door": -75.0}
	entries = {
		"": [Vector3(0.3, 0, 5.0), 180.0, ""],
		"antarctica_platform": [Vector3(1.4, 0, 5.2), -130.0, "door"],
	}
	walks = {"pjotr": Vector2(-0.7, 2.95), "coffee": Vector2(-1.75, 4.35), "monitors": Vector2(-0.4, 2.5),
		"heating_panel": Vector2(1.9, 3.1), "fuse_box": Vector2(2.3, 4.35), "door": Vector2(2.6, 6.0)}
	# kühles Neonlicht von oben, grüner Schein der Bildschirme, warme Lampen links
	martin_light(Vector3(-70, 15, 0), 0.5, Color(0.80, 0.93, 1.0))
	martin_lamp(Vector3(0, 1.8, 1.0), 1.5, 4.5, Color(0.30, 1.0, 0.66))
	martin_lamp(Vector3(-2.7, 1.5, 5.2), 1.3, 3.2, Color(1.0, 0.74, 0.42))
	pjotr = add_npc3d("pjotr", PJOTR, Vector3(-1.75, 0, 3.15), 40.0)
	var knobs: Array[Node3D] = []
	for i in LEVELS:
		knobs.append(_node("tool_knob_%d" % (i + 1)))
	board = HeatingBoard.new(knobs)
	board.position = PANEL
	board.rotation.y = -PI / 2.0
	add_child(board)

	hotspot("monitors", "Bildschirme")
	hotspot("coffee", "Kaffeeautomat")
	hotspot("pjotr", "Pjotr", "none")
	hotspot("heating_panel", "Schalttafel Leiterheizung", "none")
	hotspot("fuse_box", "Sicherungskasten")
	hotspot("door", "Tür zum Bahnsteig", "hip")
	set_verbs({"pjotr": "talk", "door": "go"})


func pj(text: String, voice := "") -> void:
	await Game.say("pjotr", text, voice)


func place_player(from: String, pos = null) -> void:
	super(from, pos)
	camera.view(12.0, 3.0, 4.2)
	camera.snap()


func on_enter(_from: String) -> void:
	if not Game.flag("control_room_seen"):
		Game.set_flag("control_room_seen")
		await pj("Besuch! Bei minus achtundsechzig kommt sonst nur der Postsack.")


func look(hid: String) -> void:
	match hid:
		"monitors":
			await say("Wetterdaten, Polarlicht, Antennenpegel. Alles grün, nur nicht der Pegel.")
		"coffee":
			if Game.flag("fuse_seen"):
				await say("Pjotrs Kaffeeautomat. Unter der Klappe steckt die Sicherung F7.")
			else:
				await say("Ein alter Kaffeeautomat. Der einzige Luxus hier unten. Er brummt verdächtig laut.")
		"pjotr":
			await say("Pjotr, der Techniker. Er hält seinen Kaffeebecher fest, als hinge sein Leben daran.")
		"heating_panel":
			await say("Leiterheizung Antenne, Ebene 1 bis 6. Je ein Schalter: Aus, Low, High.")
		"fuse_box":
			if Game.flag("gate_fuse_in"):
				await say("Der Sicherungskasten. F7, Torheizung Schleuse, ist wieder drin.")
			else:
				await say("Der Sicherungskasten. Ein Platz ist leer: F7, Torheizung Schleuse.")
		"door":
			await say("Die Tür zum Bahnsteig.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"door":
			await go("antarctica_platform", "door")
		"pjotr":
			pjotr.turn_to(Game.main.player.position)
			await talk()
			pjotr.turn_back()
		"coffee":
			await coffee()
		"heating_panel":
			await heating_panel()
		"fuse_box":
			if Game.flag("gate_fuse_in"):
				await refuse("Alles drin. Mehr Sicherungen hat der Kasten nicht.")
			else:
				await refuse("Ohne Ersatzsicherung kann ich da nichts machen.")
		"monitors":
			await refuse("Ich drücke hier besser auf nichts.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["coffee", "caliper"]:
			await measure_fuse()
		["fuse_box", "fuse"]:
			await Game.main.flush_gesture()
			Game.remove_item("fuse")
			Game.set_flag("gate_fuse_in")
			refresh()
			await say("Passt. 10 mal 38. Die Torheizung hat wieder Strom.")
			await pj("Na sieh mal an. Und mein Kaffee läuft auch noch.")
		["coffee", "fuse"]:
			await refuse("Pjotrs Automat hat schon eine. Leider meine.")
		["pjotr", _]:
			await pj("Danke, ich hab alles, was ich brauche. Kaffee.")
		_:
			await super(hid, item)


# Pjotr

func talk() -> void:
	if not Game.flag("pjotr_met"):
		Game.set_flag("pjotr_met")
		await pj("Pjotr. Technik, Heizung, Kaffee. Das Letzte ist das Wichtigste.")
	while true:
		var opts := ["Was ist mit der Antenne?", "Die Torheizung in der Schleuse geht nicht.",
			"Würden Sie für mich bürgen?", "Bis später."]
		var i := await Game.choose(opts)
		await say(opts[i])
		match i:
			0:
				await pj("Seit dem Unfall ist die Leiterheizung aus. Die Leiter ist ein einziger Eiszapfen.")
				await pj("412 liegt noch oben. Bei dem Wetter holt den keiner runter. Erst wenn die Heizung wieder läuft.")
				await say("Und warum läuft sie nicht?")
				await pj("Weil keiner weiß, wie man sie einstellt. Zu viel auf einmal, und die Sicherung fliegt raus.")
				await pj("Wie viel Heizung eine Ebene braucht, hängt vom Wind ab. Den sieht man nur von oben, im Fernrohr.")
			1:
				await pj("Sicherung F7 fehlt. Keine Ahnung, wo die hin ist.")
				await say("Keine Ahnung. Aha.")
			2:
				if Game.flag("pjotr_bail"):
					await pj("Hab ich doch schon gesagt: klar!")
				else:
					Game.set_flag("pjotr_bail")
					await pj("Klar bürge ich! Wofür auch immer.")
			_:
				await pj("Mach die Tür zu, wenn du gehst. Wegen der Wärme.")
				return


# Kaffeeautomat und Sicherung

func refresh() -> void:
	show_part("tool_fuse_f7", Game.flag("gate_fuse_in"))
	board.show_levels(heating())


## Wartungsklappe des Automaten auf- oder zuklappen; dahinter steckt die Sicherung
func open_flap(on: bool) -> void:
	for flap in _with_mirror("tool_coffee_flap"):
		var deg := deg_to_rad(FLAP_OPEN if on else 0.0)
		if Game.fast:
			flap.rotation.z = deg
		else:
			create_tween().set_trans(Tween.TRANS_SINE).tween_property(flap, "rotation:z", deg, 0.6)


func coffee() -> void:
	await Game.main.flush_gesture()
	open_flap(true)
	if not Game.flag("fuse_seen"):
		Game.set_flag("fuse_seen")
		await say("Hinter der Wartungsklappe … eine Sicherung. Beschriftet: F7.")
		await say("Das ist die Sicherung der Torheizung!")
	await say("Dann nehme ich die mal.")
	await pj("Finger weg! Ohne die läuft der Automat nicht. Und ohne Kaffee laufe ich nicht.")
	await narrate("[Pjotr steckt die Sicherung zurück und klappt den Automaten zu.]")
	open_flap(false)


func measure_fuse() -> void:
	await Game.main.flush_gesture()
	open_flap(true)
	if not Game.flag("fuse_seen"):
		Game.set_flag("fuse_seen")
		await say("Hinter der Wartungsklappe steckt eine Sicherung. F7, die von der Torheizung.")
	Game.set_flag("fuse_measured")
	await pj("Messen darfst du. Mitnehmen nicht.")
	await say("10 Millimeter Durchmesser, 38 lang. Das merke ich mir.")
	open_flap(false)


# Schalttafel der Leiterheizung

func heating_panel() -> void:
	await Game.main.flush_gesture()
	if Game.fast:
		return
	var close_up := HeatingCloseUp.new(board, heating(), set_heating)
	Game.main.player.hide()
	add_child(close_up)
	await close_up.closed
	close_up.queue_free()
	camera.make_current()
	Game.main.player.show()


## Stellt die Heizung ein (vom Schaltfeld und im Test); false, wenn die Sicherung rausfliegt.
func set_heating(h: Array) -> bool:
	var total := 0
	for s in h:
		total += int(s)
	if total > budget():
		Game.set_flag("heating", [0, 0, 0, 0, 0, 0])
		return false
	Game.set_flag("heating", h.duplicate())
	return true
