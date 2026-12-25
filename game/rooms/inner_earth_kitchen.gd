extends Room3D
## Innenerde: Küche (concept/inner_earth.md, „Küche“ und „Öl hinausschmuggeln“). Links die Tür zum Bahnhof, hinten links
## die Liftluke mit den drei Knöpfen und der Anzeige, der Kühlschrank, der sie vom Herd aus verdeckt, Bord mit den
## Ölflaschen, Tafel mit dem Gericht des Tages, rechts Herd und Haube, davor der Koch.
## Maße wie in kyphi-assets/rooms3d/inner_earth_kitchen/scene.py.
##
## Regeln: Mit dem Walnussöl lässt der Koch Martin nicht hinaus. Die Liftluke öffnet Martin nur ohne Warnton, also
## wenn irgendwo anders schon eine Luke offen ist; dann tun die Knöpfe nichts, aber in die Kabine kann er etwas
## legen. Sind alle anderen Luken zu, piept es, der Koch dreht sich um, und Martin macht die Luke schnell wieder zu.

const HERE := "kitchen"
## Gericht des Tages; steht als Bild auf der Tafel (textures/board.jpg des Raums)
const DISH := "Linseneintopf mit Würstchen"
const COOK := "res://assets/characters/cook3d/cook.glb"
const FLOORS: Array[String] = ["floor_1", "floor_2", "floor_3", "floor_4", "floor_5", "floor_6"]
const DISPLAY := Vector3(-3.25, 1.785, 0.046)
const HATCH_OPEN := -110.0               # Grad
const GLASS_ALPHA := 0.22
## Suppe in den drei Töpfen: Mitte der Oberfläche
const SOUP: Array[Vector3] = [Vector3(3.93, 1.17, 1.38), Vector3(3.93, 1.12, 2.02), Vector3(3.93, 1.19, 2.72)]

## Ölflasche in Martins Hand: hängt am Hals nach unten
const OIL_GRIP := Transform3D(Vector3(1, 0, 0), Vector3(0, -1, 0), Vector3(0, 0, -1), Vector3(0, 0.34, 0.03))

var cook: Npc3D
var display := Label3D.new()


func build() -> void:
	camera_box = AABB(Vector3(-4.1, 0.25, 0.5), Vector3(8.2, 3.1, 5.5))
	camera.max_dist = 5.5
	camera.min_pitch = -14.0
	camera.solids.append(AABB(Vector3(-2.45, 0, 0), Vector3(1.1, 2.3, 1.47)))        # Kühlschrank
	camera.solids.append(AABB(Vector3(3.18, 2.06, 0.75), Vector3(1.22, 1.6, 2.65)))  # Haube
	camera.solids.append(AABB(Vector3(1.41, 2.98, 1.76), Vector3(3.0, 0.8, 0.68)))   # Kanal
	for i in 5:
		clear_from_inside("pillar_%d" % (i + 1))
	mirror_in_floor(FLOORS, 0.80)
	# frei zwischen Säulen links, Kühlschrank und Arbeitsfläche hinten, Koch und Tisch rechts, Geschirrregal vorn
	floor_poly = PackedVector2Array([
		Vector2(-3.7, 0.6), Vector2(-2.75, 0.6), Vector2(-2.75, 1.8), Vector2(-1.05, 1.8), Vector2(-1.05, 1.0), Vector2(2.45, 1.0),
		Vector2(2.45, 2.9), Vector2(3.35, 3.3), Vector2(3.35, 5.75), Vector2(-3.7, 5.75), Vector2(-3.7, 4.9), Vector2(-4.0, 4.5),
		Vector2(-4.0, 3.5), Vector2(-3.7, 3.1)])
	doors = {"door": 80.0}
	entries = {
		"": [Vector3(-0.6, 0, 3.8), 150.0, ""],
		"inner_earth_station": [Vector3(-3.5, 0, 4.0), 90.0, "door"],
	}
	walks = {"cook": Vector2(2.1, 2.85), "range": Vector2(2.45, 1.35), "pots": Vector2(2.45, 1.35), "hood": Vector2(2.35, 2.85),
		"duct": Vector2(1.2, 2.6), "door": Vector2(-3.85, 3.95), "hatch": Vector2(-3.2, 0.65), "cabin": Vector2(-3.2, 0.65),
		"buttons": Vector2(-2.85, 0.65), "display": Vector2(-3.2, 0.9), "fridge": Vector2(-1.9, 1.95), "plate_racks": Vector2(0.0, 5.7)}
	# helles Deckenlicht, warmer Schein der Haubenlampen
	martin_light(Vector3(-65, 20, 0), 0.6, Color(0.94, 1.0, 0.97))
	martin_light(Vector3(-20, -150, 0), 0.25, Color(1.0, 0.92, 0.8))
	martin_lamp(Vector3(3.6, 2.0, 2.2), 0.8, 2.4, Color(1.0, 0.80, 0.54))
	cook = add_npc3d("cook", COOK, Vector3(3.15, 0, 2.45), 90.0)
	cook.talk_hold = 2.0
	_show_glass()
	_setup_display()
	for at in SOUP:
		add_child(_steam(at))
	hotspot("door", "Tür zum Bahnhof", "hip")
	hotspot("cook", "Koch", "none")
	hotspot("hatch", "Liftluke")
	hotspot("cabin", "Kabine")
	hotspot("buttons", "Lift-Knöpfe")
	hotspot("display", "Anzeige")
	hotspot("fridge", "Kühlschrank")
	hotspot("board", "Tafel")
	hotspot("shelf", "Bord mit Ölflaschen")
	hotspot("walnut_oil", "Braune Flasche")
	hotspot("counter", "Arbeitsfläche")
	hotspot("range", "Herd")
	hotspot("pots", "Töpfe")
	hotspot("hood", "Abzugshaube")
	hotspot("duct", "Lüftungskanal")
	hotspot("plate_racks", "Geschirrregal")
	set_verbs({"door": "go", "cook": "talk", "walnut_oil": "take"})


## Fenster der Liftluke
func _show_glass() -> void:
	for node in _with_mirror("tool_hatch_glass"):
		var m := node.material_override as StandardMaterial3D
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.albedo_color.a = GLASS_ALPHA


func _setup_display() -> void:
	display.position = DISPLAY
	display.pixel_size = 0.001
	display.font_size = 44
	display.outline_size = 0
	display.line_spacing = -8
	display.modulate = Color(1.0, 0.45, 0.3)
	add_child(display)


## Dampf über einem Topf, die Haube zieht ihn ab
func _steam(at: Vector3) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.position = at
	p.amount = 14
	p.lifetime = 2.2
	p.preprocess = 2.2
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.08
	p.direction = Vector3.UP
	p.spread = 6.0
	p.gravity = Vector3(0, 0.08, 0)
	p.initial_velocity_min = 0.22
	p.initial_velocity_max = 0.32
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.5
	var g := Gradient.new()
	g.offsets = [0.0, 0.3, 1.0]
	g.colors = [Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0)]
	p.color_ramp = g
	var puff := QuadMesh.new()
	puff.size = Vector2(0.2, 0.2)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.vertex_color_use_as_albedo = true
	m.albedo_color = Color(1.0, 0.98, 0.94, 0.2)
	m.albedo_texture = SoftShadow._blob_texture()
	puff.material = m
	p.mesh = puff
	return p


func refresh() -> void:
	var open := Lift.is_open(HERE)
	for part in ["tool_hatch", "tool_hatch_glass"]:
		for node in _with_mirror(part):
			create_tween().set_trans(Tween.TRANS_SINE).tween_property(node, "rotation:y", deg_to_rad(HATCH_OPEN if open else 0.0), 0.4)
	show_part("tool_cabin", Lift.at() == HERE)
	show_part("tool_cabin_oil", Lift.at() == HERE and "walnut_oil" in Lift.contents())
	show_thing("walnut_oil", is_active("walnut_oil"))
	display.text = "" if Lift.ready() else "Nicht\nbetriebsbereit"


func is_active(hid: String) -> bool:
	match hid:
		"walnut_oil":
			return not Game.has("walnut_oil") and "walnut_oil" not in Lift.contents() and not Game.flag("walnut_oil_out")
		"cabin":
			return Lift.is_open(HERE)
	return true


func say_cook(text: String) -> void:
	await Game.say("cook", text)


func on_enter(_from: String) -> void:
	if not Game.flag("kitchen_seen"):
		Game.set_flag("kitchen_seen")
		await say_cook("Tür zu! Hier wird gekocht, nicht gelüftet.")
		await say("Ich wollte nur … gucken.")
		await say_cook("Gucken kostet nix. Raus geht nichts.")
	if not Lift.ready() and not Game.flag("cook_lift_rant"):
		Game.set_flag("cook_lift_rant")
		await say_cook("Und das Ding spinnt schon wieder. Sobald irgendwo eine Klappe offen ist, geht gar nichts mehr.")


func look(hid: String) -> void:
	match hid:
		"door":
			await say("Die Tür zum Bahnhof.")
		"cook":
			await say("Der Koch. Schöpfkelle, Geschirrtuch, schlechte Laune. Er hat nur Augen für seine Töpfe. Und für die Tür.")
		"hatch":
			if Lift.is_open(HERE):
				await say("Die Liftluke steht offen.")
			else:
				await say("Die Liftluke, wie in der Hydroponik. Hinten am anderen Ende der Küche, weit weg vom Herd.")
		"cabin":
			await look_cabin()
		"buttons":
			await say("Dieselben drei Knöpfe wie in der Hydroponik: Besteck, Blatt, Topf.")
		"display":
			if Lift.ready():
				await say("Eine Anzeige. Im Moment dunkel.")
			else:
				await say("„Nicht betriebsbereit“.")
		"fridge":
			await say("Ein Kühlschrank, raumhoch. Ich wette, da drin ist mehr Ordnung als in meinem.")
		"board":
			await say("Heute: %s." % DISH)
			Game.set_flag("dish_known")
		"shelf":
			await say("Speiseöle. Raps, Sonnenblume, Olive. Und eine braune Flasche: Walnussöl.")
		"walnut_oil":
			await say("Walnussöl. Das trocknet, anders als Olivenöl. Damit binden Maler seit Jahrhunderten Pigmente.")
		"counter":
			await say("Edelstahl, blitzblank.")
		"range", "pots":
			await say("Es blubbert und dampft. Riecht gar nicht schlecht.")
		"hood", "duct":
			await say("Die Haube saugt den Dampf in den gelben Kanal. Unten ein offener Gitterrost.")
		"plate_racks":
			await say("Geschirr für Hunderte. Und ein einziger Teller ist in Gebrauch.")
		_:
			await super(hid)


func look_cabin() -> void:
	if Lift.at() != HERE:
		await say("Hinter der Luke nur der leere Schacht.")
		return
	var c := Lift.contents()
	if c.is_empty():
		await say("Die Kabine ist leer.")
	else:
		await narrate("[In der Kabine: %s.]" % ", ".join(c.map(func(i): return Game.item_name(i))))


func use(hid: String) -> void:
	match hid:
		"door":
			await use_door()
		"cook":
			await talk_cook()
		"hatch":
			await toggle_hatch()
		"cabin":
			await take_contents()
		"buttons":
			await press_buttons()
		"walnut_oil":
			await take("walnut_oil", "Die braune Flasche nehme ich mit.")
		"fridge":
			await refuse("Der Koch sieht die Tür vom Herd aus. Und den Kühlschrank auch.")
		"range", "pots", "hood":
			await refuse("Da stehe ich dem Koch direkt auf den Füßen.")
		"display", "board", "counter", "shelf", "duct", "plate_racks":
			await refuse("Das bringt mir nichts.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match hid:
		"cabin", "hatch":
			if Lift.is_open(HERE) and Lift.at() == HERE:
				await put_item(item)
			elif hid == "hatch":
				await refuse("Erst muss die Luke auf.")
			else:
				await refuse("Da ist keine Kabine.")
		"cook":
			if item == "walnut_oil":
				await say_cook("Das ist meins. Stell es zurück.")
			else:
				await say_cook("Was soll ich damit? Ich koche.")
		_:
			await super(hid, item)


func use_door() -> void:
	# schon hinausgeschmuggeltes Öl bemerkt er nicht (die Flasche käme sonst nicht aufs Bord zurück)
	if Game.has("walnut_oil") and not Game.flag("walnut_oil_out"):
		await Game.main.flush_gesture()
		cook.turn_to(Game.main.player.position)
		await say_cook("Halt! Die Flasche bleibt hier. Das ist Küchenöl, kein Souvenir.")
		await say("Schon gut. Zurück aufs Bord.")
		cook.turn_to(find_hotspot("walnut_oil")["walk"])
		await put_back("walnut_oil", OIL_GRIP)
		cook.turn_back()
		if not Game.flag("oil_blocked"):
			Game.set_flag("oil_blocked")
			await say("Durch die Tür bekomme ich sie nicht. Er sieht die Tür vom Herd aus.")
		return
	await go("inner_earth_station", "door")


func toggle_hatch() -> void:
	await Game.main.flush_gesture()
	if Lift.is_open(HERE):
		Lift.close_hatch(HERE)
		refresh()
		await narrate("[Klack.]")
		var r := Lift.run_order()
		if not r.is_empty():
			refresh()
			await narrate("[Der Lift kommt mit Tablett und Karte. Der Koch wirft einen Blick auf die Karte und auf die Waage, kocht und schickt ihn wieder hinauf.]")
		return
	var warn := Lift.open_hatch(HERE)
	refresh()
	if warn:
		await narrate("[Ein schrilles Piepen.]")
		cook.turn_to(Game.main.player.position)
		await say_cook("Hey! Finger weg vom Lift!")
		Lift.close_hatch(HERE)
		refresh()
		await say("Bin schon weg.")
		cook.turn_back()
		if not Game.flag("kitchen_hatch_hint"):
			Game.set_flag("kitchen_hatch_hint")
			await say("Solange der Lift betriebsbereit ist, piept die Luke. Und er hört es.")
	elif not Game.flag("kitchen_hatch_silent"):
		Game.set_flag("kitchen_hatch_silent")
		await say("Kein Piepen. Weil oben schon eine Luke offen ist.")


func press_buttons() -> void:
	await Game.main.flush_gesture()
	if not Lift.ready():
		await refuse("Nichts. „Nicht betriebsbereit“.")
		return
	await say_cook("Finger weg vom Lift! Den bediene ich.")


func put_item(item: String) -> void:
	if item in Lift.TOO_BIG:
		await refuse("Passt nicht in die Kabine.")
		return
	await Game.main.flush_gesture()
	Game.remove_item(item)
	Lift.put(item)
	refresh()
	if item == "walnut_oil":
		await say("Das Öl reist allein. Ich hole es oben ab.")


func take_contents() -> void:
	if Lift.at() != HERE:
		await refuse("Da ist keine Kabine.")
		return
	var c := Lift.clear()
	if c.is_empty():
		await refuse("Die Kabine ist leer.")
		return
	await Game.main.flush_gesture()
	for item in c:
		Game.add_item(item)
	refresh()


func talk_cook() -> void:
	cook.turn_to(Game.main.player.position)
	await say("Was gibt es heute?")
	await say_cook("Steht an der Tafel. Lesen kann jeder.")
	while true:
		var opts := ["Was ist mit dem Lift?", "Darf ich mir etwas Öl leihen?", "Zieht die Haube gut?", "Prüfen Sie jede Karte?",
			"Wann haben Sie Feierabend?", "Auf Wiedersehen."]
		var c := await Game.choose(opts)
		await say(opts[c])
		match c:
			0:
				await say_cook("Der Lift spinnt, sobald irgendwo eine Klappe offen ist. Dann steht alles, und ich darf rennen.")
			1:
				await say_cook("Nein. Hier drin kannst du dran riechen, so viel du willst. Raus geht nichts.")
			2:
				await say_cook("Wenn die am Bahnhof die Schleuse verstellen, zieht die Haube nicht. Dann sehe ich meine eigenen Töpfe nicht.")
			3:
				await say_cook("Ich schaue mir jede Karte an. Und die Waage schaut mit.")
			4:
				await say_cook("Schichtende ist Mitternacht. Und Mitternacht kommt jeden Tag ein bisschen später.")
			_:
				break
	cook.turn_back()
