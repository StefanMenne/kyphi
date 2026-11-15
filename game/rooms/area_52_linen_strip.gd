extends Room
## Area 52: der Leinenstreifen an der Wäscheleine (Vollbild ohne Martin). Beim ersten Mal erscheint in der Sonne die
## Schrift von 412, erst grün, dann blau, dann purpurn; das Spiel setzt sie als Text über das Bild. Danach ist der
## Streifen beschrieben (linen_strip_written). Klick führt zurück zur Vogelwarte.

const COLORS := [Color(0.35, 0.6, 0.25), Color(0.2, 0.35, 0.7), Color(0.45, 0.12, 0.45)]

var writing := Label.new()


func _init() -> void:
	asset_dir = "area_52_linen_strip"
	show_player = false


func build() -> void:
	var ls := LabelSettings.new()
	ls.font_size = 34
	ls.font_color = Color(0, 0, 0, 0)
	writing.label_settings = ls
	writing.position = Vector2(150, 230)
	writing.size = Vector2(1040, 260)
	writing.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	writing.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	writing.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	writing.text = A52.NEST_LINE
	add_child(writing)
	hotspot("back", "Zurück", "none")
	hotspot("strip", "Leinenstreifen", "none")
	set_verbs({"back": "go"})


func refresh() -> void:
	if Game.flag("strip_developed"):
		writing.label_settings.font_color = COLORS[2]


func on_enter(_from: String) -> void:
	if Game.flag("strip_developed") or not Game.has("linen_strip"):
		return
	for c in COLORS:
		if not Game.fast:
			var t := create_tween()
			t.tween_property(writing.label_settings, "font_color", c, 1.6)
			await t.finished
	Game.set_flag("strip_developed")
	Game.swap_item("linen_strip", "linen_strip_written")
	await Game.note(A52.NEST_LINE)
	await say("Erst grün, dann blau, dann purpurn. Wie Feddersens Wäsche.")
	await say("V. hat sechs Zünder bestellt. 412 hat einen behalten, als Beweis. Und dann ist er gefallen.")


func look(hid: String) -> void:
	match hid:
		"strip":
			if Game.flag("strip_developed"):
				await Game.note(A52.NEST_LINE)
			else:
				await say("Ein leerer Streifen Leinen in der Sonne.")
		"back":
			await go("area_52_bird_station")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"back", "strip":
			await go("area_52_bird_station")
		_:
			await super(hid)
