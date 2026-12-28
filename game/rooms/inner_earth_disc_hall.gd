extends Room3D
## Innenerde: Scheibenhalle (concept/inner_earth.md, „Scheibenhalle“). Ein Podest hoch an der Wand einer riesigen runden Halle, davor der Ring
## aus 72 Scheiben (DiscRing). Im Vorbau die Stahltür zurück zur Wetterschleuse und die Zeitkammer: Das Fenster zeigt sie als Nahansicht,
## die Holztür mit purpurnem Kartenleser bleibt vorerst zu (Teil 3).

const FLOORS: Array[String] = ["floor_1", "floor_2"]
const CHAMBER_VIEW := [Vector3(-2.5, 1.75, -0.45), Vector3(-2.2, 1.28, -5.0)]      # Kamera, Blickpunkt
const IN_CHAMBER := ["pendulum", "dial", "display", "main_switch"]
const GLASS := 0.10                 # Deckkraft der Scheibe im Fenster
const SWING_TIME := 4.1             # s, Schwingung des Pendels (4 m Länge)
const SWING := 14.0                 # Grad
const PRECESSION := 0.02            # rad/s, viel schneller als in Wirklichkeit, damit man es merkt
## Ansichten: Drehung, Neigung, Abstand. WIDE gilt beim ersten Betreten von WIDE_AT aus, Martin ist darin ganz klein
const WIDE := [128.0, 3.0, 15.0]
const WIDE_AT := Vector3(4.6, 0.6, 5.2)
const VIEW := [112.0, 8.0, 8.0]
const KIOSK := AABB(Vector3(-6.2, -4, -8), Vector3(12.4, 9.4, 8.3))

var _ring: DiscRing
var _hum := AudioStreamPlayer.new()


func build() -> void:
	# die Kamera darf neben und vor dem Podest schweben
	camera_box = AABB(Vector3(-18, 0.25, -6.5), Vector3(36, 7.75, 25))
	camera.solids = [KIOSK]
	camera.far = 2200.0
	camera.max_dist = 16.0
	camera.min_pitch = -25.0
	camera.view(VIEW[0], VIEW[1], VIEW[2])
	floor_poly = PackedVector2Array([
		Vector2(-4.3, 0.55), Vector2(4.3, 0.55), Vector2(4.3, 0.95), Vector2(4.85, 0.95), Vector2(4.85, 3.9), Vector2(-4.85, 3.9),
		Vector2(-4.85, 0.95), Vector2(-4.3, 0.95)])
	doors = {"exit_door": -80.0}
	entries = {
		"": [Vector3(1.6, 0, 2.6), -30.0, ""],
		"inner_earth_station": [Vector3(3.0, 0, 0.9), 0.0, "exit_door"],
	}
	walks = {"exit_door": Vector2(2.95, 0.75), "window": Vector2(-2.6, 0.75), "chamber_door": Vector2(0.3, 0.65), "card_reader": Vector2(-0.5, 0.65),
		"sigil": Vector2(0.2, 1.3), "discs": Vector2(-1.5, 3.85), "railing": Vector2(0.8, 3.85)}
	for hid in IN_CHAMBER:
		walks[hid] = walks["window"]
	martin_light(Vector3(-50, 170, 0), 0.55, Color(0.62, 0.80, 1.0))
	martin_light(Vector3(-55, 10, 0), 0.35, Color(0.85, 0.93, 1.0))
	martin_lamp(Vector3(-2.6, 1.8, 0.3), 1.6, 4.0, Color(1.0, 0.72, 0.38))
	martin_lamp(Vector3(-0.5, 1.4, 0.4), 0.8, 1.8, Color(0.62, 0.25, 1.0))
	var glass := _node("tool_glass").material_override as StandardMaterial3D
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(0.7, 0.85, 1.0, GLASS)
	_ring = DiscRing.new(self)
	add_child(_ring)
	_add_disc_node()
	var hum: AudioStreamOggVorbis = preload("res://assets/sounds/disc_hum.ogg")
	hum.loop = true
	_hum.stream = hum
	_hum.volume_db = -14.0
	_hum.autoplay = not Game.fast
	add_child(_hum)
	hotspot("exit_door", "Stahltür", "hip")
	hotspot("window", "Fenster", "none")
	hotspot("chamber_door", "Holztür")
	hotspot("card_reader", "Kartenleser")
	hotspot("sigil", "Zeichen")
	hotspot("discs", "Scheiben", "none")
	hotspot("pendulum", "Pendel", "none")
	hotspot("dial", "Zifferblatt", "none")
	hotspot("display", "Anzeige", "none")
	hotspot("main_switch", "Hauptschalter", "none")
	add_parts("window", ["tool_glass"])
	add_parts("exit_door", ["exit_frame"])
	add_parts("window", IN_CHAMBER)
	set_verbs({"exit_door": "go"})


## Knoten zum Hotspot der Scheiben: legt nur fest, wohin Martin blickt; angeklickt werden sie in hotspot_at()
func _add_disc_node() -> void:
	var slab := BoxMesh.new()
	slab.size = Vector3.ONE
	var node := MeshInstance3D.new()
	node.name = "discs"
	node.mesh = slab
	node.position = Vector3(-30, 10, 60)
	node.hide()
	_model.add_child(node)


func is_active(hid: String) -> bool:
	return (hid in IN_CHAMBER) == in_close_up() and super(hid)


func hotspot_at(mouse: Vector2) -> Variant:
	var hs = super(mouse)
	var from := camera.global_position
	var dir := camera.ray(mouse)
	if hs != null or in_close_up() or KIOSK.intersects_ray(from, dir) != null or _on_podium(from, dir) or not DiscRing.hit(from, dir):
		return hs
	return find_hotspot("discs")


## Zeigt der Sehstrahl auf den Boden des Podests?
func _on_podium(from: Vector3, dir: Vector3) -> bool:
	if dir.y >= 0.0:
		return false
	var p := from - dir * from.y / dir.y
	return absf(p.x) < 5.3 and p.z > 0.0 and p.z < 4.4


## Kein Boden neben dem Podest und in der Höhe
func walk_target(mouse: Vector2) -> Variant:
	return super(mouse) if _on_podium(camera.global_position, camera.ray(mouse)) else null


func highlight(hid: String, on: bool) -> void:
	if hid == "discs":
		_ring.highlight(on)
	else:
		super(hid, on)


## Beim ersten Mal beginnt der Raum in der weiten Ansicht, sonst spränge die Kamera nach dem Einblenden
func place_player(from: String, pos = null) -> void:
	super(from, pos)
	if not Game.flag("disc_hall_seen"):
		var eye := Node3D.new()
		eye.position = WIDE_AT
		add_child(eye)
		camera.target = eye
		camera.view(WIDE[0], WIDE[1], WIDE[2])
		camera.snap()


func on_enter(_from: String) -> void:
	if not Game.flag("disc_hall_seen"):
		Game.set_flag("disc_hall_seen")
		await say("Scheiben. Jede so hoch wie der Eiffelturm. Und sie drehen sich.")
		camera.target = Game.main.player
		camera.view(VIEW[0], VIEW[1], VIEW[2])


func _process(dt: float) -> void:
	super(dt)
	var t := Time.get_ticks_msec() / 1000.0
	var plane := Basis(Vector3.UP, 0.6 + t * PRECESSION)
	_node("tool_pendulum").basis = plane * Basis(Vector3.BACK, deg_to_rad(SWING) * sin(t * TAU / SWING_TIME)) * plane.inverse()


func look(hid: String) -> void:
	match hid:
		"exit_door":
			await say("Die Tür, durch die ich gekommen bin. Dahinter die Schleuse.")
		"window":
			await look_window()
		"chamber_door":
			await say("Eine Holztür. Wer baut in so eine Halle eine Holztür? Jemand mit Sinn für Feierlichkeit.")
		"card_reader":
			await say("Ein Kartenleser. Der Schlitz leuchtet purpur.")
		"sigil":
			await say("Dasselbe Zeichen wie überall hier. Nur mit Licht dahinter.")
		"discs":
			await say("Stahlscheiben auf einer Welle, dicht an dicht, einmal rundherum. Die Ränder flimmern blau.")
			await say("Ein Kreisel. Ein sehr großer Kreisel.")
			if Game.flag("machine_room_seen"):
				await say("Nur eine steht still. Das muss Scheibe 3 sein.")
		"pendulum":
			await say("Ein Foucault-Pendel. Es zeigt, wie sich die Erde unter ihm dreht.")
		"dial":
			await say("Ein Zifferblatt für das Pendel. Es liest die Erde ab wie eine Uhr.")
		"display":
			await look_display()
		"main_switch":
			await say("„Hauptschalter.“ Rot, groß und hinter dickem Glas. Natürlich.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"exit_door":
			await go("inner_earth_station", "exit_door")
		"window":
			await look_window()
		"chamber_door":
			await say("Verschlossen. Ohne Karte rührt sich da nichts.")
		"card_reader":
			await say("Er will eine Karte.")
		"discs", "sigil":
			await say("Viel zu weit weg. Zum Glück.")
		"pendulum", "dial", "display", "main_switch":
			await say("Da komme ich nicht heran. Das Glas ist fingerdick.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["card_reader", "id_card"], ["chamber_door", "id_card"]:
			await say("Der Leser blinkt kurz und bleibt purpur. Grau ist hier zu wenig.")
		["card_reader", "id_card_black"], ["chamber_door", "id_card_black"]:
			await say("Nichts. Selbst Schwarz reicht hier nicht. Das Licht ist purpur.")
		_:
			await super(hid, item)


## Blick durchs Fenster in die Zeitkammer (Nahansicht)
func look_window() -> void:
	enter_close_up(Transform3D(Basis.IDENTITY, CHAMBER_VIEW[0]).looking_at(CHAMBER_VIEW[1]))
	if not Game.flag("time_chamber_seen"):
		Game.set_flag("time_chamber_seen")
		await say("Ein Foucault-Pendel. Es zeigt, wie sich die Erde unter ihm dreht.")
		await look_display()


func look_display() -> void:
	await say("„Tageslänge heute: 86.400,0064 Sekunden. Summe seit Beginn: plus siebenundvierzig Sekunden.“")
	await say("Plus? Seit wann werden Tage länger?")
	if not Game.flag("braking_known"):
		Game.set_flag("braking_known")
		await say("Die Scheiben. Ein Kreisel, so groß, dass er die Erde bremst.")
		await say("Sechs Millisekunden am Tag. Das merkt oben keiner. Noch nicht.")
