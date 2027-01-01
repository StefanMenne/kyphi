extends Room3D
## ABC GmbH: Werkstatt (concept/abc_gmbh.md, „Werkstatt“). Links die Tür zum Werkstor und die Spüle unter den Glasbausteinen,
## hinten Kaffeeecke mit Becherstapel, Stahlregal mit dem Ladegerät und Ständerbohrmaschine, rechts Werkbank mit Gewebeband
## und Lochwand und die Tür zum Materiallager. Kowalke steht an der Werkbank, bis die Bohrung läuft (dann am Bohrplatz,
## Abc.kowalke_in_hall). Maße wie in kyphi-assets/rooms3d/abc_workshop/scene.py.

const CUPS := ["cup", "cup_water", "cup_clay", "cup_salt_water", "cup_lump"]
const KOWALKE := "res://assets/characters/kowalke3d/kowalke.glb"
const RIG_START := preload("res://assets/sounds/drill_rig_start.ogg")
## Kowalkes Platz an der Werkbank und seine Wege (x, z); hinter den Türen ist er nicht mehr zu sehen
const KOWALKE_AT := Vector2(1.95, 3.0)
const KOWALKE_YAW := -65.0
const TO_STORE: PackedVector2Array = [Vector2(1.6, 4.3), Vector2(2.4, 5.25), Vector2(3.95, 5.25)]
const TO_GATE: PackedVector2Array = [Vector2(1.5, 4.3), Vector2(-2.4, 5.0), Vector2(-3.95, 5.0)]
const FLOOR: PackedVector2Array = [Vector2(-2.3, 1.0), Vector2(2.0, 1.0), Vector2(2.0, 4.35), Vector2(2.95, 4.5), Vector2(2.95, 5.85),
	Vector2(-2.95, 5.85), Vector2(-2.95, 3.7), Vector2(-2.3, 3.6)]
## Lauffläche, solange Kowalke an der Werkbank steht
const FLOOR_KOWALKE: PackedVector2Array = [Vector2(-2.3, 1.0), Vector2(2.0, 1.0), Vector2(2.0, 2.2), Vector2(1.35, 2.5),
	Vector2(1.35, 3.5), Vector2(2.0, 3.75), Vector2(2.0, 4.35), Vector2(2.95, 4.5), Vector2(2.95, 5.85), Vector2(-2.95, 5.85),
	Vector2(-2.95, 3.7), Vector2(-2.3, 3.6)]

## So weit (Grad) schaut die Kamera an Martin vorbei, wenn Kowalke geht
const PAST_MARTIN := 22.0

var kowalke: Npc3D
var _sound := AudioStreamPlayer.new()


func build() -> void:
	camera_box = AABB(Vector3(-3.1, 0.25, 0.4), Vector3(6.2, 3.1, 5.75))      # vor den Spinden
	camera.max_dist = 5.0
	camera.min_pitch = -20.0
	floor_poly = FLOOR
	doors = {"door": -80.0, "store_door": 80.0}
	entries = {
		"": [Vector3(-0.6, 0, 4.2), 180.0, ""],
		"abc_station": [Vector3(-2.7, 0, 5.0), 90.0, "door"],
		"abc_store": [Vector3(2.7, 0, 5.25), -90.0, "store_door"],
	}
	walks = {"door": Vector2(-2.85, 5.05), "store_door": Vector2(2.85, 5.3), "kowalke": Vector2(0.85, 3.25), "sink": Vector2(-2.3, 2.15),
		"cups": Vector2(-1.2, 1.0), "coffee": Vector2(-1.9, 1.0), "charger": Vector2(0.3, 1.0), "duct_tape": Vector2(2.0, 1.86),
		"pegboard": Vector2(2.0, 2.0), "bench": Vector2(2.0, 2.0)}
	# Leuchtstofflampen, grünliches Licht aus den Glasbausteinen, Arbeitslampe über der Werkbank
	martin_light(Vector3(-65, 25, 0), 0.55, Color(1.0, 0.97, 0.90))
	martin_light(Vector3(-20, -90, 0), 0.25, Color(0.72, 0.95, 0.86))
	martin_lamp(Vector3(2.6, 1.9, 1.9), 0.35, 2.2, Color(1.0, 0.80, 0.52))
	kowalke = add_npc3d("kowalke", KOWALKE, Vector3(KOWALKE_AT.x, 0, KOWALKE_AT.y), KOWALKE_YAW)
	kowalke.set_holding(false)
	kowalke.parts["Kowalke_Hose"].hide()
	_sound.stream = RIG_START
	add_child(_sound)
	hotspot("door", "Tür zum Werkstor", "hip")
	hotspot("coffee", "Kaffeemaschine")
	hotspot("cups", "Becherstapel")
	hotspot("sink", "Spüle")
	hotspot("shelf", "Stahlregal")
	hotspot("charger", "Ladegerät")
	hotspot("pegboard", "Lochwand")
	hotspot("bench", "Werkbank")
	hotspot("duct_tape", "Gewebeband")
	hotspot("store_door", "Tür zum Materiallager", "hip")
	hotspot("kowalke", "Kowalke", "none")
	set_verbs({"door": "go", "store_door": "go", "kowalke": "talk", "cups": "take", "duct_tape": "take"})
	add_parts("charger", ["tool_battery"])
	add_parts("sink", ["sink_table"])
	add_parts("bench", ["vise"])
	for hid in ["shelf", "pegboard"]:
		add_niche(hid)


func refresh() -> void:
	var b := Abc.battery_state()
	show_part("tool_battery", b != "")
	show_part("tool_led_red", b == "charging")
	show_part("tool_led_green", b == "ready")
	show_thing("duct_tape", is_active("duct_tape"))
	_show_kowalke(not Abc.kowalke_in_hall())


func _show_kowalke(on: bool) -> void:
	kowalke.visible = on
	floor_poly = FLOOR_KOWALKE if on else FLOOR


func is_active(hid: String) -> bool:
	match hid:
		"kowalke":
			return kowalke.visible
		"duct_tape":
			return not Game.flag("took_duct_tape")
	return true


func on_enter(_from: String) -> void:
	if not Game.flag("abc_workshop_seen"):
		Game.set_flag("abc_workshop_seen")
		await say("Eine Werkstatt wie aus dem Lehrbuch. Und ein Werkmeister wie aus dem Lehrbuch.")


## Kowalke verlässt den Raum durch eine Tür, die Kamera schaut ihm an Martin vorbei nach
func _kowalke_leaves(route: PackedVector2Array, door: String) -> void:
	var to: Vector3 = _things[door]["center"] - Game.main.player.position
	var yaw := rad_to_deg(atan2(-to.x, -to.z))
	camera.view(yaw + signf(yaw) * PAST_MARTIN, 12.0, 3.0)
	await kowalke.walk(route.slice(0, 2), kowalke.rotation_degrees.y)
	await _open(door)
	await kowalke.walk(route.slice(2), kowalke.rotation_degrees.y)
	kowalke.hide()
	_swing(door, 0.0)


func _open(door: String) -> void:
	_swing(door, doors[door])
	await Game.wait(DOOR_TIME * 0.6)


## Kowalke geht ins Materiallager und kommt mit dem Schlauch zurück (Abc.give_kowalke)
func fetch_hose() -> void:
	var before := camera.aim()
	await _kowalke_leaves(TO_STORE, "store_door")
	Game.set_flag("hose_fetched")
	await Game.wait(2.0)
	kowalke.parts["Kowalke_Hose"].show()
	kowalke.set_holding(true)
	await _open("store_door")
	kowalke.show()
	var back := TO_STORE.slice(0, 2)
	back.reverse()
	await kowalke.walk(back.slice(0, 1), -90.0)
	_swing("store_door", 0.0)
	await kowalke.walk(back.slice(1) + PackedVector2Array([KOWALKE_AT]), KOWALKE_YAW)
	kowalke.turn_to(Game.main.player.position)
	camera.view(before.x, before.y, 3.0)
	await Game.wait(0.8)
	kowalke.parts["Kowalke_Hose"].hide()
	await kowalke.set_holding(false, 0.4)


## Kowalke geht mit dem Salz zur Bohrung, dann ist sie zu hören (Abc.give_kowalke)
func start_rig() -> void:
	await _kowalke_leaves(TO_GATE, "door")
	Game.set_flag("rig", "running")
	refresh()
	await Game.wait(1.5)
	if not Game.fast:
		_sound.play()


func look(hid: String) -> void:
	match hid:
		"door":
			await say("Die Tür zum Werkstor.")
		"coffee":
			await say("Zwei Kaffeemaschinen. Eine für Kaffee, eine für Notfälle.")
		"cups":
			await say("Ein Stapel Becher. Mehr, als hier Leute arbeiten.")
		"sink":
			await say("Eine Spüle. Das Wasser läuft.")
		"charger":
			match Abc.battery_state():
				"charging":
					await say("Mein Akku steckt im Ladegerät. Die Leuchte ist rot.")
				"ready":
					await say("Die Leuchte ist grün. Der Akku ist voll.")
				_:
					await say("Ein Ladegerät für Akkuwerkzeug. Dieselbe Bauart wie mein Akkuschrauber.")
		"shelf":
			await say("Werkzeugkoffer, Kisten, ein Ladegerät.")
		"pegboard":
			await say("Schraubenschlüssel, der Größe nach. Hier hat jemand Ordnung.")
		"bench":
			await say("Eine lange Werkbank mit Schraubstock.")
		"duct_tape":
			await say("Eine Rolle Gewebeband.")
		"store_door":
			await say("Die Tür zum Materiallager.")
		"kowalke":
			await say("Kowalke, der Werkmeister. Ein Bleistift hinter dem Ohr, einer in der Brusttasche.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"door":
			await go("abc_station", hid)
		"store_door":
			await go("abc_store", hid)
		"kowalke":
			kowalke.turn_to(Game.main.player.position)
			await Abc.talk_kowalke()
			kowalke.turn_back()
		"cups":
			await take_cup()
		"coffee":
			await say("Ich habe heute schon Kaffee gehabt. Glaube ich.")
		"sink":
			await say("Meine Hände sind sauber genug.")
		"charger":
			await use_charger()
		"duct_tape":
			await take_tape()
		"shelf", "bench", "pegboard":
			await say("Das ist Kowalkes Werkzeug. Das lasse ich hier.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["kowalke", _]:
			kowalke.turn_to(Game.main.player.position)
			if not await Abc.give_kowalke(item, self):
				await Game.say("kowalke", "Was soll ich damit?")
			kowalke.turn_back()
		["charger", "drill_battery"]:
			await Game.main.flush_gesture()
			Game.remove_item("drill_battery")
			Game.set_flag("battery_at", int(Game.value("abc_visits", 0)))
			refresh()
			await say("Passt. Die Leuchte ist rot. Das dauert.")
		["charger", _]:
			await say("Da passt nur ein Akku hinein.")
		["sink", "cup"]:
			if Game.has("cup_water"):
				await say("Einen Becher Wasser habe ich schon.")
				return
			await Game.main.flush_gesture()
			Game.swap_item("cup", "cup_water")
			await say("Ein Becher Wasser.")
		["sink", "cup_clay"], ["sink", "cup_lump"], ["sink", "cup_salt_water"], ["sink", "cup_water"]:
			await Game.main.flush_gesture()
			if Game.has("cup"):
				Game.remove_item(item)
				await say("Ausgekippt. Einen leeren Becher habe ich schon, den hier stelle ich zurück.")
			else:
				Game.swap_item(item, "cup")
				await say("Ausgekippt und ausgespült.")
		["cups", _] when item in CUPS:
			await Game.main.flush_gesture()
			Game.remove_item(item)
			await say("Zurück auf den Stapel.")
		_:
			await super(hid, item)


func take_cup() -> void:
	if Game.has("cup"):
		await say("Einen leeren Becher habe ich schon.")
		return
	await Game.main.flush_gesture(true)
	Game.add_item("cup")
	await say("Ein Becher.")


## Das Gewebeband gibt Kowalke erst frei, wenn er die leere Rolle hat (Abc.give_kowalke)
func take_tape() -> void:
	if Game.flag("tape_allowed"):
		await take("duct_tape", "Gewebeband. Kann man immer brauchen.")
	elif kowalke.visible:
		kowalke.turn_to(Game.main.player.position)
		await Abc.tape_rule()
		kowalke.turn_back()
	else:
		Game.set_flag("tape_wanted")
		await say("Nicht hinter Kowalkes Rücken.")


func use_charger() -> void:
	match Abc.battery_state():
		"charging":
			await say("Noch rot. Der braucht Zeit.")
		"ready":
			await Game.main.flush_gesture(true)
			Game.set_flag("battery_at", -1)
			Game.add_item("drill_battery_charged")
			refresh()
			await say("Voll geladen.")
		_:
			await say("Ohne Akku lädt es nichts.")
