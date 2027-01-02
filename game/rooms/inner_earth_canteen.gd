extends Room3D
## Innenerde: Kantine (concept/inner_earth.md, „Kantine“, „Essenslift“, „Gewicht der schwarzen Karte“). Hinten die Tür
## zur Terrasse, darüber die Uhr; links die Ausgabe mit der Liftluke (öffnet nur der Automat), davor der Automat mit
## Kartenschlitz und dunkler Menüanzeige und der kleine Tisch mit dem Gast, rechts die langen Tische mit dem Salz.
## Maße wie in kyphi-assets/rooms3d/inner_earth_canteen/scene.py.
##
## Der Gast wartet auf sein Leibgericht und bestellt erst, wenn Martin ihm sagt, dass es das heute gibt (Tafel in der
## Küche; ohne sie gelesen zu haben, kann Martin nur raten). Bestellungen laufen über
## das Liftmodell (Lift.order, Lift.run_order): Ist irgendwo eine Luke offen, wartet der Automat.
##
## guest_state: "" (wartet am Tisch, Karte vor sich), "ordered" (steht am Automaten), "eating" (isst am Tisch). Geht Martin
## hinaus, während der Gast isst, ist er danach fertig (guest_ate) und lässt sich wieder zum Bestellen bringen.

const KITCHEN := preload("res://game/rooms/inner_earth_kitchen.gd")
const GUEST := "res://assets/characters/guest3d/guest.glb"
const FLOORS: Array[String] = ["floor_1", "floor_2", "floor_3", "floor_4", "floor_5", "floor_6"]
const GUEST_SEAT := Vector3(-0.95, 0, 2.44)      # Füße, Blick zum Betrachter
## Vom Stuhl zum Automaten und weiter zur Ausgabe
const TO_SLOT: PackedVector2Array = [Vector2(-1.45, 2.42), Vector2(-1.75, 2.66)]
const SLOT_YAW := -143.0
const TO_HATCH: PackedVector2Array = [Vector2(-2.6, 2.95), Vector2(-3.85, 2.95)]
const HATCH_OPEN := -110.0                       # Grad
const GLASS_ALPHA := 0.22
## Platz des ersten Gegenstands auf der Ablage und Abstand zum nächsten
const SHELF := Vector3(-4.26, 0.98, 3.36)
const SHELF_STEP := 0.18
const SHELF_ICON := 0.16                         # m

var guest: Npc3D
var _shelf_icons := Node3D.new()
## guest_state, den die Figur gerade zeigt; _guest_acts: sie ist unterwegs, refresh() lässt sie in Ruhe
var _guest_shown := "?"
var _guest_acts := false


func build() -> void:
	camera_box = AABB(Vector3(-4.2, 0.25, 0.4), Vector3(8.4, 2.85, 7.8))
	camera.max_dist = 5.5
	camera.min_pitch = -14.0
	camera.solids.append(AABB(Vector3(-2.38, 0, 1.92), Vector3(0.56, 2.1, 0.56)))      # Automat
	for i in 6:
		clear_from_inside("pillar_%d" % (i + 1))
	mirror_in_floor(FLOORS, 0.80)
	# Gang zwischen den Tischreihen, Platz vor der Ausgabe; außen herum um Automat und kleinen Tisch
	floor_poly = PackedVector2Array([
		Vector2(-0.1, 0.6), Vector2(2.4, 0.6), Vector2(2.4, 1.9), Vector2(0.85, 1.9), Vector2(0.85, 7.9), Vector2(-0.8, 7.9),
		Vector2(-0.8, 4.75), Vector2(-2.5, 4.4), Vector2(-3.95, 4.4), Vector2(-3.95, 1.6), Vector2(-2.6, 1.6), Vector2(-2.6, 2.75),
		Vector2(-1.7, 2.75), Vector2(-1.7, 3.65), Vector2(0.2, 3.65), Vector2(0.2, 2.2), Vector2(-0.1, 1.9)])
	doors = {"door": 80.0}
	entries = {
		"": [Vector3(0.4, 0, 4.6), 200.0, ""],
		"inner_earth_station": [Vector3(0.6, 0, 0.9), 0.0, "door"],
	}
	walks = {"door": Vector2(0.75, 0.75), "clock": Vector2(0.5, 3.0), "hatch": Vector2(-3.75, 2.95), "slot": Vector2(-1.75, 2.75),
		"display": Vector2(-1.75, 2.8), "guest": Vector2(-0.85, 3.8), "guest_card": Vector2(-0.85, 3.8), "small_table": Vector2(-0.6, 3.75), "salt": Vector2(0.85, 3.05),
		"long_tables": Vector2(0.85, 3.6)}
	# warme Strahler, kühles Licht aus der Sternendecke
	martin_light(Vector3(-65, 20, 0), 0.5, Color(1.0, 0.90, 0.76))
	martin_light(Vector3(-25, -150, 0), 0.2, Color(0.72, 0.82, 1.0))
	guest = add_npc3d("guest", GUEST, GUEST_SEAT, 0.0)
	guest.lift_pause = Vector2(2.5, 6.0)
	add_child(_shelf_icons)
	for node in _with_mirror("tool_hatch_glass"):
		var m := node.material_override as StandardMaterial3D
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.albedo_color.a = GLASS_ALPHA
	hotspot("door", "Tür zur Terrasse", "hip")
	hotspot("hatch", "Ausgabe")
	hotspot("display", "Menüanzeige")
	hotspot("slot", "Kartenschlitz")
	hotspot("guest", "Gast", "none")
	hotspot("guest_card", "Schwarze Karte", "none")
	hotspot("small_table", "Kleiner Tisch")
	hotspot("long_tables", "Lange Tische")
	hotspot("salt", "Salzstreuer")
	hotspot("clock", "Uhr")
	add_parts("hatch", ["serving", "shelf", "tool_cabin"])
	add_parts("long_tables", ["table_left"])
	add_parts("door", ["door_frame"])
	add_parts("hatch", ["tool_hatch_glass"])
	set_verbs({"door": "go", "guest": "talk", "guest_card": "take", "salt": "take"})


func dish() -> String:
	return KITCHEN.DISH


func guest_state() -> String:
	return Game.value("guest_state", "")


func refresh() -> void:
	var tray: String = Game.value("canteen_tray", "")
	_show_tray(tray, Game.value("canteen_tray_card", ""))
	_swing_hatch(tray != "")
	show_part("tool_cabin", Lift.at() == "canteen")
	_show_shelf()
	show_thing("salt", is_active("salt"))
	if not _guest_acts and _guest_shown != guest_state():
		_show_guest()


## Tablett in der Kabine: "better", "standard", "rejected" (nur die Karte) oder "" (keins)
func _show_tray(tray: String, card: String) -> void:
	show_part("tool_tray", tray != "")
	show_part("tool_meal", tray in ["better", "standard"])
	show_part("tool_thermos", tray == "better")
	show_part("tool_card_grey", tray != "" and card == "id_card")
	show_part("tool_card_painted", tray != "" and card != "id_card")


func _swing_hatch(open: bool) -> void:
	for part in ["tool_hatch", "tool_hatch_glass"]:
		move_part(part, "rotation:y", deg_to_rad(HATCH_OPEN if open else 0.0), 0.4)


## Was der Automat aus der Kabine geräumt hat: die Ölflasche als Modell, alles andere als Bild
func _show_shelf() -> void:
	show_part("tool_shelf_oil", "walnut_oil" in shelf())
	for c in _shelf_icons.get_children():
		c.queue_free()
	var at := SHELF
	for item: String in shelf():
		if item == "walnut_oil":
			continue
		var s := Sprite3D.new()
		s.texture = Game.item_icon(item)
		s.pixel_size = SHELF_ICON / s.texture.get_height()
		s.rotation.y = PI / 2.0
		s.position = at + Vector3(0, SHELF_ICON / 2.0, 0)
		_shelf_icons.add_child(s)
		at.z -= SHELF_STEP


func _show_guest() -> void:
	_guest_shown = guest_state()
	var standing := _guest_shown == "ordered"
	if standing:
		guest.place(Vector3(TO_SLOT[-1].x, 0, TO_SLOT[-1].y), SLOT_YAW)
	else:
		guest.place(GUEST_SEAT, 0.0)
	guest.set_sitting(not standing)
	_show_guest_things()


## Karte oder Tablett auf dem kleinen Tisch, Löffel in der Hand; Martins Plätze beim Gast und am Automaten
func _show_guest_things() -> void:
	var state := guest_state()
	var eating := state == "eating"
	show_part("tool_guest_card", state == "")
	show_part("tool_guest_meal", eating)
	guest.parts["Guest_Spoon"].visible = eating
	guest.set_holding(eating)
	var standing := state == "ordered"
	walks["guest"] = Vector2(-2.3, 3.45) if standing else Vector2(-0.85, 3.8)
	walks["slot"] = Vector2(-2.6, 2.75) if standing else Vector2(-1.75, 2.75)
	for hs in hotspots:
		if hs["id"] in ["guest", "slot"]:
			hs["walk"] = floor_point(Vector3(walks[hs["id"]].x, 0, walks[hs["id"]].y))
	if _things.has("guest"):
		_things["guest"]["center"] = guest.position + Vector3(0, 1.3, 0)


## Der Gast steht auf, nimmt seine Karte mit und geht zum Automaten
func _guest_orders() -> void:
	_guest_acts = true
	_show_guest_things()
	await guest.set_sitting(false, true)
	await guest.walk(TO_SLOT, SLOT_YAW)
	_guest_shown = "ordered"
	_guest_acts = false
	_show_guest_things()


## Der Gast holt sein Tablett aus der Ausgabe; hinsetzen in der Blende
func _guest_fetches() -> void:
	_show_tray("better", "guest_card")
	_swing_hatch(true)
	await narrate("[Surren im Schacht. Nach einer Weile klappt die Ausgabe auf.]")
	await guest.walk(TO_HATCH, -90.0)
	await narrate("[Der Gast nimmt sein Tablett, mit Thermoskanne, und setzt sich wieder.]")
	await Game.main.ui.fade_out()
	_guest_acts = false
	refresh()
	await Game.main.ui.fade_in()


func is_active(hid: String) -> bool:
	if hid == "salt":
		return not Game.flag("took_salt")
	if hid == "guest_card":
		return guest_state() == ""       # sonst hat er sie mitgenommen
	return true


func on_enter(_from: String) -> void:
	if not Game.flag("canteen_seen"):
		Game.set_flag("canteen_seen")
		await say("Eine Kantine. Ein einziger Gast, und der sieht aus, als warte er schon länger.")


func look(hid: String) -> void:
	match hid:
		"door":
			await say("Die Tür zur Terrasse.")
		"hatch":
			if not shelf().is_empty():
				await narrate("[Auf der Ablage liegt: %s.]" % shelf_text())
				return
			match Game.value("canteen_tray", ""):
				"better":
					await say("Ein Tablett mit Essen, meiner Karte und einer Thermoskanne.")
				"standard":
					await say("Ein Tablett mit Essen und meiner Karte.")
				"rejected":
					await say("Auf dem Tablett liegt nur meine Karte.")
				_:
					await say("Die Ausgabe. Eine Liftluke mit Glasfenster, ohne Knöpfe. Die öffnet nur der Automat.")
		"display":
			await say("Die Menüanzeige. Dunkel, mit einem Sprung quer durchs Glas.")
		"slot":
			await say("Ein Kartenschlitz. Der Automat liest die Karte nicht, er reicht sie nur an den Koch weiter.")
		"guest":
			if guest_state() == "ordered":
				await say("Er steht am Automaten und wartet. Ungeduldig.")
			elif guest_state() == "eating":
				await say("Er isst. Zum ersten Mal sieht er beinahe zufrieden aus.")
			else:
				await say("Ein hagerer Herr mit Nickelbrille. Er hat eine schwarze Karte vor sich liegen.")
		"guest_card":
			await say("Eine schwarze Karte. Meine ist grau." if Game.has("id_card") else "Eine schwarze Karte. Eine echte.")
		"small_table":
			await say("Ein kleiner Tisch für zwei. Der zweite Stuhl ist frei, aber einladend wirkt er nicht.")
		"long_tables":
			await say("Lange Tische, leer. Abendbrot ist wohl vorbei. Oder noch nicht.")
		"salt":
			await say("Ein Salzstreuer.")
		"clock":
			await say("Fünf vor zwölf. Und hinter der Zwölf ist noch ein Strich. Wozu auch immer.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"door":
			if guest_state() == "eating":
				Game.set_flag("guest_ate")
				Game.set_flag("guest_state", "")
			await go("inner_earth_station", "door")
		"guest":
			await talk_guest()
		"hatch":
			await take_tray()
		"guest_card":
			await say("Er sitzt direkt davor. Das merkt er.")
		"salt":
			await take("salt", "Wer weiß, wofür man Salz noch braucht.")
		"slot":
			await say("Ohne Karte tut sich da nichts.")
		"display":
			await say("Die ist hin. Da hilft auch Klopfen nicht.")
		"small_table", "long_tables", "clock":
			await say("Das bringt mir nichts.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["slot", "id_card"], ["slot", "id_card_black"]:
			await order(item)
		["slot", _]:
			await say("Da passt nur eine Karte hinein.")
		["guest", "id_card"], ["guest", "id_card_black"]:
			await Game.say("guest", "Ihre Karte geht mich nichts an. Meine Sie übrigens auch nicht.")
		_:
			await super(hid, item)


func order(card: String) -> void:
	if Lift.pending():
		await say("Der Automat ist beschäftigt.")
		return
	if Game.value("canteen_tray", "") != "":
		await say("Erst nehme ich, was schon in der Ausgabe liegt.")
		return
	await Game.main.flush_gesture()
	Game.remove_item(card)
	Lift.order("martin", card)
	Game.main.sounds.event("automat")
	await narrate("[Der Automat schluckt die Karte und summt.]")
	await run_here()


## Läuft eine wartende Bestellung, solange Martin in der Kantine ist: der ganze Weg in einer Blende.
func run_here() -> void:
	var r := Lift.run_order()
	if r.is_empty():
		await narrate("[Hinter der Ausgabe tut sich nichts. Der Automat wartet auf den Lift.]")
		return
	if r["who"] == "guest":
		_guest_acts = true
		await _guest_fetches()
	else:
		await narrate("[Surren im Schacht. Nach einer Weile klappt die Ausgabe auf.]")
		refresh()
	if not r["cleared"].is_empty():
		await narrate("[Was in der Kabine lag, hat der Automat auf die Ablage gelegt: %s.]" % shelf_text())
	if r["result"] == "rejected":
		await say("Nur meine Karte, kein Essen. Der Koch hat sie abgelehnt.")


## Gegenstände, die der Automat aus der Kabine geräumt hat
func shelf() -> Array:
	return Game.value("canteen_shelf", [])


func shelf_text() -> String:
	return ", ".join(shelf().map(func(i): return Game.item_name(i)))


func take_tray() -> void:
	var tray: String = Game.value("canteen_tray", "")
	if tray == "" and shelf().is_empty():
		await say("Die Luke öffnet nur der Automat.")
		return
	await Game.main.flush_gesture(true)
	for item in shelf():
		Game.add_item(item)
	Game.set_flag("canteen_shelf", [])
	if tray != "":
		Game.add_item(Game.value("canteen_tray_card"))
		Game.set_flag("canteen_tray", "")
	refresh()
	match tray:
		"better":
			Game.add_item("thermos")
			Game.set_flag("better_menu")
			await say("Das bessere Menü. Mit Thermoskanne. Heißer Tee!")
			await say("Die Karte hat bestanden.")
		"standard":
			await say("%s. Riecht gar nicht schlecht." % dish())
		"rejected":
			await say("Das Gewicht stimmt nicht. Der Koch merkt so etwas.")


func talk_guest() -> void:
	guest.turn_to(Game.main.player.position)
	if guest_state() == "ordered":
		await Game.say("guest", "Wo bleibt der Lift? Irgendwo steht wieder eine Klappe offen. Eine Schlamperei ist das.")
		guest.turn_back()
		return
	if not Game.flag("guest_met"):
		Game.set_flag("guest_met")
		await say("Guten Tag.")
		await Game.say("guest", "Ob er gut wird, entscheidet sich, wenn ich weiß, was es gibt.")
	var today := "Heute gibt es %s." % dish()
	var opts := ["Worauf warten Sie?", "Heute gibt es Schnitzel.", today, "Heute gibt es Fischfrikadellen."]
	if guest_state() == "eating":
		await Game.say("guest", "Sie sehen doch, ich esse.")
		opts = ["Schmeckt es?", today]
	opts += ["Warum ist hier so wenig los?", "Was ist das für eine Karte?", "Auf Wiedersehen."]
	while true:
		var c: String = opts[await Game.choose(opts)]
		await say(c)
		if c == "Auf Wiedersehen.":
			return
		if c == today:
			if await _tell_dish():
				return
		elif c.begins_with("Heute gibt es"):
			await Game.say("guest", "Woher wollen Sie das wissen? Raten kann ich selbst.")
		elif c.begins_with("Worauf"):
			await Game.say("guest", "Auf mein Leibgericht, Linseneintopf mit Würstchen. Die Anzeige ist kaputt, und ich bestelle doch nicht blind.")
			await say("Warum sehen Sie nicht selbst nach?")
			await Game.say("guest", "Zwei Treppen, nur um eine Tafel zu lesen? Dafür gibt es eine Anzeige.")
		elif c.begins_with("Schmeckt"):
			await Game.say("guest", "Die Würstchen könnten heißer sein. Aber es ist Linseneintopf.")
		elif c.begins_with("Warum"):
			await Game.say("guest", "Die meisten sind nach Area 52 verlegt. Angeblich für den großen Tag. Geschrieben hat noch keiner.")
			await say("Was für ein großer Tag?")
			await Game.say("guest", "Eines Tages endet die Nacht, und dann bleibt es hell. So bringt man es uns bei Schwarz bei.")
			await say("Und wie soll das gehen?")
			await Game.say("guest", "Mit den Scheiben, nehme ich an. Fragen Sie jemanden in Purpur. Ich bin nur zum Essen hier.")
		elif c.begins_with("Was ist"):
			await Game.say("guest", "Die schwarze Karte ist eine höhere Stufe. Damit gibt es das bessere Menü, mit Tee. Und in Area 52 lässt einen der Posten vorbei.")
			if Game.has("id_card"):
				await Game.say("guest", "Ihre ist grau, nehme ich an.")


## Martin nennt das richtige Gericht: Der Gast bestellt, wenn Martin es weiß und Automat und Ausgabe frei sind;
## true, wenn er dafür aufsteht (dann endet das Gespräch)
func _tell_dish() -> bool:
	if guest_state() == "eating":
		await Game.say("guest", "Ja, sehr lecker.")
		return false
	if not Game.flag("dish_known"):
		await Game.say("guest", "Haben Sie das gelesen, oder raten Sie?")
		await say("Geraten.")
		return false
	# es gibt nur eine wartende Bestellung; eine zweite würde Martins Karte verschlucken
	if Lift.pending():
		await narrate("[Der Gast sieht zum Automaten. Dort steckt noch Martins Karte. Er bleibt sitzen.]")
		return false
	if Game.value("canteen_tray", "") != "":
		await narrate("[Der Gast sieht zur Ausgabe. Dort steht noch Martins Tablett. Er bleibt sitzen.]")
		return false
	if Game.flag("guest_ate"):
		await Game.say("guest", "Noch eine Portion? Warum eigentlich nicht.")
	else:
		await Game.say("guest", "%s? Das hätten Sie gleich sagen können!" % dish())
	Game.set_flag("guest_state", "ordered")
	Lift.order("guest", "")
	await _guest_orders()
	await narrate("[Der Gast steckt seine schwarze Karte in den Automaten.]")
	await run_here()
	return true
