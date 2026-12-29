class_name LipSync
extends RefCounted
## Lippensynchronisation: welches Mundbild zur laufenden Sprachaufnahme gehört. Die Zeiten je Satz stehen in
## assets/voices/lips.json (erzeugt in kyphi-assets mit scripts/lip_sync.py): "<zeit><bild> …", zeit in Hundertstelsekunden,
## die letzte Ziffer ist das Bild (Mouth3D).

const FILE := "res://assets/voices/lips.json"

var _lines: Dictionary
var _voice: AudioStreamPlayer
var _times := PackedFloat32Array()
var _frames := PackedByteArray()


func _init(voice: AudioStreamPlayer) -> void:
	_voice = voice
	_lines = JSON.parse_string(FileAccess.get_file_as_string(FILE))


## Vor dem Abspielen eines Satzes; "" oder unbekannt: keine Zeiten
func start(voice_id: String) -> void:
	_times.clear()
	_frames.clear()
	for cue: String in (_lines.get(voice_id, "") as String).split(" ", false):
		var n := cue.to_int()
		_times.append(n / 10 / 100.0)
		_frames.append(n % 10)


## Mundbild für diesen Augenblick, -1 ohne Zeiten
func frame() -> int:
	if _times.is_empty():
		return -1
	if not _voice.playing:
		return 0
	# was gerade zu hören ist, nicht was schon gemischt wurde
	var i := _times.bsearch(_voice.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency(), false)
	return _frames[i - 1] if i > 0 else 0
