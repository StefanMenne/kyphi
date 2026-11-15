extends Room
## ABC GmbH: Werkstatt (concept/abc_gmbh.md, „Werkstatt“). Anderthalb Bildschirme: Tür zum Werkstor (links),
## Kaffeeecke mit Spüle und Becherstapel, Stahlregal mit dem Ladegerät, verschlossene Tür in der Rückwand,
## Werkbank mit Gewebeband und Lochwand, Tür zum Materiallager (rechts). Kowalke steht vor der Werkbank, bis die
## Bohrung läuft (dann am Bohrplatz, Abc.kowalke_in_hall).

const CUPS := ["cup", "cup_water", "cup_clay", "cup_salt_water", "cup_lump"]

var kowalke: Npc


func _init() -> void:
	asset_dir = "abc_workshop"


func build() -> void:
	tint = Color(1.0, 0.98, 0.94)
	kowalke = add_npc("kowalke")
	hotspot("door", "Tür zum Werkstor", "none")
	hotspot("coffee", "Kaffeemaschine")
	hotspot("cups", "Becherstapel")
	hotspot("sink", "Spüle")
	hotspot("shelf", "Stahlregal")
	hotspot("charger", "Ladegerät")
	hotspot("back_door", "Grüne Tür")
	hotspot("pegboard", "Lochwand")
	hotspot("bench", "Werkbank")
	hotspot("tape", "Gewebeband")
	hotspot("store_door", "Tür zum Materiallager", "none")
	hotspot("kowalke", "Kowalke", "none")
	set_verbs({"door": "go", "store_door": "go", "kowalke": "talk", "cups": "take", "tape": "take"})


func refresh() -> void:
	var b := Abc.battery_state()
	layers["battery_charging"].visible = b == "charging"
	layers["battery_ready"].visible = b == "ready"
	layers["tape_taken"].visible = Game.flag("took_duct_tape")
	kowalke.visible = not Abc.kowalke_in_hall()
	var hs = find_hotspot("kowalke")
	hs["area"] = Rect2(kowalke.position, kowalke.texture.get_size())


func is_active(hid: String) -> bool:
	match hid:
		"kowalke":
			return kowalke.visible
		"tape":
			return not Game.flag("took_duct_tape")
	return true


func on_enter(_from: String) -> void:
	if not Game.flag("abc_workshop_seen"):
		Game.set_flag("abc_workshop_seen")
		await say("Eine Werkstatt wie aus dem Lehrbuch. Und ein Werkmeister wie aus dem Lehrbuch.")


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
		"back_door":
			await say("Eine grüne Stahltür in der Rückwand. Abgeschlossen.")
		"pegboard":
			await say("Schraubenschlüssel, der Größe nach. Hier hat jemand Ordnung.")
		"bench":
			await say("Eine lange Werkbank mit Schraubstock.")
		"tape":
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
			await go("abc_station")
		"store_door":
			await go("abc_store")
		"kowalke":
			await Abc.talk_kowalke()
		"cups":
			await take_cup()
		"coffee":
			await refuse("Ich habe heute schon Kaffee gehabt. Glaube ich.")
		"sink":
			await refuse("Meine Hände sind sauber genug.")
		"charger":
			await use_charger()
		"tape":
			await take("duct_tape", "Gewebeband. Kann man immer brauchen.")
		"back_door":
			await refuse("Abgeschlossen.")
			if kowalke.visible:
				await Game.say("kowalke", "Da ist nur das alte Kabellager. Abgeschlossen, seit der Schlüssel weg ist.")
		"shelf", "bench", "pegboard":
			await refuse("Das ist Kowalkes Werkzeug. Das lasse ich hier.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["kowalke", _]:
			if not await Abc.give_kowalke(item, self):
				await Game.say("kowalke", "Was soll ich damit?")
		["charger", "drill_battery"]:
			await Game.main.flush_gesture()
			Game.remove_item("drill_battery")
			Game.set_flag("battery_at", int(Game.value("abc_visits", 0)))
			refresh()
			await say("Passt. Die Leuchte ist rot. Das dauert.")
		["charger", _]:
			await refuse("Da passt nur ein Akku hinein.")
		["sink", "cup"]:
			if Game.has("cup_water"):
				await refuse("Einen Becher Wasser habe ich schon.")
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
		await refuse("Einen leeren Becher habe ich schon.")
		return
	await Game.main.flush_gesture()
	Game.add_item("cup")
	await say("Ein Becher.")


func use_charger() -> void:
	match Abc.battery_state():
		"charging":
			await refuse("Noch rot. Der braucht Zeit.")
		"ready":
			await Game.main.flush_gesture()
			Game.set_flag("battery_at", -1)
			Game.add_item("drill_battery_charged")
			refresh()
			await say("Voll geladen.")
		_:
			await refuse("Ohne Akku lädt es nichts.")
