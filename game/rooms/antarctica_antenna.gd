extends Room3D
## Antarktis: Fuß der großen Antenne (Teil 2, draußen, Martin im Kälteanzug). Die unteren drei Meter der
## Turmleiter fehlen: hier kommt die Malerleiter hin. Im Schnee liegt 412s Steigschutzläufer.
## Aufstieg: Bild dunkel, Martin kommt wieder herunter und berichtet die erste nicht erfüllte Bedingung:
## Läufer -> Feder (412s Läufer) -> Anzug abgebunden (Wind) -> Leiterheizung (Ebene x zugefroren) -> Medaille.

## Die Anlage ist dieselbe wie vor der Außenbeobachtung; was weiter weg ist, steckt im Himmelsbild (AntarcticSky).
## Maße wie in kyphi-assets/rooms3d/build/station.py und antarctica_antenna/scene.py.

const CR := preload("res://game/rooms/antarctica_control_room.gd")
## Mitte des Himmelsbilds, Spitze der großen Antenne
const EYE := Vector3(0, 1.6, 5.0)
const TIP := Vector3(0, 63, -8)

## Fuß der angelehnten Malerleiter; Blick beim Klettern: Höhe über dem Boden (m), Drehung, Neigung (Grad), Abstand (m)
const LADDER := Vector3(0, 0.04, -5.99)
const CLIMB_VIEW := [2.1, 26.0, -10.0, 5.2]
## so weit ist er auf der Leiter (Schritte), wenn das Bild nach dem Aufstieg wieder hell wird
const BACK_AT := 4.0

var _sky := AntarcticSky.new()


func _init() -> void:
	suit = true


func build() -> void:
	_sky.setup(self, EYE)
	AntarcticSky.fog(_model)
	_sky.beam(TIP)
	# über dem Weg und unter dem Turm; am Turm Blick hinauf
	camera_box = AABB(Vector3(-3.6, 0.35, -11.5), Vector3(7.2, 7.0, 27.6))
	camera.max_dist = 8.0
	camera.min_pitch = -38.0
	camera.view(0.0, -4.0, 4.5)
	camera.lifts = [[Rect2(-3.5, -11.0, 7.0, 8.5), 2.0, -12.0]]
	# Weg und Platte unter der Antenne, um den Schaft herum
	floor_poly = PackedVector2Array([
		Vector2(1.35, 16.0), Vector2(1.35, -4.7), Vector2(2.7, -6.3), Vector2(3.1, -8.0), Vector2(2.5, -9.8),
		Vector2(1.3, -10.8), Vector2(1.3, -7.4), Vector2(0.75, -5.5), Vector2(-0.75, -5.5), Vector2(-1.3, -7.4),
		Vector2(-1.3, -10.8), Vector2(-2.5, -9.8), Vector2(-3.1, -8.0), Vector2(-2.7, -6.3), Vector2(-1.35, -4.7),
		Vector2(-1.35, 16.0)])
	entries = {
		"": [Vector3(0, 0, 11.5), 180.0, ""],
		"antarctica_airlock": [Vector3(0, 0, 11.5), 180.0, ""],
	}
	walks = {"tower": Vector2(0, -5.4), "ladder": Vector2(0.3, -5.4), "station": Vector2(0, 15.9), "runner_broken": Vector2(1.3, -3.7)}
	# Mond von links hinten, grüner Schein von oben, rote Lampen am Weg
	martin_light(Vector3(-27, 142, 0), 0.75, Color(0.62, 0.79, 1.0))
	martin_light(Vector3(-75, 0, 0), 0.35, Color(0.35, 0.95, 0.6))
	martin_light(Vector3(-20, -20, 0), 0.18, Color(0.5, 0.65, 0.9))
	for z in [13.0, 6.0, -1.0]:
		martin_lamp(Vector3(-1.95, 0.4, z), 0.8, 3.0, Color(1.0, 0.15, 0.1))
		martin_lamp(Vector3(1.95, 0.4, z), 0.8, 3.0, Color(1.0, 0.15, 0.1))

	hotspot("tower", "Antenne")
	hotspot("ladder", "Malerleiter")
	hotspot("runner_broken", "Etwas im Schnee")
	hotspot("station", "Zurück zur Station", "none")
	add_parts("station", ["portal"])
	set_verbs({"station": "go", "ladder": "take"})


func refresh() -> void:
	show_thing("ladder", Game.flag("antenna_ladder"))
	show_thing("runner_broken", not Game.flag("took_runner_broken"))


func is_active(hid: String) -> bool:
	match hid:
		"runner_broken":
			return not Game.flag("took_runner_broken")
		"ladder":
			return Game.flag("antenna_ladder")
	return true


func display_name(hs: Dictionary) -> String:
	if hs["id"] == "tower" and Game.flag("antenna_ladder"):
		return "Antenne mit Malerleiter"
	return hs["name"]


func on_enter(_from: String) -> void:
	if not Game.flag("antenna_seen"):
		Game.set_flag("antenna_seen")
		await say("Brrr. Die Heizung im Anzug schafft gerade so den Unterschied zwischen kalt und tot.")
		await say("Da ist sie, die große Antenne. Und die unteren drei Meter der Leiter fehlen.")


func look(hid: String) -> void:
	match hid:
		"tower":
			if Game.flag("antenna_ladder"):
				await say("Die Malerleiter reicht genau bis zur ersten Sprosse der Turmleiter.")
			else:
				await say("Die Turmleiter fängt erst drei Meter über dem Schnee an. Abgebaut, damit keiner raufklettert.")
		"ladder":
			await say("Die Malerleiter reicht genau bis zur ersten Sprosse der Turmleiter.")
		"runner_broken":
			await say("Da liegt etwas Metallisches im Schnee.")
		"station":
			await say("Die Schleuse zurück in die Station.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"station":
			await go("antarctica_airlock")
		"runner_broken":
			await take("runner_broken")
			await say("Ein Steigschutzläufer. Er muss von oben heruntergefallen sein. Die Feder ist gebrochen.")
		"ladder":
			# wird auch in der Innenerde gebraucht (Wetterschleuse)
			await Game.main.flush_gesture(true)
			Game.set_flag("antenna_ladder", false)
			Game.add_item("ladder")
			refresh()
			await say("Die nehme ich wieder mit.")
		"tower":
			if not Game.flag("antenna_ladder"):
				await say("Ohne Leiter komme ich an die erste Sprosse nicht heran.")
			else:
				await climb()
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["tower", "ladder"]:
			await Game.main.flush_gesture()
			Game.remove_item("ladder")
			Game.set_flag("antenna_ladder")
			refresh()
			await say("Die gute alte Malerleiter. Passt genau.")
		["tower", "runner"], ["tower", "runner_broken"], ["ladder", "runner"], ["ladder", "runner_broken"]:
			await climb()
		_:
			await super(hid, item)


## Man sieht ihn die Malerleiter hinauf- und wieder herunterklettern, der Turm selbst bleibt im Dunkeln. Das Ergebnis berichtet Martin, wenn er wieder unten ist.
func climb() -> void:
	if Game.flag("medal_found"):
		await say("Da oben war ich schon. Den Rest übernimmt die Station.")
		return
	var lines: Array
	if not Game.has("runner") and not Game.has("runner_broken"):
		await say("Ohne Steigschutzläufer gehe ich da nicht rauf. Ich will auch heil wieder herunterkommen.")
		return
	var ladder := await _climb_ladder()
	await Game.main.ui.fade_out(0.8)
	await Game.wait(1.5)
	if not Game.has("runner"):
		lines = ["Der Läufer greift nicht. Bei jedem Schritt rutscht er durch.", "Die Feder … die ist gebrochen. Mit dem Ding klettere ich nicht weiter."]
	elif not Game.flag("suit_taped"):
		lines = ["Viel zu windig da oben. Der riesige Anzug ist wie ein Segel.", "Der Wind trägt mich einfach weg."]
	elif CR.first_frozen() > 0:
		lines = ["Ebene %d ist komplett zugefroren. Da komme ich so nicht durch." % CR.first_frozen(), "Und es stürmt da oben."]
	else:
		Game.set_flag("medal_found")
		Game.add_item("medal")
		lines = ["Ich war ganz oben. Da liegt wirklich 412.", "Die Medaille hatte er noch um den Hals. Ich habe sie mitgenommen.", "Ich sage Pjotr Bescheid. Jetzt kann man ihn holen."]
	await _climb_back(ladder)
	for l in lines:
		await say(l)


func _climb_ladder() -> LadderClimb:
	Game.main.pending_gesture = ""
	if Game.fast:
		return null
	var player: Martin3D = Game.main.player
	var ladder := LeanLadderClimb.new(LADDER)
	await player.walk_to(ladder.start(), false, true)
	await player.face(LADDER)
	camera.hold(LADDER + Vector3(0, CLIMB_VIEW[0], 0), CLIMB_VIEW[1], CLIMB_VIEW[2], CLIMB_VIEW[3])
	player.mount_ladder(ladder)
	await ladder.up()
	return ladder


func _climb_back(ladder: LadderClimb) -> void:
	if ladder == null:
		await Game.main.ui.fade_in(0.8)
		return
	ladder.jump(BACK_AT)
	Game.main.ui.fade_in(0.8)
	await ladder.down()
	Game.main.player.leave_ladder(ladder)
	camera.release()
