extends SceneTree
## Lädt die GLBs der 3D-Räume, die assets/rooms3d/rooms.json nennt und die hier fehlen oder nicht zur Prüfsumme passen,
## aus dem GitHub-Release „room-data“ nach assets/rooms3d/<raum>.glb. run.sh und run.bat rufen es bei Bedarf auf:
##
##   godot --headless --path . --script res://tools/fetch_rooms.gd             laden
##   godot --headless --path . --script res://tools/fetch_rooms.gd -- --check  nur prüfen (vor einem Spiel-Release)
##
## Rückgabewert 1, wenn danach etwas fehlt oder nicht stimmt.

const DIR := "res://assets/rooms3d/"
const URL := "https://github.com/StefanMenne/kyphi/releases/download/room-data/"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var check_only := "--check" in OS.get_cmdline_user_args()
	# andere Quelle zum Testen
	var url := OS.get_environment("ROOM_DATA_URL") if OS.has_environment("ROOM_DATA_URL") else URL
	var rooms = JSON.parse_string(FileAccess.get_file_as_string(DIR + "rooms.json"))
	if not rooms is Dictionary:
		printerr("assets/rooms3d/rooms.json ist nicht lesbar")
		quit(1)
		return
	var ok := true
	for room: String in rooms:
		var target := DIR + room + ".glb"
		var want: String = rooms[room]["sha256"]
		if FileAccess.file_exists(target) and FileAccess.get_sha256(target) == want:
			continue
		if check_only:
			printerr("%s.glb fehlt oder passt nicht zu rooms.json" % room)
			ok = false
		elif not await _download(url + rooms[room]["file"], target, want):
			ok = false
	quit(0 if ok else 1)


## Erst in eine Nebendatei, damit nie eine halbe Datei am Ziel liegt
func _download(url: String, target: String, want: String) -> bool:
	print("Lade ", url)
	var part := ProjectSettings.globalize_path(target) + ".part"
	var http := HTTPRequest.new()
	http.download_file = part
	root.add_child(http)
	var err := http.request(url)
	var res: Array = [HTTPRequest.RESULT_CANT_CONNECT, 0]
	if err == OK:
		res = await http.request_completed
	http.queue_free()
	var problem := ""
	if res[0] != HTTPRequest.RESULT_SUCCESS or res[1] != 200:
		problem = "Laden fehlgeschlagen (Ergebnis %d, HTTP %d)" % [res[0], res[1]]
	elif FileAccess.get_sha256(part) != want:
		problem = "Prüfsumme stimmt nicht"
	elif DirAccess.rename_absolute(part, ProjectSettings.globalize_path(target)) != OK:
		problem = "Datei lässt sich nicht ablegen"
	if problem:
		printerr("%s: %s" % [url, problem])
		DirAccess.remove_absolute(part)
	return problem == ""
