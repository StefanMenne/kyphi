extends Node
## Spielzustand (Flags, Inventar, Raum) und Kurzbefehle für die Raumskripte.

signal inventory_changed

## Name des automatischen Spielstands
const AUTO := "save"

var catalog: Dictionary = {}
var flags: Dictionary = {}
var inventory: Array = []
var room_id := ""
var main: Node = null
## Testmodus: statt Wartezeiten nur ein Frame, kein Ton, Texte nur in die Konsole.
var fast := false
## false: Spielstand nicht schreiben (Tests, die in Echtzeit laufen)
var saving := true
## Verzeichnis der Spielstände (Tests nehmen ein eigenes)
var save_dir := "user://"
## Testmodus: Teiltexte der Antworten, die choose() der Reihe nach wählt.
var choice_script: Array = []
## Sprecher -> {Text: Stimmen-ID} aus dem Katalog; Zeilen ohne eigene ID finden ihre Aufnahme über den Text.
var _voice_by_text := {}


func _ready() -> void:
	catalog = JSON.parse_string(FileAccess.get_file_as_string("res://assets/catalog.json"))
	for sp in catalog["voices"]:
		_voice_by_text[sp] = {}
		for lid in catalog["voices"][sp]["lines"]:
			_voice_by_text[sp][catalog["voices"][sp]["lines"][lid]["text"]] = "%s/%s" % [sp, lid]


## Stimmen-ID der vertonten Zeile mit genau diesem Text, sonst "".
func voice_for(speaker: String, text: String) -> String:
	return _voice_by_text.get(speaker, {}).get(text, "")


func reset() -> void:
	flags = {}
	inventory = []
	inventory_changed.emit()


func flag(name: String) -> bool:
	return flags.get(name, false)


func value(name: String, default = 0):
	return flags.get(name, default)


func set_flag(name: String, v = true) -> void:
	flags[name] = v


func has(item: String) -> bool:
	return item in inventory


func add_item(item: String) -> void:
	if not has(item):
		inventory.append(item)
		inventory_changed.emit()


func remove_item(item: String) -> void:
	inventory.erase(item)
	inventory_changed.emit()


## Ersetzt einen Gegenstand an derselben Stelle im Inventar.
func swap_item(old: String, new: String) -> void:
	var i := inventory.find(old)
	if i < 0:
		add_item(new)
	else:
		inventory[i] = new
		inventory_changed.emit()


func item_name(id: String) -> String:
	return catalog["items"][id]["name"]


func item_icon(id: String) -> Texture2D:
	return load("res://assets/" + catalog["items"][id]["icon_small"])


func say(speaker: String, text: String, voice := "") -> void:
	await main.say(speaker, text, voice)


func choose(options: Array) -> int:
	await main.flush_gesture()
	if fast:
		var want: String = choice_script.pop_front() if not choice_script.is_empty() else ""
		for i in options.size():
			if want != "" and want in options[i]:
				print("  > " + options[i])
				return i
		print("  > " + options[-1])
		return options.size() - 1
	return await main.ui.choose(options)


func note(text: String) -> void:
	await main.flush_gesture()
	if fast:
		print("[Notiz] " + text.replace("\n", " / "))
		await get_tree().process_frame
		return
	await main.ui.show_note(text)


func wait(seconds: float) -> void:
	if fast:
		await get_tree().process_frame
		return
	await get_tree().create_timer(seconds).timeout


## Spielstand schreiben: AUTO bei jedem Raumwechsel, sonst ein Platz aus SaveMenu. Erst in eine Nebendatei, damit
## ein Abbruch beim Schreiben den alten Stand nicht zerstört.
func save_game(save := AUTO) -> void:
	if fast or not saving:
		return
	var pos: Vector2 = main.room.saved_position()
	var now := Time.get_datetime_dict_from_system()
	var data := {
		"room": room_id,
		"x": pos.x,
		"y": pos.y,
		"flags": flags,
		"inventory": inventory,
		"saved_at": "%02d.%02d.%d %02d:%02d" % [now["day"], now["month"], now["year"], now["hour"], now["minute"]],
	}
	var tmp := _save_path(save) + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("Spielstand nicht geschrieben: %s" % error_string(FileAccess.get_open_error()))
		return
	var written := f.store_string(JSON.stringify(data, " "))
	f.close()
	if not written or DirAccess.rename_absolute(tmp, _save_path(save)) != OK:
		push_error("Spielstand nicht geschrieben: %s" % _save_path(save))


func _save_path(save: String) -> String:
	return save_dir.path_join(save + ".json")


func has_save(save := AUTO) -> bool:
	return not read_save(save).is_empty()


## Inhalt eines Spielstands, leer wenn er fehlt oder nicht lesbar ist.
func read_save(save := AUTO) -> Dictionary:
	if not FileAccess.file_exists(_save_path(save)):
		return {}
	var data = JSON.parse_string(FileAccess.get_file_as_string(_save_path(save)))
	return data if data is Dictionary else {}


## Spielstand zum aktuellen Zustand machen; Raum und Position setzt main.gd.
func load_save(save := AUTO) -> Dictionary:
	var data := read_save(save)
	flags = data["flags"]
	inventory = data["inventory"]
	inventory_changed.emit()
	return data
