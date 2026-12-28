extends Room3D
## Area 52: Vogelwarte (concept/area_52.md, „Vogelwarte“), der Hof an Feddersens Hütte; die Hütte bleibt zu. Vom Klippenweg führt
## der Pflasterweg herauf. Auf der Bank sitzt Feddersen neben dem Beobachtungsbuch (Nahansicht), rechts hängt die Wäsche in
## der Sonne (Nahansicht mit dem Leinenstreifen), vorn steht das Spektiv.
## Maße wie in kyphi-assets/rooms3d/build/yard.py.

const FEDDERSEN := "res://assets/characters/feddersen3d/feddersen.glb"
const LAUNDRY := preload("res://game/room3d/shaders/laundry.gdshader")
## Hütte: die Kamera bleibt davor
const HUT := AABB(Vector3(20.1, 2, -17.3), Vector3(4.8, 4.8, 3.45))
## Füße des sitzenden Vogelwarts (x, z) und sein Weg hinunter zum Klippenweg
const SEAT := Vector2(24.95, -13.27)
const WAY_DOWN: PackedVector2Array = [Vector2(25.4, -11.2), Vector2(26.7, -9.0), Vector2(27.3, -7.2)]
## Nahansichten: Kamera, Blickpunkt
const VIEWS := {
	"logbook": [Vector3(24.05, 4.02, -13.17), Vector3(24.05, 3.49, -13.5)],
	"strip": [Vector3(29.41, 4.98, -13.81), Vector3(29.334, 5.02, -14.465)],
}
## Mitte des Leinenstreifens, Drehung der Leine (Grad), Maße der Schrift
const STRIP_AT := Vector3(29.334, 5.030, -14.463)
const LINE_TURN := 6.74
const WRITING_WIDTH := 0.37
const PIXEL := 0.0004
const COLORS := [Color(0.30, 0.52, 0.20), Color(0.18, 0.32, 0.66), Color(0.42, 0.10, 0.42)]
## Seite mit den Störungen der letzten Wochen. Jeder Zug der Fahrtenanzeige steht hier zur selben Minute, dazu vier
## Störungen ohne Zug (Nacht zum 9., Nacht zum 21. und der Vormittag danach).
const PAGE := "Störung: Kolonie fliegt auf\n\n 5.   07:20\n 7.   16:45\n 9.   00:40   ?\n 9.   05:10   ?\n12.   09:05\n14.   13:30\n19.   18:10\n21.   01:15   ?\n21.   11:50   ?\n23.   08:50\n27.   11:15\n 2.   14:10\n\nAm Rand: „Ursache? Die Falken sind es nicht.“"

var feddersen: Npc3D
var _island := Island.new()
var _birds := Seabirds.new()
var _laundry := ShaderMaterial.new()
var _writing := Label3D.new()
## Hotspot, dessen Nahansicht offen ist
var _near := ""


func build() -> void:
	_island.setup(self)
	camera_box = AABB(Vector3(16.5, 1.0, -17.0), Vector3(17.0, 8.0, 14.5))
	camera.max_dist = 8.0
	camera.min_pitch = -12.0
	camera.solids = [HUT]
	# Pflasterweg, Wiese vor der Hütte, Hof innerhalb der Mauer bis vor die Wäscheleine, rechts zum Spektiv
	floor_poly = PackedVector2Array([
		Vector2(26.5, -7.4), Vector2(27.7, -7.4), Vector2(28.3, -8.5), Vector2(28.3, -9.5), Vector2(27.9, -9.75), Vector2(27.1, -9.75),
		Vector2(27.0, -10.3), Vector2(27.55, -10.75), Vector2(28.4, -11.4), Vector2(29.0, -12.3), Vector2(29.2, -13.3), Vector2(25.8, -13.3),
		Vector2(25.6, -12.7), Vector2(23.55, -12.7), Vector2(23.5, -13.15), Vector2(22.4, -13.15), Vector2(22.3, -12.9), Vector2(20.5, -12.9),
		Vector2(20.4, -12.6), Vector2(19.3, -12.5), Vector2(19.3, -11.0), Vector2(22.5, -9.7), Vector2(25.0, -8.7)])
	entries = {
		"": [_at(Vector2(26.0, -9.5)), 215.0, ""],
		"area_52_cliff_path": [_at(Vector2(26.0, -9.5)), 215.0, ""],
	}
	walks = {"path": Vector2(27.0, -7.6), "bucket": Vector2(22.1, -12.9), "door": Vector2(22.9, -13.1), "bench": Vector2(24.0, -12.7),
		"logbook": Vector2(24.05, -12.7), "feddersen": Vector2(23.9, -12.1), "line": Vector2(28.0, -13.2), "strip": Vector2(28.9, -13.0),
		"scope": Vector2(28.25, -9.2)}
	_env.ambient_light_color = Color(0.72, 0.84, 1.0)
	_env.ambient_light_energy = 0.75
	martin_light(Vector3.ZERO, 1.15, Color(1.0, 0.95, 0.84)).basis = Basis.looking_at(Island.SUN)
	_birds.position = Vector3(24, 2, -24)
	add_child(_birds)
	feddersen = add_npc3d("feddersen", FEDDERSEN, _at(SEAT), 0.0)
	feddersen.set_sitting(true)

	var cloth := _node("laundry")
	_laundry.shader = LAUNDRY
	_laundry.set_shader_parameter("albedo", (cloth.material_override as StandardMaterial3D).albedo_texture)
	cloth.material_override = _laundry
	add_click_area(cloth, "line")
	_writing.text = A52.NEST_LINE
	_writing.font_size = 44
	_writing.pixel_size = PIXEL
	_writing.width = WRITING_WIDTH / PIXEL
	_writing.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_writing.outline_size = 0
	_writing.position = STRIP_AT
	_writing.rotation_degrees.y = LINE_TURN
	add_child(_writing)

	hotspot("path", "Pfad zum Klippenweg", "none")
	hotspot("bucket", "Eimer")
	hotspot("door", "Grüne Tür")
	hotspot("bench", "Bank")
	hotspot("logbook", "Beobachtungsbuch", "none")
	hotspot("line", "Wäscheleine")
	hotspot("strip", "Leinenstreifen", "none")
	hotspot("scope", "Spektiv")
	hotspot("feddersen", "Vogelwart", "none")
	set_verbs({"path": "go", "feddersen": "talk"})
	containers = ["bench"]


func _at(p: Vector2) -> Vector3:
	return Vector3(p.x, ground(p), p.y)


func ground(p: Vector2) -> float:
	return _island.height(p)


func ground_normal(p: Vector2) -> Vector3:
	return _island.normal(p)


func refresh() -> void:
	(_things["line"]["body"] as StaticBody3D).collision_layer = 0      # reicht bis zum Boden; es gilt die Wäsche
	_show_strip(_near == "strip")


func _show_strip(on: bool) -> void:
	show_thing("strip", on)
	_writing.visible = on
	_writing.modulate = COLORS[-1] if Game.flag("strip_developed") else Color(COLORS[0], 0.0)


func is_active(hid: String) -> bool:
	return hid == _near if in_close_up() else hid != "strip"


func highlight(hid: String, on: bool) -> void:
	if hid == "line":
		_laundry.set_shader_parameter("glow", HIGHLIGHT if on else Color.TRANSPARENT)
	else:
		super(hid, on)


func place_player(from: String, pos = null) -> void:
	super(from, pos)
	camera.view(-6.0, 8.0, 5.0)
	camera.snap()


func display_name(hs: Dictionary) -> String:
	if hs["id"] == "feddersen" and Game.flag("feddersen_met"):
		return "Feddersen"
	return hs["name"]


func on_enter(_from: String) -> void:
	if not Game.flag("bird_station_seen"):
		Game.set_flag("bird_station_seen")
		await say("Eine Hütte, eine Bank, Wäsche in der Sonne. Und ein Mann, der aussieht, als wäre er mit der Insel geliefert worden.")


func look(hid: String) -> void:
	match hid:
		"path":
			await say("Der Pfad zurück zum Klippenweg.")
		"bucket":
			await say("Ein Eimer. Leer. Stinkt nach Knoblauch.")
		"door":
			await say("Die Tür der Hütte. Zu.")
		"bench":
			await say("Feddersens Bank. Daneben liegt sein Buch.")
		"logbook":
			await read_book()
		"line":
			await say("Jedes Stück hat ein F. Auf dem nassen Hemd ist es grün, daneben blau, auf den trockenen purpurn.")
			if not Game.flag("line_hint"):
				Game.set_flag("line_hint")
				await Game.say("feddersen", "Morgens hänge ich nichts raus. Vor zehn färbt die Sonne nicht.")
		"strip":
			await Game.note(A52.NEST_LINE)
		"scope":
			await say("Ein Spektiv aus Messing, auf die Kolonie gerichtet.")
		"feddersen":
			await say("Ein alter Mann mit weißem Bart. Seine Fingerspitzen sind purpurn.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"path":
			await go("area_52_cliff_path")
		"feddersen":
			await A52.talk_feddersen()
		"logbook":
			if in_close_up():
				await say("Aus dem Buch reißt Feddersen nichts heraus. Ich auch nicht.")
			else:
				await read_book()
		"scope":
			await narrate("[Im Spektiv: Hunderte Seeschwalben, jede mit einem schwarzen Käppchen. Sie sitzen und warten.]")
		"bucket":
			await say("Der riecht mir zu sehr.")
		"door":
			await say("Abgeschlossen.")
			await Game.say("feddersen", "Da drin ist nichts für Sie. Nur Vögel. Ausgestopfte.")
		"bench":
			await say("Das ist Feddersens Platz.")
		"line":
			await say("Fremde Wäsche lasse ich hängen.")
		"strip":
			leave_close_up()
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["feddersen", _]:
			if not await A52.give_feddersen(item):
				await Game.say("feddersen", "Damit kann ich nichts anfangen.")
		["line", "linen_strip"]:
			await develop_strip()
		["line", "linen_strip_written"]:
			await say("Die Schrift ist schon da. Purpurn, und sie bleibt.")
		["bucket", "sea_snail"]:
			await say("Den Eimer hat Feddersen schon genug parfümiert.")
		_:
			await super(hid, item)


## Nahansicht: Martin geht erst hin
func _look_closely(hid: String) -> bool:
	if not in_close_up():
		if not await (Game.main.player as Martin3D).walk_to(find_hotspot(hid)["walk"]):
			return false
		await (Game.main.player as Martin3D).face(_things[hid]["center"])
		_near = hid
		enter_close_up(Transform3D(Basis.IDENTITY, VIEWS[hid][0]).looking_at(VIEWS[hid][1]))
	return true


## Der Streifen kommt beim Verlassen wieder von der Leine
func leave_close_up() -> void:
	super()
	_near = ""
	refresh()


## Vierzig Jahre Einträge; die Seite mit den Störungen setzt das Spiel als Notiz
func read_book() -> void:
	if not await _look_closely("logbook"):
		return
	await Game.note(PAGE)
	if not Game.flag("logbook_seen"):
		Game.set_flag("logbook_seen")
		await say("Vierzig Jahre, jeden Tag mit Uhrzeit. Und eine Spalte nur für Störungen.")
	if Game.flag("trips_seen") and not Game.flag("logbook_compared"):
		Game.set_flag("logbook_compared")
		await say("Jeder Zug auf der Anzeige steht hier zur selben Minute. Auch meiner, um 14:10.")
		await say("Und vier Störungen ohne Zug. In der Nacht zum 9. und in der Nacht zum 21.")
		if Game.flag("summons_read"):
			await say("Am 9. ist 412 gestürzt. Am 21. ist Stollen 7 eingebrochen.")


## Leinenstreifen in die Sonne: Die Schrift von 412 erscheint, erst grün, dann blau, dann purpurn
func develop_strip() -> void:
	await Game.main.flush_gesture()
	_show_strip(true)
	await say("Eine Klammer dazu. Jetzt arbeitet die Sonne.")
	if not await _look_closely("strip"):
		_show_strip(false)
		return
	if not Game.fast:
		for c in COLORS:
			await create_tween().tween_property(_writing, "modulate", c, 1.6).finished
	Game.set_flag("strip_developed")
	Game.swap_item("linen_strip", "linen_strip_written")
	refresh()
	await Game.note(A52.NEST_LINE)
	await say("Erst grün, dann blau, dann purpurn. Wie Feddersens Wäsche.")
	await say("V. hat sechs Zünder bestellt. 412 hat einen behalten, als Beweis. Und dann ist er gefallen.")


## Feddersen steht auf und geht zu Kasten 12, Martin hinterher. Weiter in area_52_cliff_path.gd (on_enter)
func follow_feddersen() -> void:
	await feddersen.set_sitting(false, true)
	feddersen.walk(WAY_DOWN, 0.0)
	await Game.wait(3.0)
	await (Game.main.player as Martin3D).walk_to(_at(Vector2(25.7, -10.1)))
	while feddersen.walking:
		await get_tree().process_frame
	await go("area_52_cliff_path")
