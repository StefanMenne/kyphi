class_name Sounds
extends Node
## Geräusche, die es in jedem Raum gibt: Schritte, Türen, Nehmen, Bedienung und Hintergrund, dazu kurze Ereignisse
## (event). Aufwendigere Geräusche einzelner Räume (Pumpe, Schreibmaschine) spielen die Räume selbst. Dazu die beiden Lautstärken aus dem Pausenmenü.
## Dateien: assets/sounds/common/<name>_<n>.ogg, mehrere Fassungen je Geräusch;
## ambience/<name>.ogg läuft in Schleife.

const DIR := "res://assets/sounds/"
const SETTINGS := "settings.cfg"
## Lautstärken im Menü: Name -> Audio-Bus
const BUSES := {"Geräusche": &"Sounds", "Sprache": &"Voice"}
const LEVELS := [1.0, 0.75, 0.5, 0.25, 0.0]

## Räume mit anderem Boden als Stein
const FLOORS := {
	"apartment": "wood", "abc_payroll_office": "wood", "abc_manager_office": "wood",
	"area_52_guest_house": "wood", "area_52_room_6": "wood", "area_52_control_room": "wood",
	"lobby": "tiles", "inner_earth_kitchen": "tiles",
	"antarctica_antenna": "snow",
	"area_52_cliff_path": "grass", "area_52_bay": "grass", "area_52_bird_station": "grass",
}
## Räume mit Stahltüren; sonst Holz
const STEEL := ["museum_station", "antarctica_platform", "antarctica_control_room", "antarctica_airlock",
	"inner_earth_station", "inner_earth_hydroponics", "inner_earth_machine_room", "inner_earth_kitchen",
	"inner_earth_canteen", "inner_earth_disc_hall", "abc_store", "abc_machine_hall"]
## einzelne Stahltüren in Räumen mit Holztüren
const STEEL_DOORS := ["steel_door", "store_door", "gate"]
## Hintergrund je Raum. Räume mit eigenem Dauergeräusch (Zug, Scheibenhalle, Luftschacht) fehlen.
const AMBIENCE := {
	"apartment": "apartment",
	"lobby": "museum", "workshop": "museum", "altar_room": "museum", "depot": "museum",
	"museum_station": "station", "inner_earth_station": "station", "area_52_station": "station",
	"area_52_hall": "station",
	"antarctica_platform": "storm_inside", "antarctica_observation": "storm_inside",
	"antarctica_airlock": "storm_inside", "antarctica_antenna": "storm",
	"antarctica_control_room": "control_room", "area_52_control_room": "control_room",
	"inner_earth_hydroponics": "hydroponics",
	"inner_earth_kitchen": "kitchen", "inner_earth_canteen": "kitchen",
	"inner_earth_machine_room": "machines",
	"abc_station": "mine", "abc_store": "mine", "abc_machine_hall": "mine", "abc_chamber": "mine",
	"abc_workshop": "office", "abc_payroll_office": "office", "abc_manager_office": "office",
	"area_52_cliff_path": "island", "area_52_bird_station": "island",
	"area_52_bay": "bay",
	"area_52_guest_house": "guest_house", "area_52_room_6": "guest_house",
}
## Pegel (dB). Alle Aufnahmen sind gleich ausgesteuert, leise werden sie hier.
const STEP_DB := -13.0
const DOOR_DB := -8.0
const TAKE_DB := -6.0
const EVENT_DB := -8.0
const LOOP_DB := -12.0
const UI_DB := -12.0
const AMBIENCE_DB := -17.0
const DUCK_DB := -6.0          # Hintergrund, solange jemand spricht
const FADE := 1.2              # s, Überblenden des Hintergrunds

var levels := {"Geräusche": 1.0, "Sprache": 1.0}

var _voice: AudioStreamPlayer
var _once := AudioStreamPlayer.new()
var _ambience := AudioStreamPlayer.new()
var _ambience_name := ""
var _duck := 0.0
var _variants := {}          # Name -> Array[AudioStream]
var _last := {}              # Name -> zuletzt gespielte Fassung


func _init(voice: AudioStreamPlayer) -> void:
	_voice = voice
	for bus: StringName in BUSES.values():
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	voice.bus = &"Voice"
	_once.stream = AudioStreamPolyphonic.new()
	_once.bus = &"Sounds"
	_ambience.bus = &"Sounds"
	add_child(_once)
	add_child(_ambience)


func _ready() -> void:
	# Die Räume spielen ihre Geräusche mit eigenen Playern: alle auf den Bus für Geräusche
	get_tree().node_added.connect(_route)
	var cfg := ConfigFile.new()
	if cfg.load(_settings_path()) == OK:
		for n: String in levels:
			levels[n] = clampf(float(cfg.get_value("sound", n, 1.0)), 0.0, 1.0)
	_apply_levels()
	_once.play()


func _route(n: Node) -> void:
	if (n is AudioStreamPlayer or n is AudioStreamPlayer3D or n is VideoStreamPlayer) and n.bus == &"Master":
		n.bus = &"Sounds"


func _process(dt: float) -> void:
	_duck = move_toward(_duck, DUCK_DB if _voice.playing else 0.0, 20.0 * dt)
	_ambience.volume_db = AMBIENCE_DB + _duck


# Einzelne Geräusche

func step(room_id: String) -> void:
	play("common/step_" + FLOORS.get(room_id, "stone"), STEP_DB)


## Schritt auf einer Leitersprosse
func rung() -> void:
	play("common/step_tiles", STEP_DB)


func door(room_id: String, door_name: String, open: bool) -> void:
	var kind := "steel" if room_id in STEEL or door_name in STEEL_DOORS else "wood"
	play("common/door_%s_%s" % [kind, "open" if open else "close"], DOOR_DB)


func take() -> void:
	play("common/take", TAKE_DB)


func click() -> void:
	play("common/click", UI_DB)


## Kurzes Ereignis in einem Raum: assets/sounds/common/<name>_<n>.ogg
func event(event_name: String) -> void:
	play("common/" + event_name, EVENT_DB)


## Dauergeräusch, solange etwas läuft: common/<name>.ogg in Schleife. Gehört zu owner_node und endet mit stop_loop() oder
## mit ihm.
func start_loop(event_name: String, owner_node: Node) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.volume_db = LOOP_DB
	owner_node.add_child(p)
	var path := DIR + "common/%s.ogg" % event_name
	if not Game.fast and ResourceLoader.exists(path):
		var stream: AudioStreamOggVorbis = load(path)
		stream.loop = true
		p.stream = stream
		p.play()
	return p


func stop_loop(p: AudioStreamPlayer) -> void:
	_fade_out(p, 0.25)


## Eine zufällige Fassung, nie zweimal dieselbe nacheinander, leicht verändert
func play(sound: String, db: float) -> void:
	if Game.fast:
		return
	var all := _load_variants(sound)
	if all.is_empty():
		return
	var i := randi() % all.size()
	if i == _last.get(sound, -1):
		i = (i + 1) % all.size()
	_last[sound] = i
	var playback: AudioStreamPlaybackPolyphonic = _once.get_stream_playback()
	playback.play_stream(all[i], 0.0, db + randf_range(-1.5, 1.5), randf_range(0.96, 1.04))


func _load_variants(sound: String) -> Array:
	if not _variants.has(sound):
		var all := []
		while ResourceLoader.exists("%s%s_%d.ogg" % [DIR, sound, all.size() + 1]):
			all.append(load("%s%s_%d.ogg" % [DIR, sound, all.size() + 1]))
		_variants[sound] = all
	return _variants[sound]


# Hintergrund

## Hintergrund des Raums; bleibt er gleich, läuft er ohne Unterbrechung weiter. "" = still (Titelmenü)
func enter_room(room_id: String) -> void:
	var want: String = AMBIENCE.get(room_id, "")
	if Game.fast or want == _ambience_name:
		return
	_ambience_name = want
	_fade_out(_ambience)
	_ambience = AudioStreamPlayer.new()
	_ambience.bus = &"Sounds"
	add_child(_ambience)
	var path := DIR + "ambience/%s.ogg" % want
	if want == "" or not ResourceLoader.exists(path):
		return
	var stream: AudioStreamOggVorbis = load(path)
	stream.loop = true
	_ambience.stream = stream
	_ambience.volume_linear = 0.0
	_ambience.play(randf() * stream.get_length())
	_duck = -40.0            # blendet über _process ein


func _fade_out(p: AudioStreamPlayer, time := FADE) -> void:
	var t := p.create_tween()
	t.tween_property(p, "volume_db", -60.0, time)
	t.tween_callback(p.queue_free)


# Lautstärken

## Einträge für das Menü: ein Klick schaltet eine Stufe leiser, nach 0 % wieder auf 100 %
func menu_entries(again: Callable) -> Array:
	var entries := []
	for n: String in levels:
		entries.append(["%s: %d %%" % [n, roundi(levels[n] * 100.0)], func(): _next_level(n); again.call()])
	return entries


func _next_level(n: String) -> void:
	levels[n] = LEVELS[(LEVELS.find(levels[n]) + 1) % LEVELS.size()]
	_apply_levels()
	var cfg := ConfigFile.new()
	for k: String in levels:
		cfg.set_value("sound", k, levels[k])
	if cfg.save(_settings_path()) != OK:
		push_error("Lautstärken nicht gespeichert")


func _apply_levels() -> void:
	for n: String in levels:
		AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(BUSES[n]), levels[n])


func _settings_path() -> String:
	return Game.save_dir.path_join(SETTINGS)
