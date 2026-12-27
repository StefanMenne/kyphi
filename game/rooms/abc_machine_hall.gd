extends Room3D
## ABC GmbH: Maschinenhalle (concept/abc_gmbh.md, „Maschinenhalle“). Links die Klinkerwand mit Tor zum Werkstor, Lehrring,
## Dahlbusch-Bombe auf zwei Böcken und Bohrkernkisten (Nahansicht), hinten das Schneidrad, in der Mitte die Rettungsbohranlage
## mit Standrohr, rechts Spültank mit leeren Säcken, vorn rechts Versorgungsbohrung (Dreibein, Handwinde, Kapsel) und
## Grubentelefon. Kowalke steht am Pult, sobald die Bohrung läuft; dann dreht sich das Gestänge, die Leuchte ist grün und der
## Schlamm dünn. Ist sie durch, hängt die Bombe am Seil über dem Standrohr. Maße wie in kyphi-assets/rooms3d/abc_machine_hall/scene.py.

const KOWALKE := "res://assets/characters/kowalke3d/kowalke.glb"
const RIG_SOUND := preload("res://assets/sounds/drill_rig_loop.ogg")
const WINCH_SOUND := preload("res://assets/sounds/hand_winch.ogg")
const RING_SOUND := preload("res://assets/sounds/ring_squeeze.ogg")
const RING_TIME := 4.0                # s im Dunkeln
const HOIST_SOUND := preload("res://assets/sounds/capsule_hoist.ogg")
const KOWALKE_AT := Vector3(-0.5, 0.12, 12.75)
const FLOOR: PackedVector2Array = [Vector2(-7.6, 13.4), Vector2(-6.7, 13.2), Vector2(-6.7, 9.4), Vector2(-3.8, 8.6), Vector2(-3.8, 1.2),
	Vector2(4.6, 1.2), Vector2(4.6, 9.9), Vector2(-1.5, 9.9), Vector2(-1.5, 14.9), Vector2(5.7, 14.9), Vector2(5.7, 16.4), Vector2(4.85, 17.0),
	Vector2(4.8, 18.0), Vector2(5.3, 19.1), Vector2(6.5, 19.1), Vector2(7.05, 18.0), Vector2(7.05, 16.9), Vector2(7.5, 17.1), Vector2(7.5, 20.4),
	Vector2(-5.3, 20.4), Vector2(-5.3, 18.4), Vector2(-7.6, 18.3)]
const RIG_BODY := AABB(Vector3(0.0, 0.0, 11.7), Vector3(3.1, 2.0, 2.0))
const CORES_VIEW := [Vector3(-6.95, 1.78, 10.62), Vector3(-7.56, 0.86, 10.62)]      # Kamera, Blickpunkt
const ROD_SPEED := 2.4               # rad/s
## Versorgungskapsel: Höhe der Rolle, der Kapsel oben und unten (unter der dunklen Öffnung), halbe Länge
const PULLEY_Y := 2.10
const CAPSULE_Y := 1.02
const CAPSULE_DOWN := -0.35
const CAPSULE_TOP := 0.24
const WINCH_TIME := 4.5              # s
const CRANK_TURNS := 5.0
## Einfahrt aus Martins Sicht: Augenhöhe in der Bombe am Anfang und unten im Rohr, Blickpunkt oben
const SINK_FROM := Vector3(3.7, 2.55, 13.0)
const SINK_TO_Y := -1.6
const SINK_LOOK := Vector3(-6.0, 1.9, 18.0)
const SINK_TIME := 9.0
const FLOODS: Array[Vector3] = [Vector3(-7.0, 7.5, 16.5), Vector3(-7.0, 7.5, 6.0), Vector3(7.5, 7.7, 15.5), Vector3(7.5, 7.7, 5.0),
	Vector3(-4.6, 2.9, 5.4), Vector3(5.4, 2.9, 5.0), Vector3(3.6, 9.8, 19.5)]
const HAZE := Color(0.115, 0.13, 0.14)
const HAZE_DENSITY := 0.016

var kowalke: Npc3D
var _rig_sound := AudioStreamPlayer.new()
var _sound := AudioStreamPlayer.new()


func build() -> void:
	camera_box = AABB(Vector3(-7.8, 0.25, 1.0), Vector3(16.0, 9.0, 20.3))
	camera.solids = [RIG_BODY]
	camera.max_dist = 10.0
	camera.min_pitch = -30.0
	camera.view(-32.0, 6.0, 3.3)
	floor_poly = FLOOR
	doors = {"gate": -80.0}
	entries = {
		"": [Vector3(-3.0, 0, 16.5), 150.0, ""],
		"abc_station": [Vector3(-6.4, 0, 16.0), 90.0, "gate"],
		"abc_chamber": [Vector3(3.6, 0, 15.1), 0.0, ""],
	}
	walks = {"gate": Vector2(-7.5, 15.9), "ring": Vector2(-7.5, 17.9), "bomb": Vector2(-5.3, 19.2), "cutter": Vector2(0.5, 1.4),
		"cores": Vector2(-6.7, 10.7), "rig": Vector2(1.2, 14.9), "standpipe": Vector2(3.6, 14.9), "bomb_hanging": Vector2(3.6, 14.9),
		"tank": Vector2(5.7, 15.0), "sacks": Vector2(5.7, 15.6), "supply": Vector2(6.1, 19.2), "phone": Vector2(7.3, 17.4),
		"kowalke": Vector2(-1.7, 12.9)}
	# Scheinwerfer von den Laufstegen, kühles Grundlicht, Hoflampen an der Klinkerwand
	martin_light(Vector3(-50, 60, 0), 0.5, Color(1.0, 0.90, 0.74))
	martin_light(Vector3(-50, -60, 0), 0.4, Color(1.0, 0.90, 0.74))
	martin_lamp(Vector3(-7.4, 3.4, 11.3), 0.7, 4.5, Color(1.0, 0.78, 0.5))
	martin_lamp(Vector3(-7.4, 3.4, 18.6), 0.7, 4.5, Color(1.0, 0.78, 0.5))
	_add_haze()
	kowalke = add_npc3d("kowalke", KOWALKE, KOWALKE_AT, 90.0)
	kowalke.set_holding(false)
	kowalke.parts["Kowalke_Hose"].hide()
	var loop := RIG_SOUND.duplicate() as AudioStreamOggVorbis
	loop.loop = true
	_rig_sound.stream = loop
	_rig_sound.volume_db = -16.0
	add_child(_rig_sound)
	add_child(_sound)
	hotspot("gate", "Tor zum Werkstor", "hip")
	hotspot("ring", "Roter Ring")
	hotspot("bomb", "Rettungskapsel")
	hotspot("cutter", "Schneidrad")
	hotspot("cores", "Bohrkernkisten")
	hotspot("rig", "Rettungsbohranlage")
	hotspot("standpipe", "Standrohr")
	# dieselbe Bombe am Seil der Bohranlage über dem Standrohr, sobald die Bohrung durch ist
	hotspot("bomb_hanging", "Rettungskapsel")
	hotspot("tank", "Spültank")
	hotspot("sacks", "Leere Säcke")
	hotspot("supply", "Versorgungsbohrung")
	hotspot("phone", "Grubentelefon")
	hotspot("kowalke", "Kowalke", "none")
	set_verbs({"gate": "go", "kowalke": "talk", "phone": "talk"})
	add_click_area(_node("big_gate"), "gate")
	for part in ["rig_boom", "rig_mast", "rig_drive"]:
		add_click_area(_node(part), "rig")


## Dunst in der Tiefe der Halle und Lichthöfe um die Scheinwerfer
func _add_haze() -> void:
	_env.fog_enabled = true
	_env.fog_light_color = HAZE
	_env.fog_density = HAZE_DENSITY
	_env.fog_sky_affect = 0.0
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.disable_fog = true
	m.albedo_color = Color(1.0, 0.86, 0.62, 0.5)
	m.albedo_texture = SoftShadow._blob_texture()
	var quad := QuadMesh.new()
	quad.size = Vector2(2.4, 2.4)
	quad.material = m
	for p in FLOODS:
		var halo := MeshInstance3D.new()
		halo.mesh = quad
		halo.position = p
		add_child(halo)


func refresh() -> void:
	var running := Abc.rig() == "running"
	var through := Abc.rig_through()
	show_part("tool_lamp_red", not running)
	show_part("tool_lamp_green", running)
	show_part("tool_mud_thick", not running)
	show_part("tool_mud_thin", running)
	show_part("tool_rod", not through)
	show_thing("bomb", not through)
	show_thing("bomb_hanging", through)
	show_part("tool_core_lump", not Game.has("core_lump"))
	_place_capsule(CAPSULE_DOWN if Game.flag("supply_down") else CAPSULE_Y)
	kowalke.visible = Abc.kowalke_in_hall()
	kowalke.body.collision_layer = 1 if kowalke.visible else 0
	if _drilling() and not Game.fast:
		if not _rig_sound.playing:
			_rig_sound.play()
	else:
		_rig_sound.stop()


func _drilling() -> bool:
	return Abc.rig() == "running" and not Abc.rig_through()


## Kapsel an ihrem Seil; das Seil im Modell ist 1 m lang
func _place_capsule(y: float) -> void:
	_node("tool_capsule").position.y = y
	_node("tool_cable").scale.y = PULLEY_Y - y - CAPSULE_TOP


func _process(dt: float) -> void:
	super(dt)
	if _drilling():
		_node("tool_rod").rotate_y(ROD_SPEED * dt)


func display_name(hs: Dictionary) -> String:
	if hs["id"] == "ring" and Game.flag("ring_known"):
		return "Lehrring"
	if hs["id"] in ["bomb", "bomb_hanging"] and Game.flag("bomb_known"):
		return "Dahlbusch-Bombe"
	return hs["name"]


func is_active(hid: String) -> bool:
	if in_close_up():
		return hid == "cores"
	match hid:
		"kowalke":
			return kowalke.visible
		"bomb":
			return not Abc.rig_through()
		"bomb_hanging":
			return Abc.rig_through()
	return true


func on_enter(from: String) -> void:
	if Abc.rig() == "running" and int(Game.value("rig_seen_at", -1)) < 0:
		Game.set_flag("rig_seen_at", int(Game.value("rooms_entered", 0)))
	if from == "abc_chamber" and Game.flag("rescued") and not Game.flag("rescue_told"):
		Game.set_flag("rescue_told")
		await narrate("[Oben warten Sanitäter. Sie tragen Mirko hinaus. Brenner schüttelt Kowalke die Hand, lange, und geht in sein Büro.]")
		await Game.say("kowalke", "Sie haben die beiden rausgeholt. Ich stemple heute nicht mehr für sie. Das war das Schönste, was ich je nicht getan habe.")
		return
	if not Game.flag("abc_hall_seen"):
		Game.set_flag("abc_hall_seen")
		await say("Eine Halle wie ein Kirchenschiff. Und mittendrin eine Bohranlage, die steht.")


func look(hid: String) -> void:
	match hid:
		"gate":
			await say("Das Tor zum Werkstor.")
		"ring":
			Game.set_flag("ring_known")
			await say("Ein roter Stahlring an einem Haken. Ein Lehrring: 38,5 Zentimeter. So weit ist die Kapsel.")
			await say("Wer da nicht durchpasst, passt auch nicht in die Kapsel.")
		"bomb", "bomb_hanging":
			Game.set_flag("bomb_known")
			if Abc.rig_through():
				await say("Die Dahlbusch-Bombe hängt über dem Bohrloch. Bereit.")
			else:
				await say("Eine Dahlbusch-Bombe. Eine Rettungskapsel für einen Menschen, schmal wie ein Ofenrohr. Lengede, 1963.")
				if Abc.kowalke_in_hall():
					await Game.say("kowalke", "Die Bombe ist fertig. Fehlt nur das Loch.")
		"cutter":
			await say("Das Schneidrad einer Tunnelbohrmaschine, neun Meter. Damit bohren die hier ihre Tunnel für die Sekte.")
			if Abc.kowalke_in_hall():
				await Game.say("kowalke", "Damit haben wir die Scheibenhalle gegraben. Und keiner hat gesagt, wofür.")
		"cores":
			await look_cores()
			await say("Bohrkerne aus der Rettungsbohrung, Meter für Meter. Bei 41 Metern endet der Kern in grauem Bruch.")
		"rig":
			match Abc.rig():
				"stuck":
					await say("Die Rettungsbohranlage. Steht. Bei 41 Metern sitzt der Meißel fest.")
				_:
					if Abc.rig_through():
						await say("Die Bohrung ist durch. Das Gestänge ist gezogen.")
					else:
						await say("Sie läuft! Die Leuchte ist grün, und das Gestänge dreht sich.")
		"standpipe":
			await say("Das Standrohr. Darunter geht es 58 Meter in die Tiefe.")
		"tank":
			if Abc.rig() == "stuck":
				await say("Der Spültank. Grauer Schlamm, dick wie Pudding.")
			else:
				await say("Der Spültank. Jetzt nur noch dünne braune Brühe.")
		"sacks":
			Game.set_flag("sacks_seen")
			await say("Leere Säcke: „Spülungszusatz KCl – Toninhibitor“. Kaliumchlorid. Alle leer.")
			if Abc.kowalke_in_hall():
				await Game.say("kowalke", "Ist alle. Kommt in KW 47.")
		"supply":
			await say("Die Versorgungsbohrung. Ein Rohr, so dick wie ein Arm, darüber ein Dreibein mit Winde.")
			if Game.flag("supply_down"):
				await say("Die Kapsel ist unten.")
			else:
				await say("Daran hängt eine kleine Kapsel für Wasser und Brote.")
		"phone":
			await say("Das Grubentelefon. Das Kabel läuft ins Rohr, bis hinunter.")
		"kowalke":
			await say("Kowalke. Er lässt die Anlage nicht aus den Augen.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"gate":
			await go("abc_station", hid)
		"kowalke":
			kowalke.turn_to(Game.main.player.position)
			await Abc.talk_kowalke()
			kowalke.turn_back()
		"ring":
			await Abc.use_ring()
		"bomb", "bomb_hanging":
			await use_bomb()
		"cores":
			if Game.has("core_lump"):
				await refuse("Einen Brocken habe ich schon.")
			else:
				await take("core_lump", "Ein Brocken vom Ende des Kerns. Grauer Ton, schwer und speckig.")
		"rig", "standpipe":
			await refuse("Von Bohranlagen lasse ich die Finger. Das ist Kowalkes Sache.")
		"tank":
			await refuse("Da greife ich nicht hinein.")
		"sacks":
			await refuse("Leer.")
		"cutter":
			await refuse("Neun Meter Stahl. Das lasse ich stehen.")
		"supply":
			await use_winch()
		"phone":
			await call_brenner()
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["kowalke", _]:
			kowalke.turn_to(Game.main.player.position)
			if not await Abc.give_kowalke(item, self):
				await Game.say("kowalke", "Was soll ich damit?")
			kowalke.turn_back()
		["supply", "material_slip"], ["supply", "material_slip_signed"]:
			await put_in_capsule(item)
		["supply", "hydraulic_hose"]:
			await refuse("Der Schlauch passt durch das Rohr. Aber unten kann ihn keiner einbauen. Den bringe ich selbst.")
		["supply", _]:
			await refuse("Die Kapsel ist für Wasser und Brote. Und dafür ist sie schon zu klein.")
		["tank", "cup"]:
			await refuse("Den Schlamm will ich nicht im Becher.")
		["tank", _] when item.begins_with("cup"):
			await refuse("Den Becher kippe ich da nicht hinein. Das muss Kowalke machen, mit mehr als einem Becher.")
		["bomb_hanging", "hydraulic_hose"], ["bomb_hanging", "glycol_canister"]:
			await refuse("Erst muss ich selbst hinein. Das nehme ich dann mit.")
		["cores", "core_lump"]:
			await Game.main.flush_gesture()
			Game.remove_item("core_lump")
			refresh()
			await say("Zurück in die Kiste.")
		_:
			await super(hid, item)


func put_in_capsule(item: String) -> void:
	if Game.flag("supply_down"):
		await refuse("Die Kapsel ist unten. Erst muss ich sie heraufholen.")
		return
	await Game.main.flush_gesture()
	Game.remove_item(item)
	Game.set_flag("slip_in_capsule")
	await say("Der Materialschein liegt in der Kapsel.")


func use_winch() -> void:
	await Game.main.flush_gesture()
	if not Game.flag("supply_down"):
		await _wind(CAPSULE_DOWN)
		Game.set_flag("supply_down")
		refresh()
		await narrate("[Martin kurbelt. Die kleine Kapsel verschwindet im Rohr, 58 Meter Seil später ruckt es.]")
		return
	await _wind(CAPSULE_Y)
	Game.set_flag("supply_down", false)
	refresh()
	await narrate("[Martin kurbelt die Kapsel wieder herauf.]")
	if Game.flag("slip_in_capsule"):
		Game.set_flag("slip_in_capsule", false)
		if Game.flag("slip_signed"):
			Game.add_item("material_slip_signed")
			await say("Der Materialschein. Unterschrieben, mit Stempel. Brenner hat da unten sogar einen Stempel.")
		else:
			Game.add_item("material_slip")
			await say("Der Schein ist noch leer. Ich hätte Brenner vorher Bescheid sagen sollen.")


func call_brenner() -> void:
	await Game.main.flush_gesture()
	if Abc.rescued():
		await refuse("Unten ist niemand mehr.")
		return
	if not Game.flag("brenner_called"):
		Game.set_flag("brenner_called")
		await narrate("[Es knackt in der Leitung.]")
		await Game.say("brenner", "Brenner. Wer ist da? Kowalke hat gesagt, oben läuft einer herum, der nicht zu uns gehört.")
		await say("Martin Kessler. Ich will helfen.")
		await Game.say("brenner", "Dann hören Sie zu. Mirkos Bein liegt unter einem Stahlträger. Ich wollte ihn mit dem Bohrwagen anheben.")
		await Game.say("brenner", "Dabei ist der Hydraulikschlauch gerissen. Die ganze Flüssigkeit ist ausgelaufen, und der Arm ist wieder abgesackt.")
		await Game.say("brenner", "Ich habe nur einen Arm. Wir brauchen einen neuen Schlauch, Hydraulikflüssigkeit und jemanden, der hier runterkommt.")
		Game.set_flag("need_hose")
		return
	while true:
		var opts := []
		if Game.flag("slip_in_capsule") and Game.flag("supply_down") and not Game.flag("slip_signed"):
			opts.append("In der Kapsel liegt ein Materialschein.")
		opts.append("Was brauchen Sie?")
		opts.append("Wie geht es Mirko?")
		if Abc.rig() == "running" and not Game.flag("told_brenner_rig"):
			opts.append("Die Bohrung läuft wieder!")
		opts.append_array(["Wofür steht eigentlich ABC?", "Halten Sie durch."])
		var c: String = opts[await Game.choose(opts)]
		await say(c)
		match c:
			"Halten Sie durch.":
				await Game.say("brenner", "Was sollen wir sonst tun.")
				return
			"In der Kapsel liegt ein Materialschein.":
				await Game.say("brenner", "Ein Materialschein. Für meinen eigenen Schlauch, in meinem eigenen Betrieb.")
				await narrate("[Rascheln. Ein Stempel knallt auf Papier.]")
				await Game.say("brenner", "Unterschrieben. Mit links. Ziehen Sie hoch.")
				Game.set_flag("slip_signed")
			"Was brauchen Sie?":
				await Game.say("brenner", "Einen Hydraulikschlauch, Sechzehner, und Hydraulikflüssigkeit. HFC. Kein Öl, Öl brennt.")
				await Game.say("brenner", "Und jemanden, der zwei Hände hat. Durch das Rohr hier passt nur ein Butterbrot.")
			"Wie geht es Mirko?":
				await Game.say("mirko", "Hallo, oben! Mein Bein ist eingeschlafen. Das ist das gute Zeichen, sagt der Chef.")
				await Game.say("brenner", "Er flucht noch. Solange er flucht, ist alles in Ordnung.")
			"Die Bohrung läuft wieder!":
				Game.set_flag("told_brenner_rig")
				await Game.say("brenner", "Ich höre es. Der ganze Stoß zittert. Das schönste Geräusch seit elf Tagen.")
			"Wofür steht eigentlich ABC?":
				await Game.say("brenner", "Ich habe 58 Meter Fels über mir, und Sie fragen das? Fragen Sie Siebert.")


func use_bomb() -> void:
	if Abc.rescued():
		await refuse("Unten ist niemand mehr. Und zum Spaß fahre ich da nicht hinunter.")
		return
	if not Abc.rig_through():
		await refuse("Erst braucht die Bombe ein Loch.")
		return
	if not Game.flag("ring_passed"):
		await Game.main.flush_gesture()
		await Game.say("kowalke", "Halt! Erst durch den Lehrring. Wenn Sie in 30 Metern stecken bleiben, holt Sie keiner mehr raus.")
		return
	if not (Game.has("hydraulic_hose") and Game.has("glycol_canister")):
		await Game.main.flush_gesture()
		await Game.say("kowalke", "Ohne Schlauch und Hydraulikflüssigkeit fahren Sie mir nicht runter. Mit leeren Händen nützen Sie da unten keinem.")
		if Game.has("hydraulic_hose") and Game.flag("hfc_explained"):
			await Game.say("kowalke", "HFC ist Wasser mit Glykol. Ohne Glykol brauchen Sie es gar nicht erst zu versuchen.")
		return
	await Game.main.flush_gesture()
	await Game.say("kowalke", "Schlauch, Glykol, Helm. Arme nach oben. Und nicht an den Wänden festhalten.")
	await narrate("[Martin zwängt sich in die Bombe. Kowalke schließt die Klappe und geht an die Anlage.]")
	Game.set_flag("descended")
	await _sink()
	await Game.main.descent()


## Nahansicht der Bohrkerne: Martin geht erst hin (beim Ansehen bliebe er sonst stehen)
func look_cores() -> void:
	if in_close_up():
		return
	var player: Martin3D = Game.main.player
	if not await player.walk_to(find_hotspot("cores")["walk"]):
		return
	await player.face(_things["cores"]["center"])
	enter_close_up(Transform3D(Basis.IDENTITY, CORES_VIEW[0]).looking_at(CORES_VIEW[1]))


## Martin kurbelt die Kapsel auf die Höhe y
func _wind(y: float) -> void:
	if Game.fast:
		return
	var crank := _node("tool_crank")
	var from := _node("tool_capsule").position.y
	var way := signf(from - y)
	_sound.stream = WINCH_SOUND
	_sound.volume_db = -4.0
	_sound.play()
	Game.main.player.act("Rope_Pull", WINCH_TIME)
	var t := create_tween().set_parallel()
	t.tween_method(_place_capsule, from, y, WINCH_TIME * 0.85).set_delay(WINCH_TIME * 0.05)
	t.tween_property(crank, "rotation:x", crank.rotation.x + way * TAU * CRANK_TURNS, WINCH_TIME)
	await t.finished
	_sound.stop()


## Martin zwängt sich durch den Lehrring (Abc.use_ring): zu hören, nicht zu sehen; danach klopft er sich ab
func through_ring(line: String) -> void:
	await narrate(line)
	await Game.main.ui.fade_out(0.5)
	if not Game.fast:
		_sound.stream = RING_SOUND
		_sound.volume_db = 0.0
		_sound.play()
		await Game.wait(RING_TIME)
	Game.main.player.set_yaw(80.0)
	await Game.main.ui.fade_in(0.5)
	await Game.main.player.act("Idle_ShakeOff")


## Einfahrt aus Martins Sicht: durch den Sehschlitz der Bombe in die Halle, dann sinkt sie ins Rohr. Endet schwarz.
func _sink() -> void:
	if Game.fast:
		return
	var ui: Node = Game.main.ui
	await ui.fade_out(0.6)
	Game.main.player.hide()
	show_thing("bomb_hanging", false)
	var eyes := Room3DCamera.new()
	add_child(eyes)
	eyes.global_transform = Transform3D(Basis.IDENTITY, SINK_FROM).looking_at(SINK_LOOK)
	eyes.make_current()
	var slit := _slit()
	add_child(slit)
	_sound.stream = HOIST_SOUND
	_sound.volume_db = 0.0
	_sound.play()
	await ui.fade_in(0.8)
	await Game.wait(0.8)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_property(eyes, "position:y", SINK_TO_Y, SINK_TIME)
	t.tween_property(ui.fade, "color:a", 1.0, 2.0).set_delay(SINK_TIME - 2.0)
	await t.finished
	slit.queue_free()
	camera.make_current()
	eyes.queue_free()


## Rand des Sehschlitzes, dicht vor den Augen
func _slit() -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.layer = 0      # unter der Oberfläche und ihrer Schwarzblende
	var frame := StyleBoxFlat.new()
	frame.draw_center = false
	frame.border_color = Color(0.035, 0.037, 0.04)
	frame.set_border_width_all(400)
	frame.set_corner_radius_all(470)
	frame.border_blend = false
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", frame)
	panel.position = Vector2(70.0, 150.0) - Vector2(400, 400)
	panel.size = Vector2(bg_size.x - 140.0, 380.0) + Vector2(800, 800)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(panel)
	return layer


## Kowalke holt den Schlauch aus dem Materiallager und zeigt ihn her
func fetch_hose() -> void:
	var ui: Node = Game.main.ui
	var hose: MeshInstance3D = kowalke.parts["Kowalke_Hose"]
	await ui.fade_out(0.6)
	Game.set_flag("hose_fetched")
	hose.show()
	kowalke.set_holding(true)
	await Game.wait(0.6)
	await ui.fade_in(0.6)
	await Game.wait(1.0)
	hose.hide()
	await kowalke.set_holding(false, 0.0 if Game.fast else 0.4)
