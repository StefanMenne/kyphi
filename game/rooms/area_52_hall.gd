extends Room3D
## Area 52: Saal des Lichts (concept/area_52.md, „Saal des Lichts“, „Die Anhörung“), ein runder ägyptischer Gerichtssaal im Fels. In der Mitte
## unter der Lichtöffnung der Lichtstein mit zwei Handmulden, ringsum Bankstufen und Säulen, hinten das Sprechgitter (die Stimme des
## Kollegiums, Sprecher elder) und die Tafel mit der Saalordnung (Nahansicht), links der Gang zur Treppe.
## Maße wie in kyphi-assets/rooms3d/area_52_hall/scene.py.
##
## Anhörung (Flag hearing = Schritt 1–9, 0 = keine): Voss und Martin stehen mit der Hand in ihrer Mulde am Stein, auf den Bänken die Zuhörer.
## Der Saal ist fast dunkel, ab Schritt 6 fällt das Licht der Spiegel herein (das zweite Einbrennen). Martin legt vor, was verlangt wird, mit
## Gegenstand auf den Stein; ein falscher Gegenstand: „Das gehört nicht hierher.“ Schritt 9 ist die richtige Frage statt einer Anklage.

## Gegenstand, den jeder Schritt verlangt
const NEEDS := {1: "guarantee", 3: "accident_report", 4: "detonator_wire", 7: "linen_strip_written", 8: "logbook_copy"}
## Mitte des Saals (x, z)
const CENTER := Vector3(0, 0, 7.4)
const FLOOR_R := 4.35
const FLOORS: Array[String] = ["floor_1", "floor_2", "floor_passage", "floor_rings"]
## Bankstufen: Halbmesser der beiden Kanten, Höhe je Stufe
const BENCHES := [4.70, 5.45, 0.44]
## Winkel des Gangs (Grad im Uhrzeigersinn ab der Rückwand), halbe Breite
const DOOR := -60.0
const DOOR_W := 0.55
const STONE := Vector3(0.80, 0.95, 0.42)
const COLUMNS := 12
## Nahansicht der Tafel: Kamera, Blickpunkt
const TABLET := [30.0, 3.85, 6.85, 2.04]
## Hände in den Mulden: Handteller von Voss (links) und Martin (rechts), Füße neben dem Stein
const VOSS_PALM := Vector3(-0.60, 0.935, 7.52)
const MARTIN_PALM := Vector3(0.60, 0.935, 7.28)
const VOSS_AT := Vector3(-0.95, 0, 7.36)
const MARTIN_AT := Vector3(0.97, 0, 7.44)
## Zuhörer: Modell, Winkel ihres Platzes, Größe
const AUDIENCE := {
	"feddersen": ["res://assets/characters/feddersen3d/feddersen.glb", -24.0, 1.0],
	"malin": ["res://assets/characters/malin3d/malin.glb", 2.0, 0.94],
	"candidate_m": ["res://assets/characters/candidate3d/candidate.glb", 40.0, 1.0],
	"guard": ["res://assets/characters/guard3d/guard.glb", -41.0, 1.0],
}
const VOSS := "res://assets/characters/voss3d/voss.glb"
const SEAT_FEET := 4.52
## Beweise auf dem Stein: Gegenstand -> ab diesem Schritt, Lage (x, z) neben der Mitte, Breite (m), Drehung
const EVIDENCE := {
	"guarantee": [3, Vector2(0.24, 0.20), 0.24, -8.0],
	"accident_report": [4, Vector2(-0.05, 0.24), 0.24, 6.0],
	"detonator_wire": [6, Vector2(0.10, 0.0), 0.20, 20.0],
	"linen_strip_written": [8, Vector2(-0.14, -0.04), 0.22, -14.0],
	"logbook_copy": [9, Vector2(0.18, -0.24), 0.22, 10.0],
}
## Licht: Farbe über den Texturen, Säule (Farbe, Stärke), Lampe über dem Stein (Farbe, Stärke), Umgebungslicht auf die Figuren
const DAY := [Color(1, 1, 1), Color(0.72, 0.86, 1.0), 0.46, Color(0.82, 0.91, 1.0), 1.6, 0.42]
const DIM := [Color(0.36, 0.40, 0.50), Color(0.62, 0.76, 1.0), 0.20, Color(0.72, 0.84, 1.0), 0.7, 0.17]
const FULL := [Color(1, 1, 1), Color(1.0, 0.97, 0.88), 0.62, Color(1.0, 0.97, 0.90), 3.6, 0.55]
const LIGHT_SOUND := preload("res://assets/sounds/mirror_light.ogg")
const GREEN := Color(0.62, 0.86, 0.55)
const BLUE := Color(0.36, 0.48, 0.95)
const PURPLE := Color(0.52, 0.12, 0.62)

var voss: Npc3D
var _shaft := ShaderMaterial.new()
var _lamp: OmniLight3D
var _stain := ShaderMaterial.new()
var _voss_hand := HandRest.new(VOSS_PALM, Vector3.RIGHT)
var _martin_hand: HandRest
## Blickpunkt der Kamera in der Anhörung
var _focus := Node3D.new()
var _evidence := {}


static func polar(deg: float, r: float, y := 0.0) -> Vector3:
	var a := deg_to_rad(deg)
	return CENTER + Vector3(r * sin(a), y, -r * cos(a))


static func step() -> int:
	return int(Game.value("hearing", 0))


func build() -> void:
	camera_box = AABB(Vector3(-5.1, 0.3, 2.3), Vector3(10.2, 4.2, 10.2))
	camera.max_dist = 6.5
	camera.min_pitch = -24.0
	camera.ground = _tiers
	camera.view(0.0, 4.0, 5.0)
	for i in COLUMNS:
		clear_from_inside("column_%d" % (i + 1))
	mirror_in_floor(FLOORS, 0.80)
	_build_floor()
	var inside := polar(DOOR, 7.0)
	entries = {
		"": [inside, -DOOR, ""],
		"area_52_cliff_path": [inside, -DOOR, ""],
	}
	walks = {"arch": _flat(polar(DOOR, 6.4)), "benches": _flat(polar(60.0, 4.2)), "grille": _flat(polar(0.0, 4.2)), "tablet": _flat(polar(28.0, 4.3)),
		"stone": Vector2(0.0, CENTER.z + 0.85)}
	_lamp = martin_lamp(CENTER + Vector3(0, 3.6, 0), 1.0, 7.0, Color.WHITE)
	martin_light(Vector3(-20, -25, 0), 0.30, Color(1.0, 0.84, 0.64))
	martin_light(Vector3(-20, 150, 0), 0.22, Color(1.0, 0.84, 0.64))
	_build_shaft()
	if step() > 0:
		_build_hearing()
	hotspot("arch", "Portal", "none")
	hotspot("benches", "Steinbänke", "none")
	hotspot("grille", "Sprechgitter", "none")
	hotspot("tablet", "Steintafel", "none")
	hotspot("stone", "Lichtstein")
	set_verbs({"arch": "go"})
	add_parts("arch", ["stairs", "daylight"])
	add_parts("benches", ["terrace"])
	add_parts("tablet", ["tablet_text"])


static func _flat(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


## Runder Boden mit dem Gang als Ausbuchtung, der Lichtstein als Hindernis
func _build_floor() -> void:
	var out := polar(DOOR, 1.0) - CENTER
	var across := Vector3(-out.z, 0, out.x) * DOOR_W
	var cut := rad_to_deg(asin(DOOR_W / FLOOR_R))
	floor_poly = PackedVector2Array([_flat(CENTER + out * 7.8 - across), _flat(CENTER + out * 7.8 + across)])
	for i in 33:
		floor_poly.append(_flat(polar(DOOR + cut + (360.0 - 2.0 * cut) * i / 32.0, FLOOR_R)))
	var w := STONE.x + 0.30
	var d := STONE.z + 0.30
	floor_holes = [PackedVector2Array([Vector2(-w, CENTER.z - d), Vector2(w, CENTER.z - d), Vector2(w, CENTER.z + d), Vector2(-w, CENTER.z + d)])]


## Höhe der Bankstufen, damit die Kamera darüber bleibt
func _tiers(p: Vector2) -> float:
	var r := p.distance_to(_flat(CENTER))
	return 0.0 if r < BENCHES[0] else (BENCHES[2] if r < BENCHES[1] else 2.0 * BENCHES[2])


func _build_shaft() -> void:
	const HEIGHT := 9.6
	var mesh := CylinderMesh.new()
	mesh.top_radius = 1.85
	mesh.bottom_radius = 1.55
	mesh.height = HEIGHT
	mesh.cap_top = false
	mesh.cap_bottom = false
	mesh.radial_segments = 48
	_shaft.shader = preload("res://game/room3d/shaders/light_shaft.gdshader")
	_shaft.set_shader_parameter("axis", _flat(CENTER))
	_shaft.set_shader_parameter("height", HEIGHT)
	mesh.material = _shaft
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = CENTER + Vector3(0, HEIGHT / 2.0, 0)
	add_child(mi)


## Voss am Stein, die Zuhörer, die Beweise und die Verfärbung ihrer Hand
func _build_hearing() -> void:
	for who: String in AUDIENCE:
		var a: Array = AUDIENCE[who]
		add_npc3d(who, a[0], polar(a[1], SEAT_FEET), -a[1], a[2]).set_sitting(true)
	voss = add_npc3d("voss", VOSS, VOSS_AT, 90.0, 0.94)
	voss.attach_modifier(_voss_hand)
	_stain.shader = preload("res://game/room3d/shaders/stain.gdshader")
	_stain.set_shader_parameter("center", VOSS_PALM)
	for mi in voss.meshes:
		if mi.name == "Voss":
			mi.get_surface_override_material(0).next_pass = _stain
	for item: String in EVIDENCE:
		var e: Array = EVIDENCE[item]
		_evidence[item] = _lay_down(item, e[1], e[2], e[3])
	_focus.position = CENTER
	add_child(_focus)


## Bild des Gegenstands flach auf dem Stein
func _lay_down(item: String, at: Vector2, width: float, turn: float) -> MeshInstance3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://assets/items/%s.png" % item)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var quad := PlaneMesh.new()
	quad.size = Vector2(width, width)
	quad.material = m
	var mi := MeshInstance3D.new()
	mi.mesh = quad
	mi.position = CENTER + Vector3(at.x, STONE.y + 0.003, at.y)
	mi.rotation_degrees.y = turn
	add_child(mi)
	return mi


func refresh() -> void:
	var s := step()
	set_dark(s >= 6, 0.0)
	_set_light(DIM if s > 0 and s < 6 else (FULL if s >= 6 else DAY))
	for item: String in _evidence:
		_evidence[item].visible = s >= EVIDENCE[item][0]
	if s == 9:
		_set_stain(GREEN, 0.7)


func _set_light(l: Array) -> void:
	for m: StandardMaterial3D in _dark_textures:
		m.albedo_color = Color(l[0], m.albedo_color.a)
	_shaft.set_shader_parameter("color", l[1])
	_shaft.set_shader_parameter("strength", l[2])
	_lamp.light_color = l[3]
	_lamp.light_energy = l[4]
	_env.ambient_light_energy = l[5]


func _set_stain(color: Color, amount: float) -> void:
	_stain.set_shader_parameter("color", color)
	_stain.set_shader_parameter("amount", amount)


func _fade_stain(from: Color, to: Color, time: float) -> void:
	if Game.fast:
		_set_stain(to, 0.85)
		return
	await create_tween().tween_method(func(k: float): _set_stain(from.lerp(to, k), lerpf(0.7, 0.85, k)), 0.0, 1.0, time).finished


func is_active(hid: String) -> bool:
	return hid == "tablet" if in_close_up() else super(hid)


## In der Anhörung bleibt Martin am Stein stehen, die Hand in der Mulde
func place_player(from: String, pos = null) -> void:
	super(from, pos)
	if step() == 0:
		if from == "area_52_cliff_path":
			camera.view(DOOR + 100.0, 4.0, 4.5)
			camera.snap()
		return
	var player: Martin3D = Game.main.player
	player.position = MARTIN_AT
	player.set_yaw(-90.0)
	_martin_hand = HandRest.new(MARTIN_PALM, Vector3.LEFT)
	player.attach_modifier(_martin_hand)
	for hs in hotspots:
		hs["walk"] = MARTIN_AT
	camera.target = _focus
	camera.view(10.0, 9.0, 3.9)
	camera.snap()


func _exit_tree() -> void:
	if _martin_hand:
		_martin_hand.queue_free()


func walk_target(mouse: Vector2) -> Variant:
	return null if step() > 0 else super(mouse)


## In der Anhörung bleibt er am Stein stehen
func stand(hs: Dictionary, with_item: bool) -> Vector3:
	return hs["walk"] if step() > 0 else super(hs, with_item)


func face_hotspot(hs: Dictionary, instant := false) -> void:
	if step() == 0:
		super(hs, instant)


func gesture_for(hs: Dictionary, with_item: bool) -> String:
	return "hip" if step() > 0 and with_item else super(hs, with_item)


## Die Stimme kommt aus dem Sprechgitter
func speaker_anchor(speaker: String):
	return camera.to_screen(_things["grille"]["center"] + Vector3(0, 1.3, 0)) if speaker == "elder" else super(speaker)


func on_enter(from: String) -> void:
	if step() == 1 and not Game.flag("hearing_opened"):
		Game.set_flag("hearing_opened")
		await narrate("[Der Saal ist voll und fast dunkel. Auf den Bänken: Feddersen, Malin, der Posten, der Anwärter.]")
		await narrate("[Dr. Voss und Martin stehen am Lichtstein, jeder mit der Hand in seiner Mulde.]")
		await ask()
		return
	if from == "area_52_cliff_path":
		await Game.main.player.walk_to(polar(DOOR, 3.5))       # nicht im Gang stehen bleiben, dort klickt man ihn versehentlich an
	if not Game.flag("hall_seen"):
		Game.set_flag("hall_seen")
		await say("Ein Gerichtssaal, tief im Fels. Und in der Mitte ein Stein mit zwei Handabdrücken.")


func look(hid: String) -> void:
	match hid:
		"arch":
			await say("Das Portal. Die Treppe führt hinauf zum Klippenweg.")
		"benches":
			if step() > 0:
				await say("Alle Plätze besetzt. Niemand sagt ein Wort.")
			else:
				await say("Steinbänke, zwei Reihen. Leer.")
		"grille":
			await say("Ein rundes Gitter aus Bronze. Dahinter Dunkelheit.")
		"tablet":
			await _read_rules()
		"stone":
			await say("Der Lichtstein. Zwei Mulden für die Hand: eine für den Ankläger, eine für den Angeklagten.")
			if Game.flag("summons_read") and not Game.flag("light_worry") and step() == 0:
				Game.set_flag("light_worry")
				await say("Bei erstem Licht kommt durch das Loch gerade genug, um die eigene Hand zu sehen. Purpur wird da nichts.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"arch":
			if step() > 0:
				await say("Jetzt gehe ich nirgendwohin.")
			else:
				await go("area_52_cliff_path")
		"tablet":
			await _read_rules()
		"stone":
			if step() > 0:
				await ask()
			else:
				await say("Die Hand lege ich erst morgen auf den Stein." if Game.flag("summons_read") else "Lieber nicht.")
		"grille":
			if step() > 0:
				await ask()
			else:
				await say("Hallo? … Niemand.")
		"benches":
			await say("Ich bleibe lieber stehen.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	if step() > 0 and hid in ["stone", "grille"]:
		await present(item)
		return
	if hid == "stone":
		await say("Erst zur Anhörung." if Game.flag("summons_read") else "Lieber nicht.")
		return
	await super(hid, item)


func voice(text: String) -> void:
	await Game.say("elder", text)


func voss_says(text: String) -> void:
	await Game.say("voss", text)


## Die Frage des aktuellen Schritts (Schritt 9: Martins Wahl)
func ask() -> void:
	match step():
		1:
			await voice("Hat der Novize eine Stimme?")
		3:
			await voss_says("666 war sechsundzwanzig Monate verschwunden. Und taucht genau dort auf, wo ein Novize stirbt und ein Stollen einstürzt.")
		4:
			await voice("Die Revision spricht von Sprengung. Aus Stollen 7 liegt uns nur ein Ereignis vor.")
		7:
			await voice("Hat 412 selbst etwas dazu gesagt?")
		8:
			await voss_says("In beiden Nächten ist kein Zug gefahren. Sehen Sie auf die Anzeige.")
		9:
			await final_choice()


## Gegenstand auf den Stein legen
func present(item: String) -> void:
	var s := step()
	if s == 9:
		await voice("Die Beweise liegen auf dem Stein. Jetzt reden Sie, Novize.")
		await final_choice()
		return
	if not NEEDS.has(s) or NEEDS[s] != item:
		await voice("Das gehört nicht hierher.")
		return
	await _hand_over()
	match s:
		1:
			await say("Eine Bürgschaft von Brenner, Betriebsleiter der ABC GmbH. Purpur.")
			await voice("Purpur leiht dem Novizen seine Stimme. Nennen Sie Ihre Nummer.")
			await say("Auf meiner Karte steht 666.")
			await voice("Das ist wahr.")
			Game.set_flag("hearing", 3)
		3:
			await say("Die Unfallanzeige der ABC GmbH. Ich bin als Retter gekommen. Meine Karte ist zum ersten Mal nach dem 21. gefahren.")
			await voss_says("Wer sagt, dass er gebucht gefahren ist?")
			await voice("Ungebucht fährt nur die Revision.")
			Game.set_flag("hearing", 4)
		4:
			await say("Ein Zünderdraht aus der Firste von Stollen 7. Stufe 0, Los 2291. Gebohrt wird an der Ortsbrust, nicht in der Firste.")
			await voss_says("Danke, Novize. Das bestätigt die Revision.")
			await narrate("[Voss legt einen Zünder auf den Stein.]")
			await voss_says("Stufe 0, Los 2291. Heute Nacht in Zimmer 6 sichergestellt.")
			await voss_says("Und ein Auszug aus dem Sprengstoffbuch: Geholt hat ihn 412. Sein Handlanger.")
			await the_light()
			Game.set_flag("hearing", 7)
		7:
			Game.remove_item("linen_strip_written")
			await say("Ein Streifen Leinen aus der Medaille von 412. Geschrieben mit Schneckensaft.")
			await Game.note(A52.NEST_LINE)
			await voss_says("V. wie Vogelwart. Bei dem er einen Sommer gewohnt hat.")
			await narrate("[Auf den Bänken dreht man sich nach Feddersen um.]")
			Game.set_flag("hearing", 8)
		8:
			Game.remove_item("logbook_copy")
			await say("Eine Abschrift aus dem Beobachtungsbuch der Vogelwarte. Jeder Zug scheucht die Kolonie auf.")
			await say("Und in beiden Nächten ist sie aufgeflogen. Zweimal in der Nacht zum 9., zweimal um den 21.")
			await Game.say("feddersen", "Ich bestätige das. Vierzig Jahre, jeden Tag mit Uhrzeit.")
			await Game.say("feddersen", "Und Kasten 12 ist heute Nacht verlassen worden. Eine Sturmschwalbe lässt ihr Ei nicht ohne Grund allein.")
			await voss_says("Vögel als Zeugen.")
			Game.set_flag("hearing", 9)
			await narrate("[Voss' Hand auf dem Stein ist grünlich geworden.]")
			await final_choice()


## Schritt 6: das Licht der Spiegel fällt durch die Öffnung
func the_light() -> void:
	Game.set_flag("hearing", 6)
	await _light_comes()
	refresh()
	await voice("Wer hat Licht bestellt?")
	await Game.say("malin", "… Das ist meine Bake.")
	await voice("Dann sprechen wir heute bei vollem Licht.")


func final_choice() -> void:
	while true:
		var opts := ["Sie haben 412 getötet.", "V. sind Sie.", "Wo genau wurde der Zünder gefunden?"]
		var c: String = opts[await Game.choose(opts)]
		await say(c)
		if c.begins_with("Wo genau"):
			await win()
			return
		await voice("Das ist eine Anklage, Novize. Regel vier. Wollen Sie sie erheben?")
		await say("… Noch nicht.")


func win() -> void:
	await voss_says("In Ihrem Zimmer.")
	await say("Nicht in Kasten 12 der Vogelwarte?")
	await voss_says("Ich bin nie an diesen Kästen gewesen.")
	await _fade_stain(GREEN, BLUE, 1.5)
	await narrate("[Ihre Hand auf dem Stein ist blau geworden. Die Bänke werden unruhig.]")
	await say("Der Zünder lag bis heute Nacht in Kasten 12, in einer Dose. Die Dose habe ich eingestrichen.")
	await say("Halten Sie den Zünder ins Licht. … Nichts. Der war sauber. Und jetzt sehen Sie auf Ihre Hand.")
	await _show_hand()
	await voss_says("Dieser Gestank …")
	await say("Knoblauch. Der geht weg. Die Farbe nicht.")
	await voice("Purpur lügt nicht. Die Karte, Revisorin.")
	_voss_hand.rest(false)
	await voss.act(Martin3D.GESTURES["hip"], func(): _lay_down("purple_card", Vector2(-0.30, 0.22), 0.16, 12.0).name = "card")
	await narrate("[Voss legt ihre Karte auf den Stein. Regel drei.]")
	await _take_card()
	Game.add_item("purple_card")
	Game.set_flag("hearing_done")
	await say("Purpur.")
	await _lead_out()
	await narrate("[Der Posten führt Voss hinaus. Vor der Treppe bleibt sie stehen.]")
	await voss_says("Sie glauben, das war meine Idee, Novize? Fragen Sie unten, wer einen Stollen bestellt, der nie ankommen darf.")
	await _empty_hall()
	await narrate("[Der Saal leert sich.]")
	await voice("Sie bringen Dinge in Ordnung. Die Antenne. Stollen 7. Jetzt unsere Revision.")
	await voice("Kommen Sie herunter. Hier unten ist etwas, das in Ordnung gebracht werden muss. … Herr Kessler.")
	await say("Die Stimme kenne ich. Von meinem Band.")
	await Game.main.ui.fade_out(1.5)
	Game.set_flag("hearing", 0)
	_end_hearing()
	await Game.main.ui.big_text("Ende von Teil 2", 3.0)
	await Game.main.ui.fade_in(1.0)


## Nahansicht der Tafel: Martin geht erst an die Stufen heran; in der Anhörung liest er sie vom Stein aus
func _read_rules() -> void:
	if in_close_up():
		return
	var player: Martin3D = Game.main.player
	if step() == 0:
		if not await player.walk_to(find_hotspot("tablet")["walk"]):
			return
		await player.face(_things["tablet"]["center"])
	enter_close_up(Transform3D(Basis.IDENTITY, polar(TABLET[0], TABLET[1], TABLET[3])).looking_at(polar(TABLET[0], TABLET[2], TABLET[3])))
	if not Game.flag("hall_rules_read"):
		Game.set_flag("hall_rules_read")
		await say("Regel drei ist interessant. Regel vier weniger.")


## Martin nimmt die Hand aus der Mulde, legt den Beweis auf den Stein und die Hand zurück
func _hand_over() -> void:
	_martin_hand.rest(false)
	await Game.main.flush_gesture()
	await _martin_hand.rest(true)


## Das Licht der Spiegel: ein fahler Schimmer, dann in Sekunden taghell. Die Kamera sieht dabei zur Öffnung hinauf.
func _light_comes() -> void:
	if Game.fast:
		return
	var aim := camera.aim()
	var sound := AudioStreamPlayer.new()
	sound.stream = LIGHT_SOUND
	sound.finished.connect(sound.queue_free)
	add_child(sound)
	sound.play()
	_focus.position = CENTER + Vector3(0, 1.5, 0)
	camera.view(4.0, -9.0, 5.6)
	await Game.wait(1.4)
	# das helle Bild über das dunkle blenden, danach tauschen
	var over: Array[StandardMaterial3D] = []
	for m: StandardMaterial3D in _dark_textures:
		var o: StandardMaterial3D = m.duplicate()
		o.albedo_texture = _dark_textures[m][1]
		o.albedo_color = Color(1, 1, 1, 0)
		o.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.next_pass = o
		over.append(o)
	var opaque: Array = _dark_textures.keys().map(func(m): return m.albedo_color.a)
	var blend := func(k: float):
		for i in over.size():
			over[i].albedo_color.a = k * opaque[i]
		_shaft.set_shader_parameter("color", (DIM[1] as Color).lerp(FULL[1], k))
		_shaft.set_shader_parameter("strength", lerpf(DIM[2], FULL[2] * 1.25, k))
		_lamp.light_color = (DIM[3] as Color).lerp(FULL[3], k)
		_lamp.light_energy = lerpf(DIM[4], FULL[4], k)
		_env.ambient_light_energy = lerpf(DIM[5], FULL[5], k)
	await create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).tween_method(blend, 0.0, 1.0, 2.2).finished
	for m: StandardMaterial3D in _dark_textures:
		m.next_pass = null
	refresh()
	await Game.wait(1.2)
	_focus.position = CENTER
	camera.view(aim.x, aim.y, 3.9)
	await Game.wait(0.8)


## Voss' Hand von nahem: Aus Blau wird Purpur
func _show_hand() -> void:
	if Game.fast:
		_set_stain(PURPLE, 0.85)
		return
	var aim := camera.aim()
	_focus.position = Vector3(VOSS_PALM.x, VOSS_PALM.y - Room3DCamera.LOOK_AT_Y, VOSS_PALM.z)
	camera.view(28.0, 38.0, 0.95)
	await Game.wait(1.2)
	await _fade_stain(BLUE, PURPLE, 3.0)
	await Game.wait(1.0)
	_focus.position = CENTER
	camera.view(aim.x, aim.y, 3.9)
	await Game.wait(0.8)


func _take_card() -> void:
	var card := get_node_or_null("card")
	_martin_hand.rest(false)
	await Game.main.player.gesture("hip", func():
		Game.main.sounds.take()
		if card:
			card.hide())
	if card:
		card.queue_free()


## Der Posten holt Voss am Stein ab, beide gehen bis vor die Treppe
func _lead_out() -> void:
	var guard: Npc3D = npcs["guard"]
	await guard.set_sitting(false, true)
	guard.walk(PackedVector2Array([_flat(polar(-70.0, 3.5)), _flat(polar(-95.0, 2.3))]), 100.0)       # neben ihrem Weg
	_voss_hand.rest(false)
	await Game.wait(1.6)
	_focus.position = CENTER + Vector3(-1.2, 0, -0.6)
	camera.view(24.0, 8.0, 4.4)
	await voss.walk(PackedVector2Array([_flat(polar(-66.0, 2.9)), _flat(polar(DOOR, 4.0)), _flat(polar(DOOR, 6.4))]), -DOOR)
	await guard.walk(PackedVector2Array([_flat(polar(DOOR - 18.0, 3.9))]), DOOR + 180.0)


func _empty_hall() -> void:
	await Game.main.ui.fade_out(0.8)
	for who: String in npcs:
		npcs[who].hide()
	_focus.position = CENTER
	camera.view(0.0, 2.0, 4.6)
	await Game.main.ui.fade_in(0.8)


## Zurück zum leeren Saal am Tag
func _end_hearing() -> void:
	for who: String in npcs.keys():
		npcs[who].queue_free()
		npcs.erase(who)
	for item: String in _evidence:
		_evidence[item].queue_free()
	_evidence.clear()
	_martin_hand.queue_free()
	_martin_hand = null
	for hs in hotspots:
		hs["walk"] = floor_point(Vector3(walks[hs["id"]].x, 0, walks[hs["id"]].y))
	Game.main.player.position = floor_point(MARTIN_AT + Vector3(0.4, 0, 0))
	camera.target = Game.main.player
	camera.view(0.0, 4.0, 5.0)
	camera.snap()
	refresh()
