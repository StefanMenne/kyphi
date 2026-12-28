class_name RoomPreloader
extends Node
## Lädt die Modelle der 3D-Räume im Hintergrund, bevor Martin sie betritt, und hält sie bereit. Ein Raum braucht rund
## 2 s (Godot wandelt die gepackten Texturen auf der CPU um). Was nicht mehr gebraucht wird, wird freigegeben: Ein
## Raum belegt etwa 60 MB Grafikspeicher.

var _loading: Array[String] = []
## Pfad -> [Modell, Auftrag]: geladen, die Dreiecke für die Klicks (RoomPicker) werden noch aufbereitet
var _meshing := {}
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
		if not _meshing.has(path) and ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			continue
		if not _meshing.has(path):
			var loaded := ResourceLoader.load_threaded_get(path) as PackedScene
			_meshing[path] = [loaded, WorkerThreadPool.add_task(_prepare_clicks.bind(loaded))]
			continue
		if not WorkerThreadPool.is_task_completed(_meshing[path][1]):
			continue
		WorkerThreadPool.wait_for_task_completion(_meshing[path][1])
		var model: PackedScene = _meshing[path][0]
		_meshing.erase(path)
		_loading.erase(path)
		if model and path in _wanted:
			_ready_models[path] = model


## Suchbäume für die Klicks aus den Dreiecken, die der Import neben die Netze legt (tools/room_import.gd). Läuft in einem
## anderen Thread: nichts von der Grafikkarte lesen, das stürzt ab.
func _prepare_clicks(model: PackedScene) -> void:
	if model == null:
		return
	var state := model.get_state()
	for i in state.get_node_count():
		var mesh: Mesh
		var faces := PackedVector3Array()
		for k in state.get_node_property_count(i):
			match state.get_node_property_name(i, k):
				&"mesh":
					mesh = state.get_node_property_value(i, k)
				&"metadata/faces":
					faces = state.get_node_property_value(i, k)
		if mesh and not faces.is_empty():
			RoomPicker.prepare(mesh, faces)
