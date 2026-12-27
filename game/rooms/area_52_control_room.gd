extends Room
## Area 52: Leitstand oben im Leuchtturm (concept/area_52.md, „Leitstand“, „Licht für den Saal“). Anderthalb
## Bildschirme, Martin normal groß. Wendeltreppe links, die große Anzeige (Erde und 50.000 Punkte), Pult mit Malin,
## darüber die Tafel „Tage ohne Kessler-Ereignis“ (Nahansicht area_52_kessler_board) und das Klemmbrett mit dem
## Lichtplan, rechts die alte Leuchtfeuerlinse vor dem zugezogenen Vorhang.

var malin: Npc


func _init() -> void:
	asset_dir = "area_52_control_room"


func build() -> void:
	tint = Color(1.0, 1.0, 1.0)
	malin = add_npc("malin")
	hotspot("stairs", "Wendeltreppe", "none")
	hotspot("display", "Große Anzeige")
	hotspot("desk", "Steuerpult")
	hotspot("malin", "Schichtleiterin", "none")
	hotspot("board", "Tafel", "none")
	hotspot("plan", "Klemmbrett")
	hotspot("curtain", "Vorhang")
	hotspot("lens", "Leuchtfeuerlinse")
	set_verbs({"stairs": "go", "malin": "talk"})


func refresh() -> void:
	var hs = find_hotspot("malin")
	hs["area"] = Rect2(malin.position, malin.texture.get_size())


func display_name(hs: Dictionary) -> String:
	if hs["id"] == "malin" and Game.flag("malin_met"):
		return "Malin"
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
			await go("area_52_kessler_board")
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
			await talk_malin()
		"board":
			await go("area_52_kessler_board")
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
			await Game.say("malin", "Brauch ich nicht. Ich hab die Herde.")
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
		if c == "Bis später.":
			return
		await say(c)
		match c:
			"Was machen Sie hier?":
				await Game.say("malin", "Ich rechne Bahnen. Fünfzigtausend Satelliten, jeder mit einem Spiegel. Die Herde.")
				await Game.say("malin", "Ein paar Hundert machen eine Nacht taghell. Alle zusammen …")
				await Game.say("malin", "Aber das brauchen wir nie.")
			"Kessler-Ereignis?":
				await Game.say("malin", "Zwei Satelliten stoßen zusammen, die Trümmer treffen die nächsten, und immer so weiter. Am Ende ist der Himmel zu.")
				await Game.say("malin", "Heißt nach irgendeinem Kessler.")
				await say("Nie gehört.")
			"Worauf zielt die Probe?":
				await Game.say("malin", "Wir zielen nie auf Koordinaten. Immer auf die Bake. Dann kann sich keiner vertippen und eine Stadt treffen.")
				await say("Eine Stadt?")
				await Game.say("malin", "Mit zweihundert wird es nur hell. Wie ein Vormittag. Für mehr braucht man Purpur.")
				await Game.say("malin", "Die Probe läuft bei erstem Licht. Dann stehen die Satelliten schon in der Sonne und der Boden noch nicht.")
