@tool
extends EditorScenePostImport
## Import der 3D-Räume (import_script/path in den .glb.import): legt neben jedes Netz seine Dreiecke. Damit bereitet
## RoomPreloader die Klickflächen (RoomPicker) im Hintergrund auf; aus der Grafikkarte darf nur der Hauptthread lesen.

func _post_import(scene: Node) -> Object:
	for mi: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		if not mi.name.begins_with("shadow_"):
			mi.set_meta("faces", mi.mesh.get_faces())
	return scene
