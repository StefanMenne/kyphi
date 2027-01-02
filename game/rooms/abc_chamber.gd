extends Room3D
## ABC GmbH: Kammer in Stollen 7 (concept/abc_gmbh.md, „Kammer in Stollen 7“), 58 m unter der Halle. Hinten von links die
## Dahlbusch-Bombe unter dem Bohrloch, Versorgungsrohr mit Grubentelefon, Lager mit Brenner auf seiner Kiste, Kanthölzer,
## Tropfstelle mit Eimer und der Bohrwagen mit Handpumpe und Wartungsklappe (Nahansicht), rechts der Bogen des Ausbaus auf
## dem Bohrarm, darunter Mirkos Bein, darüber die Zünderdrähte; an beiden Enden der Bruch. Vorn ist der Weg frei. Maße wie in
## kyphi-assets/rooms3d/abc_chamber/scene.py.
##
## Heben: Jeder Hub der Handpumpe dreht Bohrarm (tool_boom) und Träger (tool_beam) eine Stufe weiter um ihre Gelenke
## (lift_level); unterbaut wird mit je einem Kantholz (cribbed). Zweimal heben ohne zu unterbauen lässt Martin
## nicht zu. Nach der ersten Stufe ist das Bein locker, aber der Stiefel passt noch nicht unter dem Träger durch; nach der
## zweiten und dem zweiten Kantholz schiebt Mirko sich selbst heraus (mirko_free).

const BRENNER := "res://assets/characters/brenner3d/brenner.glb"
const MIRKO := "res://assets/characters/mirko3d/mirko.glb"
const DRIP_SOUND := preload("res://assets/sounds/water_drip.ogg")
const PUMP_SOUND := preload("res://assets/sounds/hand_pump.ogg")
const LIFT_SOUND := preload("res://assets/sounds/steel_groan.ogg")
const HOIST_SOUND := preload("res://assets/sounds/capsule_hoist.ogg")
const FLOOR: PackedVector2Array = [Vector2(-5.5, 3.5), Vector2(-4.3, 3.5), Vector2(-4.3, 1.75), Vector2(-3.55, 1.75), Vector2(-3.55, 3.7),
	Vector2(-1.4, 3.7), Vector2(-1.4, 1.75), Vector2(0.05, 1.75), Vector2(0.05, 3.4), Vector2(3.6, 3.4), Vector2(3.9, 4.65),
	Vector2(5.6, 4.65), Vector2(5.5, 7.6), Vector2(-5.5, 7.6)]
const WAGON := AABB(Vector3(0.4, 0.0, 1.3), Vector3(2.95, 2.1, 1.55))
## Drehung je Stufe (Grad), gerechnet in scene.py (lifts)
const BEAM_STEP := 2.78
const BOOM_STEP := 1.476
const STEPS := 2
const LEVER_DOWN := 0.75             # rad
const STROKES := 3
const PUMP_TIME := 4.5               # s
const BRENNER_AT := Vector3(-2.71, 0, 2.92)
const MIRKO_AT := Vector3(5.03, 0, 3.66)
## Haltung „Trapped“ (kyphi-3d/mirko/rig_mirko.py): so viel höher liegt sie auf, und so weit (m) rückt jeder Schub
const MIRKO_LIFT := 0.04
const MIRKO_PUSH := 0.20
const MIRKO_PUSHES := 3
## Drehung der eingebauten Kanthölzer: fast gleichlaufend mit dem Bein, sonst schneidet ihre Ecke hinein
const CRIB_YAW: Array[float] = [-2.0, 3.0]
## nach der Befreiung: beim Lager
const MIRKO_FREE_AT := Vector3(-1.95, 0, 2.62)
const RESCUE_VIEW := [Vector3(4.6, 1.15, 6.4), Vector3(4.85, 0.45, 3.7)]
const PANEL_VIEW := [Vector3(1.10, 1.06, 3.80), Vector3(1.10, 1.03, 2.80)]      # Kamera, Blickpunkt
const PANEL_PARTS: Array[String] = ["tank", "hose", "couplings"]
const DRIP_FROM := Vector3(-0.95, 4.35, 2.55)
const DRIP_TO := 0.17
const DRIP_EVERY := 2.6              # s
## Einfahrt aus Martins Sicht: aus dem Bohrloch in der Firste herunter
const ARRIVE_FROM := Vector3(-4.95, 4.75, 2.75)
const ARRIVE_LOOK := Vector3(2.5, 2.7, 4.4)
const ARRIVE_EYES := 2.05
const ARRIVE_TIME := 7.0
const LAMPS: Array[Vector3] = [Vector3(-3.45, 3.65, 3.2), Vector3(0.75, 3.75, 5.2), Vector3(3.40, 0.80, 2.58), Vector3(2.85, 2.14, 2.55)]
const HAZE := Color(0.15, 0.14, 0.125)
const HAZE_DENSITY := 0.022

var brenner: Npc3D
var mirko: Npc3D
var _sound := AudioStreamPlayer.new()
var _drop := MeshInstance3D.new()
var _drip_in := 1.0


func build() -> void:
	camera_box = AABB(Vector3(-5.9, 0.3, 0.8), Vector3(11.8, 3.8, 7.3))
	camera.solids = [WAGON]
	# Gewölbe vorn und hinten
	camera.slopes = [Plane(Vector3(0, 0.678, 0.735), 7.64), Plane(Vector3(0, 0.678, -0.735), 1.32)]
	camera.max_dist = 6.0
	camera.min_pitch = -25.0
	camera.view(22.0, 8.0, 3.4)
	floor_poly = FLOOR
	entries = {
		"": [Vector3(-3.0, 0, 5.2), 60.0, ""],
		"abc_machine_hall": [Vector3(-4.4, 0, 4.1), 70.0, ""],
	}
	fixed_walks = ["pump"]      # die Hände liegen am Hebel
	walks = {"rubble_left": Vector2(-5.5, 5.0), "bomb": Vector2(-4.6, 3.6), "pipe": Vector2(-4.3, 1.75), "phone": Vector2(-3.6, 1.85),
		"brenner": Vector2(-2.2, 3.9), "timbers": Vector2(-0.35, 1.75), "drip": Vector2(-0.7, 3.5), "bucket_water": Vector2(-0.95, 3.4),
		"pump": Vector2(-0.10, 2.75), "wagon": Vector2(2.2, 3.5), "rig_panel": Vector2(1.1, 3.5), "tank": Vector2(1.1, 3.5), "hose": Vector2(1.1, 3.5),
		"couplings": Vector2(1.1, 3.5), "boom": Vector2(3.7, 3.6), "mirko": Vector2(4.3, 4.65), "beam": Vector2(5.5, 4.65), "wires": Vector2(5.0, 4.95),
		"rubble_right": Vector2(5.5, 6.3)}
	mirror_in_floor(["puddles"], 0.62, ["floor_left", "floor_mid", "floor_right", "rails", "gravel"])
	martin_light(Vector3(-35, 70, 0), 0.45, Color(1.0, 0.86, 0.66))
	martin_light(Vector3(-50, -60, 0), 0.3, Color(0.75, 0.85, 1.0))
	martin_lamp(Vector3(-2.2, 0.9, 1.9), 1.1, 3.2, Color(1.0, 0.62, 0.32))
	martin_lamp(Vector3(3.6, 1.3, 3.4), 1.0, 3.6, Color(1.0, 0.9, 0.74))
	add_haze(HAZE, HAZE_DENSITY, LAMPS, 1.3)
	brenner = add_npc3d("brenner", BRENNER, BRENNER_AT, 35.0)
	brenner.set_sitting(true)
	mirko = add_npc3d("mirko", MIRKO, MIRKO_AT, 90.0)
	mirko.set_resting("Sit_Ground_Idle")
	add_child(_sound)
	_add_drop()
	hotspot("rubble_left", "Bruch")
	hotspot("bomb", "Dahlbusch-Bombe")
	hotspot("drip", "Tropfstelle")
	hotspot("bucket_water", "Eimer", "heavy")
	hotspot("pipe", "Versorgungsrohr")
	hotspot("phone", "Grubentelefon")
	hotspot("brenner", "Brenner", "none")
	hotspot("timbers", "Kanthölzer", "heavy")
	hotspot("wires", "Drähte in der Firste", "high")
	hotspot("wagon", "Bohrwagen")
	hotspot("rig_panel", "Wartungsklappe")
	hotspot("tank", "Hydrauliktank", "none")
	hotspot("hose", "Gerissener Schlauch", "none")
	hotspot("couplings", "Steckkupplungen", "none")
	hotspot("pump", "Handpumpe")
	hotspot("mirko", "Mirko", "none")
	hotspot("boom", "Bohrarm")
	hotspot("beam", "Stahlträger")
	hotspot("rubble_right", "Bruch")
	set_verbs({"brenner": "talk", "mirko": "talk", "phone": "talk", "bucket_water": "take", "timbers": "take", "bomb": "go", "rig_panel": "go"})
	add_parts("timbers", ["tool_timber_1", "tool_timber_2"])
	add_parts("wires", ["tool_wire"])
	add_parts("rig_panel", ["rig_door"])
	add_parts("pump", ["tool_pump_lever"])
	add_parts("rig_panel", PANEL_PARTS)


func level() -> int:
	return int(Game.value("lift_level", 0))


func cribbed() -> int:
	return int(Game.value("cribbed", 0))


func refresh() -> void:
	var n := int(Game.value("timbers_taken", 0))
	for i in STEPS:
		show_part("tool_timber_%d" % (i + 1), i < STEPS - n)
		show_part("tool_crib_%d" % (i + 1), i < cribbed())
		for node in _with_mirror("tool_crib_%d" % (i + 1)):
			node.rotation.y = deg_to_rad(CRIB_YAW[i])
	for part in ["tool_timber_3", "tool_crib_3"]:      # im Modell noch da, gebraucht werden nur zwei
		show_part(part, false)
	show_thing("bucket_water", not Game.flag("took_bucket_water"))
	show_part("tool_wire", not Game.flag("took_detonator_wire"))
	show_part("tool_hose", not Game.flag("hose_replaced"))
	show_part("tool_hose_new", Game.flag("hose_replaced"))
	var filled := int(Game.flag("tank_glycol")) + int(Game.flag("tank_water"))
	show_part("tool_level_half", filled == 1)
	show_part("tool_level_full", filled == 2)
	_pose(level())
	for npc: Npc3D in [brenner, mirko]:
		npc.visible = not Abc.rescued()
	mirko.set_holding(true)      # Animation „Trapped“: das verletzte Bein gestreckt, Hände und Füße auf dem Boden
	if Game.flag("mirko_free"):
		mirko.place(MIRKO_FREE_AT, 12.0)
		_things["mirko"]["center"] = MIRKO_FREE_AT + Vector3(0, 0.7, 0)
		find_hotspot("mirko")["walk"] = Vector3(-1.7, 0, 3.9)
	else:
		mirko.place(MIRKO_AT, 90.0)
		_things["mirko"]["center"] = MIRKO_AT + Vector3(0, 0.7, 0)
	mirko.position.y = MIRKO_LIFT


## Bohrarm und Träger in Stufe k (auch Zwischenwerte beim Anheben)
func _pose(k: float) -> void:
	for node in _with_mirror("tool_boom"):
		node.rotation.z = deg_to_rad(BOOM_STEP * k)
	for node in _with_mirror("tool_beam"):
		node.rotation.x = deg_to_rad(-BEAM_STEP * k)


func _add_drop() -> void:
	var ball := SphereMesh.new()
	ball.radius = 0.008
	ball.height = 0.03
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.75, 0.8, 0.82)
	ball.material = m
	_drop.mesh = ball
	_drop.hide()
	add_child(_drop)
	var sound := AudioStreamPlayer3D.new()
	sound.name = "sound"
	sound.stream = DRIP_SOUND
	sound.volume_db = -8.0
	sound.unit_size = 3.0
	_drop.add_child(sound)


func _process(dt: float) -> void:
	super(dt)
	_drip_in -= dt
	if _drip_in > 0.0:
		return
	_drip_in = DRIP_EVERY * randf_range(0.8, 1.2)
	var end := 0.0 if Game.flag("took_bucket_water") else DRIP_TO
	_drop.position = DRIP_FROM
	_drop.show()
	var t := create_tween()
	t.tween_property(_drop, "position:y", end, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(_drop.hide)
	t.tween_callback((_drop.get_node("sound") as AudioStreamPlayer3D).play)


func display_name(hs: Dictionary) -> String:
	if hs["id"] == "hose" and Game.flag("hose_replaced"):
		return "Neuer Schlauch"
	return hs["name"]


func is_active(hid: String) -> bool:
	if in_close_up():
		return hid in PANEL_PARTS
	match hid:
		"brenner":
			return brenner.visible
		"mirko":
			return mirko.visible
		"bucket_water":
			return not Game.flag("took_bucket_water")
	return hid not in PANEL_PARTS


## Ankunft: die Bombe kommt aus der Firste herunter. Beginnt schwarz, endet sichtbar neben der Bombe.
func arrive() -> void:
	if not Game.fast:
		Game.main.player.hide()
		show_thing("bomb", false)
		_sound.stream = HOIST_SOUND
		_sound.volume_db = 0.0
		_sound.play()
		await BombRide.play(self, ARRIVE_FROM, ARRIVE_LOOK, ARRIVE_EYES, ARRIVE_TIME, false)
		show_thing("bomb", true)
	Game.main.player.show()
	await Game.main.ui.fade_in(0.5)


func on_enter(from: String) -> void:
	if from == "abc_machine_hall" and not Game.flag("chamber_seen"):
		Game.set_flag("chamber_seen")
		await Game.say("brenner", "Mensch. Da ist einer. Mirko, da ist wirklich einer!")
		await Game.say("mirko", "Hat er Bier dabei?")
		await say("Einen Schlauch. Und Glykol.")
		await Game.say("brenner", "Das ist besser als Bier. Fast.")


func look(hid: String) -> void:
	match hid:
		"rubble_left", "rubble_right":
			await say("Der Bruch. Tonnen von Gestein. Dahinter geht Stollen 7 weiter, irgendwohin.")
		"bomb":
			await say("Die Dahlbusch-Bombe. Mein Rückweg.")
		"drip":
			await say("Von der Firste tropft Wasser. Seit elf Tagen, schätze ich.")
		"bucket_water":
			await say("Ein Eimer unter der Tropfstelle, halb voll mit klarem Wasser.")
		"pipe":
			await say("Das Rohr der Versorgungsbohrung. Darüber kommen Wasser und Essen. Und Materialscheine.")
		"phone":
			await say("Das Grubentelefon. Am anderen Ende sitzt Kowalke.")
		"timbers":
			match STEPS - int(Game.value("timbers_taken", 0)):
				2:
					await say("Zwei Kanthölzer. Damit kann ich den Träger abstützen.")
				1:
					await say("Das letzte Kantholz.")
				_:
					await say("Alle Kanthölzer sind verbaut.")
		"wires":
			Game.set_flag("wires_seen")
			await say("Dünne Drähte, gelb und rot, aus kurzen Bohrlöchern in der Firste. Jeder mit einem kleinen Stufenschild.")
			await say("Zünderdrähte. Über dem Bruch.")
		"wagon":
			await say("Ein Bohrwagen. Flach gebaut, damit er unter jede Firste passt.")
		"rig_panel":
			await open_panel()
		"tank":
			if Game.flag("tank_full"):
				await say("Das Schauglas ist voll. Wasser und Glykol, wie es sich gehört.")
			elif Game.flag("tank_glycol"):
				await say("Halb voll, nur Glykol. HFC ist zur Hälfte Wasser.")
			elif Game.flag("tank_water"):
				await say("Halb voll, nur Wasser. Ohne Glykol ist das keine HFC.")
			else:
				await say("Der Hydrauliktank. Das Schauglas ist leer.")
		"hose", "couplings":
			if Game.flag("hose_replaced"):
				await say("Der neue Schlauch sitzt. Die Kupplungen sind eingerastet.")
			else:
				await say("Der Schlauch ist geplatzt, zwischen zwei Steckkupplungen aus Messing.")
		"pump":
			await say("Die Handpumpe der Hydraulik. Für den Notbetrieb, mit langem Hebel.")
		"boom":
			await say("Der Bohrarm. Darauf liegt der Stahlträger.")
		"beam":
			if Game.flag("mirko_free"):
				await say("Der Träger liegt jetzt auf zwei Kanthölzern. Darunter ist niemand mehr.")
			else:
				await say("Ein Stahlträger aus dem Ausbau. Ein Ende im Bruch, das andere auf dem Bohrarm. Darunter Mirkos Bein.")
				if level() > cribbed():
					await say("Ein Stück gehoben. Jetzt muss Holz drunter.")
				elif level() > 0:
					await say("Gehoben und unterbaut. Es geht voran.")
		"brenner":
			await say("Brenner, der Betriebsleiter. Den rechten Arm in der Schlinge. Er sieht aus, als hätte er elf Tage nicht geschlafen.")
		"mirko":
			if Game.flag("mirko_free"):
				await say("Mirko. Frei, aber das Bein ist hin.")
			else:
				await say("Mirko, der Hauer. Sein Unterschenkel steckt unter dem Träger.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"bomb":
			await ride_up()
		"bucket_water":
			await take("bucket_water", "Tropfwasser. Klar und kalt.")
		"timbers":
			await take_timber()
		"rig_panel":
			await open_panel()
		"wagon":
			await say("Fahren kann der nirgendwohin. Vorn Bruch, hinten Bruch.")
		"hose", "couplings":
			if Game.flag("hose_replaced"):
				await say("Der sitzt.")
			else:
				await say("Ohne neuen Schlauch nützt es nichts, den alten abzuziehen.")
		"tank":
			await say("Da muss etwas hinein. Mit den Händen geht das schlecht.")
		"pump":
			await pump()
		"wires":
			await take_wire()
		"brenner":
			await talk_brenner()
		"mirko":
			await talk_mirko()
		"phone":
			await Game.main.flush_gesture()
			await say("Kowalke? Ich bin unten. Beide leben.")
			await Game.say("kowalke", "Gott sei Dank. Rufen Sie, wenn ich ziehen soll.")
		"beam", "boom":
			await say("Mit bloßen Händen? Der wiegt eine halbe Tonne.")
		"drip", "pipe", "rubble_left", "rubble_right":
			await say("Das bringt mir nichts.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["beam", "timber"]:
			await crib()
		["rig_panel", _]:
			await open_panel()
			await _use_on_panel("hose" if item == "hydraulic_hose" else "tank", item)
		["tank", _], ["hose", _], ["couplings", _]:
			await _use_on_panel(hid, item)
		["drip", "bucket_water"]:
			await say("Der ist voll genug.")
		["brenner", "hydraulic_hose"]:
			await Game.say("brenner", "Mit einem Arm kriege ich die Kupplungen nicht zusammen. Die Klappe ist am Bohrwagen. Machen Sie das.")
		["brenner", "glycol_canister"]:
			await Game.say("brenner", "Glykol, sehr gut. Sie wissen, dass HFC zur Hälfte aus Wasser besteht?")
		["brenner", "detonator_wire"]:
			await Game.say("brenner", "Stufe 0 ist ein Momentzünder. So etwas benutzt bei uns keiner.")
		["brenner", "timber"], ["mirko", "timber"]:
			await say("Das Holz gehört unter den Träger.")
		["mirko", "bucket_water"]:
			await Game.say("mirko", "Danke. Aber Wasser hatten wir elf Tage lang. Mach lieber den Bohrwagen damit satt.")
		_:
			await super(hid, item)


func take_timber() -> void:
	var n := int(Game.value("timbers_taken", 0))
	if n >= STEPS:
		await say("Es sind keine mehr da.")
		return
	if Game.has("timber"):
		await say("Eins nach dem anderen. Erst baue ich das hier ein.")
		return
	Game.set_flag("timbers_taken", n + 1)
	await take("timber", "Ein Kantholz.")


func take_wire() -> void:
	if Game.flag("took_detonator_wire"):
		await say("Einen habe ich. Die anderen lasse ich hängen.")
		return
	Game.set_flag("wires_seen")
	await take("detonator_wire")
	await say("Ein Zünderdraht mit Stufenschild. Stufe 0, Los 2291.")
	await Game.say("brenner", "In der Firste hat keiner was zu bohren. Wer hat da gebohrt?")
	await say("Das wüsste ich auch gern.")


func pump() -> void:
	if not Game.flag("hose_replaced"):
		await say("Mit dem gerissenen Schlauch? Dann pumpe ich alles auf die Sohle.")
		return
	if not Game.flag("tank_full"):
		await say("Die Pumpe zieht Luft. Der Tank ist nicht voll.")
		return
	if Game.flag("mirko_free"):
		await say("Mirko ist frei. Das Heben ist vorbei.")
		return
	if cribbed() >= STEPS:      # Spielstand aus der Zeit mit drei Kanthölzern
		await free_mirko()
		return
	if level() > cribbed():
		await say("Wenn der Schlauch noch einmal reißt, liegt alles wieder auf seinem Bein. Erst unterbauen.")
		return
	await Game.main.flush_gesture()
	var from := level()
	Game.set_flag("lift_level", from + 1)
	await _pump_up(from)
	await narrate("[Martin pumpt. Der Bohrarm ächzt und hebt sich, und mit ihm der Träger.]")
	if from == 0:
		await Game.say("mirko", "Aah! Er bewegt sich!")
		await Game.say("brenner", "Einen Zoll heben, einen Zoll unterbauen. Holz drunter, schnell!")
	else:
		await say("Noch ein Stück. Jetzt wieder Holz drunter.")


## Martin pumpt am Hebel, dabei hebt sich der Arm von Stufe from um eine
func _pump_up(from: int) -> void:
	if Game.fast:
		_pose(from + 1)
		return
	var lever := _node("tool_pump_lever")
	_sound.stream = PUMP_SOUND
	_sound.volume_db = -2.0
	_sound.play()
	Game.main.player.act("Rope_Pull", PUMP_TIME)
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	for i in STROKES:
		t.tween_property(lever, "rotation:z", LEVER_DOWN, PUMP_TIME / STROKES * 0.55)
		t.tween_property(lever, "rotation:z", 0.0, PUMP_TIME / STROKES * 0.45)
	var lift := create_tween()
	lift.tween_method(_pose, float(from), float(from + 1), PUMP_TIME * 0.9).set_trans(Tween.TRANS_SINE).set_delay(PUMP_TIME * 0.1)
	await t.finished
	_sound.stream = LIFT_SOUND
	_sound.play()


## Nahansicht der Wartungsklappe: Martin geht erst hin
func open_panel() -> void:
	if in_close_up():
		return
	var player: Martin3D = Game.main.player
	if not await player.walk_to(find_hotspot("rig_panel")["walk"]):
		return
	await player.face(_things["rig_panel"]["center"])
	enter_close_up(Transform3D(Basis.IDENTITY, PANEL_VIEW[0]).looking_at(PANEL_VIEW[1]))
	if not Game.flag("rig_panel_seen"):
		Game.set_flag("rig_panel_seen")
		await say("Der Tank ist leer, der Schlauch zerfetzt. Alles, was drin war, liegt als Pfütze auf der Sohle.")


func leave_close_up() -> void:
	super()


func _use_on_panel(hid: String, item: String) -> void:
	match item:
		"hydraulic_hose":
			if hid in ["hose", "couplings"]:
				await Game.main.flush_gesture()
				Game.remove_item("hydraulic_hose")
				Game.set_flag("hose_replaced")
				refresh()
				await say("Alten Schlauch ab, neuen auf. Klick, klick. Ohne Werkzeug.")
				return
		"glycol_canister":
			if hid == "tank":
				await _fill("tank_glycol", "glycol_canister", "Der ganze Kanister. Das Schauglas steht bei der Hälfte.")
				return
		"bucket_water":
			if hid == "tank":
				await _fill("tank_water", "bucket_water", "Tropfwasser hinterher. Das Schauglas steigt.")
				return
		"cup_water", "cup_salt_water":
			if hid == "tank":
				await say("Ein Becher. Damit stehe ich morgen noch hier.")
				return
	await super.use_item(hid, item)


func _fill(flag: String, item: String, line: String) -> void:
	if Game.flag(flag):
		await say("Davon ist schon genug drin.")
		return
	await Game.main.flush_gesture()
	Game.remove_item(item)
	Game.set_flag(flag)
	if Game.flag("tank_glycol") and Game.flag("tank_water"):
		Game.set_flag("tank_full")
	refresh()
	await say(line)
	if Game.flag("tank_full"):
		await say("Voll. Halb Glykol, halb Wasser. HFC, wie im Lehrbuch.")


func crib() -> void:
	if Game.flag("mirko_free"):
		await say("Der liegt sicher.")
		return
	if level() <= cribbed():
		await say("Da ist kein Platz. Erst muss der Träger ein Stück hoch.")
		return
	await Game.main.flush_gesture()
	Game.remove_item("timber")
	Game.set_flag("cribbed", cribbed() + 1)
	refresh()
	if cribbed() < STEPS:
		await narrate("[Martin schiebt das Kantholz neben Mirkos Bein unter den Träger.]")
		await say("Unterbaut. Hält.")
		await Game.say("mirko", "Das Bein ist locker! Aber mit dem Stiefel komme ich noch nicht unter dem Träger durch.")
		await Game.say("brenner", "Dann pumpen Sie noch einmal. Ein Stück fehlt noch.")
		return
	await narrate("[Martin schiebt das zweite Kantholz auf das erste. Der Träger liegt auf.]")
	await free_mirko()


## Mirko schiebt sich rückwärts unter dem Träger heraus, danach sitzt er beim Lager
func free_mirko() -> void:
	if not Game.fast:
		enter_close_up(Transform3D(Basis.IDENTITY, RESCUE_VIEW[0]).looking_at(RESCUE_VIEW[1]))
		_back.hide()      # Szene, kein Zurück
	await Game.say("brenner", "Der Träger hält. Mirko, du musst dich selbst herausschieben. Auf drei! Eins, zwei …")
	if not Game.fast:
		mirko.scoot(MIRKO_PUSHES, MIRKO_PUSH)
	await Game.say("mirko", "Drei! Aaah!")
	while mirko.scooting:
		await get_tree().process_frame
	await Game.wait(0.5)
	await Game.main.ui.fade_out(0.5)
	if in_close_up():
		leave_close_up()
	Game.set_flag("mirko_free")
	refresh()
	Game.main.player.position = Vector3(-0.3, 0, 3.9)
	Game.main.player.face(MIRKO_FREE_AT, true)
	camera.view(8.0, 8.0, 3.2)
	camera.snap()
	await Game.wait(0.6)
	await Game.main.ui.fade_in(0.5)
	await Game.say("mirko", "Draußen. Ich bin draußen! Chef, ich bin draußen!")
	await Game.say("brenner", "Ja. Ja, das bist du.")
	await Game.say("brenner", "Kessler. Ich weiß nicht, wer Sie sind. Aber jetzt fahren wir hier raus. Mirko zuerst.")


func ride_up() -> void:
	if not Game.flag("mirko_free"):
		await say("Ohne Mirko fahre ich nicht.")
		return
	if Abc.rescued():
		await go("abc_machine_hall")
		return
	# Zurück kommt er nicht mehr, und in der Anhörung (Area 52) braucht er den Draht.
	if not Game.flag("took_detonator_wire"):
		await say("Moment. Die Drähte in der Firste. Einen nehme ich mit, bevor hier wieder jemand aufräumt.")
		return
	await Game.main.flush_gesture()
	await narrate("[Erst fährt Mirko aus, dann Martin. Brenner kommt zuletzt, wie es sich für den Betriebsleiter gehört.]")
	await Game.main.ui.fade_out(0.5)
	if not Game.fast:
		_sound.stream = HOIST_SOUND
		_sound.play()
		await Game.wait(3.0)
	Game.set_flag("rescued")
	await go("abc_machine_hall")


func talk_brenner() -> void:
	while true:
		var opts := ["Was ist passiert?", "Können Sie den Schlauch tauschen?"]
		if Game.flag("wires_seen"):
			opts.append("Was sind das für Drähte in der Firste?")
		opts.append_array(["Wofür steht eigentlich ABC?", "Gleich geht es weiter."])
		var c: String = opts[await Game.choose(opts)]
		await say(c)
		match c:
			"Gleich geht es weiter.":
				return
			"Was ist passiert?":
				await Game.say("brenner", "Nach dem ersten Bruch saß Mirko dahinter fest. Ich bin hineingegangen, um ihn zu holen. Dann kam der zweite Bruch, genau über uns.")
				await Game.say("brenner", "Der Träger hat Mirko erwischt. Ich wollte ihn mit dem Bohrarm anheben, da ist der Schlauch geplatzt.")
				await Game.say("brenner", "Zwei Brüche an einem Tag. In dreißig Jahren habe ich so etwas nicht gesehen.")
			"Können Sie den Schlauch tauschen?":
				await Game.say("brenner", "Mit einem Arm? Die Kupplungen gehen schwer. Machen Sie das, Sie haben zwei.")
			"Was sind das für Drähte in der Firste?":
				await Game.say("brenner", "Das sind Zünderdrähte, und die gehören da nicht hin. Gesprengt wird an der Ortsbrust, nicht in der Firste.")
				await Game.say("brenner", "Das war kein Bruch, Kessler. Das hat jemand gemacht.")
			"Wofür steht eigentlich ABC?":
				await Game.say("brenner", "Das weiß höchstens noch Siebert. Der weiß alles.")


func talk_mirko() -> void:
	if Game.flag("mirko_free"):
		await Game.say("mirko", "Ich geb dir ein Bier aus. Wenn es hier unten je wieder Bier gibt.")
		return
	while true:
		var opts := ["Wie geht es dem Bein?", "Wofür steht eigentlich ABC?", "Halten Sie durch."]
		var c: String = opts[await Game.choose(opts)]
		await say(c)
		match c:
			"Wie geht es dem Bein?":
				await Game.say("mirko", "Spüre ich nicht mehr. Ist das gut?")
				await Game.say("brenner", "Ja, Mirko. Das ist gut.")
			"Wofür steht eigentlich ABC?":
				await Game.say("mirko", "Ausbau, Bohren, Chaos. Sagt Kowalke immer.")
			"Halten Sie durch.":
				await Game.say("mirko", "Wohin sollte ich auch gehen?")
				return
