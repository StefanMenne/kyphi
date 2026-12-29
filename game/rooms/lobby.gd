extends Room3D
## Lobby: Frau Ackermann hinter dem Empfangstresen, Archivkartei, Depotschlüssel, Feuerzeug.
## Maße wie in kyphi-assets/rooms3d/lobby/scene.py.

const ACKERMANN := "res://assets/characters/ackermann3d/ackermann.glb"
const ACKERMANN_SIZE := 0.92             # das Modell hat Martins Größe
const FLOORS: Array[String] = ["floor_1", "floor_2", "floor_3", "floor_4", "floor_5", "floor_6", "floor_7", "floor_8", "floor_9"]

var ackermann: Npc3D


func build() -> void:
	camera_box = AABB(Vector3(-3.9, 0.25, 0.8), Vector3(7.8, 3.3, 6.5))
	camera.min_pitch = -12.0
	mirror_in_floor(FLOORS, 0.82)
	# frei zwischen Tresen und Kellertür links, Kartei hinten, Sofas und Portal rechts, Gerüst vorn
	floor_poly = PackedVector2Array([
		Vector2(-3.6, 0.9), Vector2(2.7, 0.9), Vector2(2.7, 2.65), Vector2(3.1, 3.5), Vector2(3.9, 3.7), Vector2(3.9, 4.9),
		Vector2(3.1, 5.1), Vector2(2.6, 5.9), Vector2(2.6, 6.7), Vector2(-1.85, 6.7), Vector2(-1.85, 2.6), Vector2(-3.6, 2.6)])
	doors = {"stairs_door": -80.0, "workshop_door": -80.0}
	entries = {
		"": [Vector3(0.6, 0, 4.4), -130.0, ""],
		"apartment": [Vector3(3.2, 0, 4.3), -90.0, ""],
		"depot": [Vector3(-3.2, 0, 1.75), 60.0, "stairs_door"],
		"workshop": [Vector3(2.1, 0, 1.3), -25.0, "workshop_door"],
	}
	walks = {"ackermann": Vector2(-1.85, 3.7), "counter": Vector2(-1.85, 3.7), "key_board": Vector2(-1.85, 4.45),
		"roster": Vector2(-2.6, 2.6), "portal": Vector2(3.6, 4.3), "stairs_door": Vector2(-3.55, 1.7),
		"painting": Vector2(2.6, 1.9)}
	# Morgensonne durch das Portal, warmer Schein der Deckenlampe und der Tischlampen, vorn etwas Tageslicht
	martin_light(Vector3(-32, 75, 0), 0.6, Color(1.0, 0.86, 0.64))
	martin_light(Vector3(-40, -25, 0), 0.35, Color(1.0, 0.95, 0.87))
	for z in [3.4, 5.6]:
		martin_lamp(Vector3(-2.7, 1.5, z), 0.35, 1.9, Color(1.0, 0.80, 0.52))
	ackermann = add_npc3d("ackermann", ACKERMANN, Vector3(-3.42, 0, 4.3), 90.0, ACKERMANN_SIZE)
	var flame := ackermann.parts["Ackermann_Flame"].get_surface_override_material(0) as StandardMaterial3D
	flame.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_update_hand()

	hotspot("covers", "Abdeckplanen")
	hotspot("covers2", "Abdeckplanen")
	hotspot("roster", "Dienstplan")
	hotspot("key_board", "Schlüsselbrett")
	hotspot("counter", "Empfangstresen", "none")
	hotspot("ackermann", "Frau Ackermann", "none")
	hotspot("archive", "Archivkartei")
	hotspot("glass_door", "Glastür zum öffentlichen Bereich")
	hotspot("workshop_door", "Tür zur Werkstatt", "hip")
	hotspot("portal", "Eingangsportal (nach Hause)", "none")
	hotspot("painting", "Gemälde")
	hotspot("stairs_door", "Tür zum Keller", "hip")
	add_parts("counter", ["counter_items"])
	add_parts("glass_door", ["glass_frame"])
	add_niche("key_board")
	set_verbs({"ackermann": "talk", "workshop_door": "go", "portal": "go", "stairs_door": "go", "glass_door": "go"})


func _process(_dt: float) -> void:
	_update_hand()


## In der Hand: das Feuerzeug, bis sie es Martin gibt; in der Szene davor kurz der Räucherkegel
func _update_hand() -> void:
	var cone := Game.flag("ack_holds_cone")
	var lighter := not cone and not Game.flag("lighter_given") and not Game.has("lighter")
	ackermann.set_holding(cone or lighter)
	ackermann.parts["Ackermann_Cone"].visible = cone
	ackermann.parts["Ackermann_Lighter"].visible = lighter
	ackermann.parts["Ackermann_Flame"].visible = lighter and ackermann.lifted() > 0.95


func ack(text: String, voice := "") -> void:
	await Game.say("ackermann", text, voice)


func look(hid: String) -> void:
	match hid:
		"covers", "covers2":
			await say("Abdeckplanen. Die Renovierung dauert länger als jede Restaurierung.")
		"roster":
			await Game.note("Dienstplan\n\nGesperrter Flügel: M. Kessler\nReinigung: montags")
			await say("Im gesperrten Flügel arbeite nur ich. Und die Reinigungsfirma kommt nur montags.")
		"key_board":
			await say("Das Schlüsselbrett. Es hängt hinter Frau Ackermann. Keine Chance.")
		"counter":
			await say("Der Empfangstresen. Darauf das Ausleihbuch: jeder Schlüssel, mit Datum und Uhrzeit.")
		"ackermann":
			if Game.flag("hair_secured"):
				await say("Langes graues Haar, hochgesteckt. Hm.")
			else:
				await say("Frau Ackermann. Streng, korrekt, und sie spielt ständig mit einem Feuerzeug.")
		"archive":
			await say("Die Archivkartei. Alphabetisch nach Nachlässen sortiert.")
		"glass_door":
			await say("Dahinter liegt der öffentliche Bereich des Museums.")
		"workshop_door":
			await say("Die Tür zur Werkstatt.")
		"portal":
			await say("Das Eingangsportal. Von hier bin ich in zwei Minuten zu Hause.")
		"painting":
			await say("Moderne Kunst. Nicht mein Fachgebiet.")
		"stairs_door":
			await say("Das Treppenhaus. Unten ist der Keller mit dem Depot.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"ackermann", "counter":
			ackermann.turn_to(Game.main.player.position)
			await talk()
			ackermann.turn_back()
		"key_board":
			await ack("Finger weg vom Schlüsselbrett, Herr Kessler.")
		"archive":
			await archive()
		"glass_door":
			await ack("Da drüben ist Publikumsverkehr, Herr Kessler. Und Sie werden am Altar gebraucht.", "ackermann/glass_door")
		"workshop_door":
			await go("workshop", "workshop_door")
		"portal":
			if Game.has("depot_key"):
				await ack("Herr Kessler. Der Depotschlüssel.")
				await ack("Ordnung muss sein.", "ackermann/key_return")
				return
			await go("apartment")
		"stairs_door":
			if Game.has("depot_key"):
				await go("depot", "stairs_door")
			else:
				await say("Abgeschlossen. Den Schlüssel hat Frau Ackermann.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	if hid == "stairs_door" and item == "depot_key":
		await use(hid)
	elif hid in ["ackermann", "counter"]:
		ackermann.turn_to(Game.main.player.position)
		match item:
			"depot_key":
				await return_key()
			"incense_cone":
				await give_cone()
			"index_card_revealed":
				await ask_key()
			"evidence_bag_hair":
				await say("Besser nicht. Noch nicht.")
			_:
				await ack("Was soll ich damit, Herr Kessler?")
		ackermann.turn_back()
	else:
		await super(hid, item)


func archive() -> void:
	if not Game.flag("recording_heard"):
		await say("Die Archivkartei. Gerade suche ich nichts.")
	elif Game.flag("took_index_card"):
		await say("Zwischen „Hofmann, Sammlung“ und „Holtz, Grafik“ fehlt immer noch Hollmann.")
	else:
		await say("Hofmann, Sammlung … Holtz, Grafik. Dazwischen fehlt eine Karte.")
		await say("Hollmann fehlt. … Ich nehme die nächste Karte. Holtz.", "martin/hollmann_missing")
		await take("index_card")


func talk() -> void:
	if not Game.flag("greeted"):
		Game.set_flag("greeted")
		await ack("Guten Morgen, Herr Kessler.")
	while true:
		var opts := []
		var keys := []
		if Game.flag("hair_secured") and not Game.flag("asked_evening"):
			opts.append("Wo waren Sie gestern Abend?")
			keys.append("evening")
		if Game.has("depot_key"):
			opts.append("Hier ist der Depotschlüssel zurück.")
			keys.append("return")
		elif Game.flag("recording_heard") and not Game.flag("box_emptied"):
			opts.append("Ich brauche den Depotschlüssel.")
			keys.append("key")
		if Game.flag("took_incense_cone") and not Game.has("lighter"):
			opts.append("Haben Sie Feuer?")
			keys.append("fire")
		opts.append("Ach, nichts.")
		keys.append("bye")
		var k: String = keys[await Game.choose(opts)]
		match k:
			"evening":
				Game.set_flag("asked_evening")
				await say("Wo waren Sie gestern Abend, Frau Ackermann?")
				await ack("Ich bin um 17 Uhr zu Hause. Ich habe einen Kater, der wartet nicht.", "ackermann/home_at_five")
			"return":
				await say("Hier ist der Depotschlüssel zurück.")
				await return_key()
			"key":
				await ask_key()
			"fire":
				await ask_fire()
			"bye":
				await say("Ach, nichts.")
				return


func ask_key() -> void:
	await say("Ich brauche den Depotschlüssel.")
	await ack("Ich muss das eintragen, Herr Kessler. Ordnung muss sein.", "ackermann/key_log")
	if not Game.has("index_card_revealed"):
		await ack("Welche Inventarnummer?")
		await say("Die … habe ich gerade nicht im Kopf.")
		await ack("Ohne Nummer kein Schlüssel, Herr Kessler.")
		return
	await say("D-0912. Hollmann, Nachlass.")
	await ack("D-0912. Eingetragen. Hier, der Schlüssel. Und Sie bringen ihn zurück, Herr Kessler.")
	await Game.main.flush_gesture(true)
	Game.add_item("depot_key")
	if not Game.flag("asked_fingers"):
		Game.set_flag("asked_fingers")
		await ack("Was haben Sie denn da an den Fingern?", "ackermann/fingers")
		await say("Wissenschaft.", "martin/science")


func return_key() -> void:
	await Game.main.flush_gesture()
	Game.remove_item("depot_key")
	await ack("Ordnung muss sein.", "ackermann/key_return")


func ask_fire() -> void:
	await say("Haben Sie Feuer?", "martin/got_fire")
	if Game.flag("asked_fire"):
		await ack("Für den Adventskranz, Herr Kessler.", "ackermann/advent_wreath_again")
		return
	Game.set_flag("asked_fire")
	await ack("Ich rauche nicht.", "ackermann/no_smoking")
	await say("Und das Feuerzeug in Ihrer Hand?", "martin/lighter_in_hand")
	await ack("Das ist für den Adventskranz.", "ackermann/advent_wreath")
	await say("Wir haben keinen Adventskranz.", "martin/no_advent_wreath")
	await ack("Noch nicht. Ordnung muss sein.", "ackermann/not_yet")


## Kapitel 6a: Der Räucherkegel macht sie weich.
func give_cone() -> void:
	if Game.has("lighter"):
		await ack("Den hatten Sie mir schon gezeigt, Herr Kessler.")
		return
	await Game.main.flush_gesture()
	Game.set_flag("ack_holds_cone")
	await Game.wait(0.6)
	await ack("Ein Räucherkegel … So einen hatte meine Mutter immer im Räuchermännchen. Weihnachten, die ganze Wohnung hat danach gerochen.", "ackermann/incense_memory")
	Game.set_flag("ack_holds_cone", false)
	await ack("Hier. Nehmen Sie beides.")
	Game.main.sounds.take()
	Game.add_item("lighter")
	Game.set_flag("lighter_given")
	await ack("Aber nicht hier in der Lobby. Und Sie haben das nicht von mir.", "ackermann/not_from_me")
