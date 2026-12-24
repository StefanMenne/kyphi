class_name SaveMenu
extends RefCounted
## Menüs „Spiel speichern“ und „Spiel laden“ mit festen Plätzen. „Fortsetzen“ im Titelmenü nimmt dagegen den
## automatischen Spielstand (Game.AUTO), den jeder Raumwechsel überschreibt.

const SLOTS := 6
## Ort je Raum, wie er auf dem Speicherplatz steht
const PLACES := {
	"apartment": "Wohnung",
	"lobby": "Museum, Lobby",
	"workshop": "Museum, Werkstatt",
	"altar_room": "Museum, Altarraum",
	"depot": "Museum, Depot",
	"museum_station": "Museum, Bahnhof",
	"train_cabin": "Im Zug",
	"antarctica_platform": "Antarktis, Bahnsteig",
	"antarctica_control_room": "Antarktis, Kontrollraum",
	"antarctica_observation": "Antarktis, Kuppel",
	"antarctica_airlock": "Antarktis, Schleuse",
	"antarctica_antenna": "Antarktis, Antenne",
	"inner_earth_station": "Innenerde, Bahnhof",
	"inner_earth_hydroponics": "Innenerde, Hydroponik",
	"inner_earth_lift_hatch": "Innenerde, Liftluke",
	"inner_earth_air_shaft": "Innenerde, Luftschacht",
	"inner_earth_machine_room": "Innenerde, Maschinenraum",
	"inner_earth_slip_ring": "Innenerde, Antrieb",
	"inner_earth_kitchen": "Innenerde, Küche",
	"inner_earth_canteen": "Innenerde, Kantine",
	"inner_earth_disc_hall": "Innenerde, Scheibenhalle",
	"inner_earth_time_chamber": "Innenerde, Zeitkammer",
	"abc_station": "ABC GmbH, Werkstor",
	"abc_safety_board": "ABC GmbH, Unfalltafel",
	"abc_blast_plan": "ABC GmbH, Sprengplan",
	"abc_ledger": "ABC GmbH, Sprengstoffbuch",
	"abc_workshop": "ABC GmbH, Werkstatt",
	"abc_store": "ABC GmbH, Materiallager",
	"abc_payroll_office": "ABC GmbH, Lohnbüro",
	"abc_manager_office": "ABC GmbH, Brenners Büro",
	"abc_machine_hall": "ABC GmbH, Maschinenhalle",
	"abc_chamber": "ABC GmbH, Stollen 7",
	"abc_rig_panel": "ABC GmbH, Bohrwagen",
	"abc_photo": "ABC GmbH, Foto",
	"area_52_station": "Area 52, Bahnhof",
	"area_52_cliff_path": "Area 52, Klippenweg",
	"area_52_bay": "Area 52, Purpurbucht",
	"area_52_tide_pool": "Area 52, Gezeitentümpel",
	"area_52_bird_station": "Area 52, Vogelwarte",
	"area_52_logbook": "Area 52, Beobachtungsbuch",
	"area_52_linen_strip": "Area 52, Leinenstreifen",
	"area_52_guest_house": "Area 52, Gästehaus",
	"area_52_summons": "Area 52, Vorladung",
	"area_52_room_6": "Area 52, Zimmer 6",
	"area_52_nest_box": "Area 52, Nistkasten",
	"area_52_hall": "Area 52, Saal des Lichts",
	"area_52_hall_rules": "Area 52, Saalordnung",
	"area_52_control_room": "Area 52, Leitstand",
	"area_52_kessler_board": "Area 52, Kessler-Tafel",
	"area_52_trip_board": "Area 52, Fahrtenanzeige",
}

var main: Node


func _init(owner_main: Node) -> void:
	main = owner_main


static func slot_name(slot: int) -> String:
	return "slot_%d" % slot


static func any_saved() -> bool:
	return range(1, SLOTS + 1).any(func(slot): return Game.has_save(slot_name(slot)))


func show_save(back: Callable) -> void:
	var entries := []
	for slot in range(1, SLOTS + 1):
		entries.append([_label(slot), _pick_save.bind(slot, back)])
	entries.append(["Zurück", back])
	main.ui.show_menu(entries)


## title: aus dem Titelmenü geöffnet
func show_load(back: Callable, title := false) -> void:
	var entries := []
	for slot in range(1, SLOTS + 1):
		if Game.has_save(slot_name(slot)):
			entries.append([_label(slot), main.load_game.bind(slot_name(slot))])
	entries.append(["Zurück", back])
	main.ui.show_menu(entries, title)


func _pick_save(slot: int, back: Callable) -> void:
	if Game.has_save(slot_name(slot)):
		main.ui.show_menu([
			["Platz %d überschreiben" % slot, _save.bind(slot, back)],
			["Abbrechen", show_save.bind(back)],
		])
	else:
		_save(slot, back)


## Danach wieder die Plätze zeigen: Der neue Eintrag ist die Bestätigung.
func _save(slot: int, back: Callable) -> void:
	Game.save_game(slot_name(slot))
	show_save(back)


func _label(slot: int) -> String:
	var data := Game.read_save(slot_name(slot))
	if data.is_empty():
		return "%d   – leer –" % slot
	return "%d   %s   %s" % [slot, PLACES.get(data["room"], data["room"]), data["saved_at"]]
