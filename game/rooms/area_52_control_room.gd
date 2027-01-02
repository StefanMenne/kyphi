extends Room3D
## Area 52: Leitstand oben im Leuchtturm (concept/area_52.md, „Leitstand“, „Licht für den Saal“), die alte Lampenstube: rund und
## rundum verglast. In der Mitte die Leuchtfeuerlinse vor dem zugezogenen Vorhang, links vorn die Wendeltreppe, links hinten die große
## Anzeige (HerdDisplay), rechts Malins Pult. Sie tippt und dreht sich beim Reden samt Stuhl zu Martin. Über dem Pult die Tafel „Tage
## ohne Kessler-Ereignis“ (Nahansicht), das Gegenstück zur Tafel „Unfallfrei“ am Werkstor der ABC GmbH; die Null ist für Teil 3.
## Maße wie in kyphi-assets/rooms3d/area_52_control_room/scene.py.

const MALIN := "res://assets/characters/malin3d/malin.glb"
## Drehachse ihres Stuhls, Blickrichtung zum Pult (Grad), Füße vor der Achse (m)
const CHAIR := Vector3(2.778, 0, 5.097)
const DESK_YAW := 88.0
const FEET := 0.295
const CHAIR_SPEED := 2.6
const LENS := AABB(Vector3(-0.85, 0, 2.6), Vector3(1.7, 2.8, 2.25))
const DISPLAY := AABB(Vector3(-3.5, 0, 2.1), Vector3(1.7, 2.2, 1.2))
const DESK := AABB(Vector3(2.75, 0, 3.0), Vector3(2.0, 1.35, 4.2))
## Nahansicht der Tafel: Kamera, Blickpunkt
const BOARD_VIEW := [Vector3(3.30, 1.98, 5.52), Vector3(4.365, 1.98, 5.69)]

var malin: Npc3D
## Tastengeräusch, solange Malin tippt
var _keys: AudioStreamPlayer
var _chair: MeshInstance3D
var _chair_yaw := DESK_YAW


func build() -> void:
	camera_box = AABB(Vector3(-3.1, 0.25, 1.9), Vector3(6.2, 2.4, 6.6))
	camera.max_dist = 4.3
	camera.solids = [LENS, DISPLAY, DESK]
	camera.view(-8.0, 3.0, 4.2)
	# vor Linse und Vorhang, Anzeige, Treppenöffnung, Stuhl und Pult
	floor_poly = PackedVector2Array([Vector2(-0.95, 5.05), Vector2(0.95, 5.05), Vector2(1.65, 4.3), Vector2(1.65, 2.8), Vector2(2.3, 3.0),
		Vector2(2.1, 4.4), Vector2(2.1, 5.8), Vector2(2.4, 6.5), Vector2(2.75, 7.2), Vector2(2.9, 8.2), Vector2(1.6, 9.0), Vector2(0, 9.4), Vector2(-1.6, 9.0),
		Vector2(-2.3, 8.5), Vector2(-1.85, 7.4), Vector2(-1.85, 6.0), Vector2(-2.3, 5.45), Vector2(-3.7, 5.3), Vector2(-4.2, 4.6), Vector2(-3.2, 4.1),
		Vector2(-1.7, 3.1), Vector2(-1.7, 4.3)])
	entries = {
		"": [Vector3(-1.3, 0, 5.75), 110.0, ""],
		"area_52_cliff_path": [Vector3(-1.3, 0, 5.75), 110.0, ""],
	}
	walks = {"stairs": Vector2(-1.9, 6.7), "display": Vector2(-1.75, 4.0), "desk": Vector2(2.3, 6.3), "malin": Vector2(1.55, 5.75),
		"board": Vector2(2.1, 5.8), "plan": Vector2(2.4, 6.55), "curtain": Vector2(1.6, 4.1), "lens": Vector2(0.45, 5.05)}
	_env.ambient_light_color = Color(0.90, 0.95, 1.0)
	martin_light(Vector3(-38, -160, 0), 0.65, Color(1.0, 0.93, 0.80))
	martin_light(Vector3(-25, 150, 0), 0.4, Color(0.82, 0.92, 1.0))
	malin = add_npc3d("malin", MALIN, CHAIR, DESK_YAW, 0.94)
	malin.set_sitting(true)
	malin.set_typing(true, 0.0)
	_keys = Game.main.sounds.start_loop("keyboard", self)
	_chair = _node("tool_malin_chair")
	_turn_chair(DESK_YAW)
	hotspot("stairs", "Wendeltreppe", "none")
	hotspot("display", "Große Anzeige")
	hotspot("desk", "Steuerpult")
	hotspot("malin", "Schichtleiterin", "none")
	hotspot("board", "Tafel", "none")
	hotspot("plan", "Klemmbrett")
	hotspot("curtain", "Vorhang")
	hotspot("lens", "Leuchtfeuerlinse")
	set_verbs({"stairs": "go", "malin": "talk"})
	add_parts("stairs", ["stair_shaft", "stair_rail"])
	add_parts("display", ["display_screen"])
	add_parts("desk", ["desk_things", "screen_1", "screen_2", "screen_3", "cup", "malin_chair"])
	add_parts("board", ["days", "days_zero"])
	add_parts("curtain", ["curtain_rail"])
	add_parts("lens", ["lens_glass"])
	add_child(HerdDisplay.new(_node("tool_display_screen")))
	var glass := ShaderMaterial.new()
	glass.shader = preload("res://game/room3d/shaders/lens_glass.gdshader")
	_node("tool_lens_glass").material_override = glass


func refresh() -> void:
	show_part("tool_days", not Game.flag("kessler_zero"))
	show_part("tool_days_zero", Game.flag("kessler_zero"))


func is_active(hid: String) -> bool:
	return hid == "board" if in_close_up() else super(hid)


## Dreht Malin mit ihrem Stuhl um dessen Achse
func _turn_chair(yaw: float) -> void:
	_chair_yaw = yaw
	_chair.rotation.y = deg_to_rad(yaw)
	malin.place(CHAIR + Vector3(0, 0, FEET).rotated(Vector3.UP, deg_to_rad(yaw)), yaw)


## Vom Pult zu Martin oder zurück; vorher nimmt sie die Hände von den Tasten
func _face(yaw: float, typing: bool) -> void:
	if Game.fast:
		_turn_chair(yaw)
		malin.set_typing(typing, 0.0)
		return
	if not typing:
		malin.set_typing(false)
		Game.main.sounds.stop_loop(_keys)
	var turn := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	turn.tween_method(_turn_chair, _chair_yaw, yaw, absf(yaw - _chair_yaw) / rad_to_deg(CHAIR_SPEED) + 0.3)
	await turn.finished
	if typing:
		malin.set_typing(true)
		_keys = Game.main.sounds.start_loop("keyboard", self)


## Nahansicht der Tafel: Martin geht erst hin
func _read_board() -> void:
	if in_close_up():
		await say("Ein Zählwerk mit Klappziffern. Wie am Werkstor der ABC GmbH.")
		return
	var player: Martin3D = Game.main.player
	if not await player.walk_to(find_hotspot("board")["walk"]):
		return
	await player.face(_things["board"]["center"])
	enter_close_up(Transform3D(Basis.IDENTITY, BOARD_VIEW[0]).looking_at(BOARD_VIEW[1]))
	if not Game.flag("kessler_board_seen"):
		Game.set_flag("kessler_board_seen")
		await say("„Tage ohne Kessler-Ereignis: 1.204.“")
		await say("Kessler. Das bin doch ich.")


func display_name(hs: Dictionary) -> String:
	if hs["id"] == "malin" and Game.flag("malin_met"):
		return "Malin"
	if hs["id"] == "board" and in_close_up():
		return "Zählwerk"
	return hs["name"]


func on_enter(_from: String) -> void:
	if not Game.flag("a52_control_room_seen"):
		Game.set_flag("a52_control_room_seen")
		await say("Oben im Leuchtturm, wo früher die Lampe stand. Jetzt stehen hier Bildschirme.")


func look(hid: String) -> void:
	match hid:
		"stairs":
			await say("Die Wendeltreppe hinunter.")
		"display":
			await say("Die Erde. Und darum eine Wolke aus Punkten. Zehntausende.")
		"desk":
			await say("Ein Pult mit drei Monitoren. Bahnen, Zeiten, Zahlen.")
		"malin":
			await say("Eine junge Frau mit Zopf und Headset. Sie sieht aus, als liebe sie ihre Arbeit.")
		"board":
			await _read_board()
		"plan":
			Game.set_flag("plan_read")
			await Game.note("Lichtplan\n\nHeute: Probe bei erstem Licht.\n200 Spiegel.\nZiel: Bake.")
		"curtain":
			await say("Ein schwerer Vorhang zwischen Linse und Fenstern. Zugezogen.")
		"lens":
			await say("Die alte Leuchtfeuerlinse. Ringe aus Glasprismen in Messing, größer als ich.")
			await Game.say("malin", "Tagsüber bleibt der Vorhang zu. Sonst brennt uns die Sonne durch die Linse die Bude ab.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"stairs":
			await go("area_52_cliff_path")
		"malin":
			var to: Vector3 = Game.main.player.position - CHAIR
			var yaw := rad_to_deg(atan2(to.x, to.z))
			# über die Raumseite, nicht durch das Pult: von 88 Grad abwärts
			await _face(yaw if yaw < DESK_YAW else yaw - 360.0, false)
			await talk_malin()
			_face(DESK_YAW, true)
		"board":
			if in_close_up():
				await say("Das lasse ich lieber, wie es ist.")
			else:
				await _read_board()
		"plan":
			await look("plan")
		"display", "desk":
			await say("Finger weg von fremden Satelliten.")
		"curtain":
			await say("Ich will hier nichts abbrennen.")
		"lens":
			await say("Die ist schwerer als ein Auto.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["malin", "target_beacon"]:
			await Game.say("malin", "Meine Bake! Was machen Sie mit der? … Na ja. Solange sie heute früh irgendwo steht.")
		["malin", _]:
			await Game.say("malin", "Das brauche ich nicht. Ich habe ja die Herde.")
		_:
			await super(hid, item)


func talk_malin() -> void:
	if not Game.flag("malin_met"):
		Game.set_flag("malin_met")
		await say("Guten Tag.")
		await Game.say("malin", "Besuch! Malin, Schichtleitung. Vorsicht mit dem Kaffee, der steht neben fünfzigtausend Satelliten.")
	while true:
		var opts := ["Was machen Sie hier?", "Kessler-Ereignis?"]
		if Game.flag("plan_read"):
			opts.append("Worauf zielt die Probe?")
		opts.append("Bis später.")
		var c: String = opts[await Game.choose(opts)]
		await say(c)
		if c == "Bis später.":
			return
		match c:
			"Was machen Sie hier?":
				await Game.say("malin", "Ich rechne Bahnen. Fünfzigtausend Satelliten, jeder mit einem Spiegel. Die Herde.")
				await Game.say("malin", "Ein paar Hundert machen eine Nacht taghell. Alle zusammen …")
				await Game.say("malin", "Aber das brauchen wir nie.")
			"Kessler-Ereignis?":
				await Game.say("malin", "Zwei Satelliten stoßen zusammen, die Trümmer treffen die nächsten, und immer so weiter. Am Ende ist der Himmel zu.")
				await Game.say("malin", "Das ist nach irgendeinem Kessler benannt.")
				await say("Nie gehört.")
			"Worauf zielt die Probe?":
				await Game.say("malin", "Wir zielen nie auf Koordinaten. Immer auf die Bake. Dann kann sich keiner vertippen und eine Stadt treffen.")
				await say("Eine Stadt?")
				await Game.say("malin", "Mit zweihundert wird es nur hell. Wie ein Vormittag. Für mehr braucht man Purpur.")
				await Game.say("malin", "Die Probe läuft bei erstem Licht. Dann stehen die Satelliten schon in der Sonne und der Boden noch nicht.")
