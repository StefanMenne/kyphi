class_name RoomPreloader
extends Node
## Lädt die Modelle der 3D-Räume im Hintergrund, bevor Martin sie betritt, und hält sie bereit. Ein Raum braucht rund
## 2 s (Godot wandelt die gepackten Texturen auf der CPU um). Was nicht mehr gebraucht wird, wird freigegeben: Ein
## Raum belegt etwa 60 MB Grafikspeicher.

var _loading: Array[String] = []
## Pfad -> geladenes Modell; solange es hier steht, liefert load() es sofort
var _ready_models := {}
var _wanted: Array[String] = []


## Diese Modelle bereithalten, alle anderen freigeben
func keep(paths: Array[String]) -> void:
	_wanted = paths
	for path: String in _ready_models.keys():
		if not path in _wanted:
			_ready_models.erase(path)
	for path in _wanted:
		if not _ready_models.has(path) and not path in _loading:
			if ResourceLoader.load_threaded_request(path) == OK:
				_loading.append(path)


## Wartet, bis das Modell bereit ist; das Bild läuft dabei weiter.
func wait_for(path: String) -> void:
	if not path in _wanted:
		var all := _wanted.duplicate()
		all.append(path)
		keep(all)
	while path in _loading:
		await get_tree().process_frame


func _process(_dt: float) -> void:
	for path: String in _loading.duplicate():
		if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			continue
		_loading.erase(path)
		var model := ResourceLoader.load_threaded_get(path)
		if model and path in _wanted:
			_ready_models[path] = model
