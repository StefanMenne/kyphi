class_name PickSmall
## Bewegung „Pick_Small“: etwas Kleines mit der rechten Hand vom Boden nehmen. Entsteht aus Pick_Up (hebt eine schwere
## Last mit beiden Händen): hinunter bis zum Zugreifen, dann denselben Weg zurück statt der Last hoch. Der linke Arm
## geht nur halb mit und hängt neben dem Knie.

const NAME := "Pick_Small"
const SOURCE := "Pick_Up"
const GRAB := 0.95           # s, Zugreifen in Pick_Up
const HOLD := 0.15           # s unten
const STEP := 1.0 / 30.0
const LEFT_SHARE := 0.5      # Anteil von Pick_Up am linken Arm, der Rest ist die Haltung im Stehen
const LEFT_ARM: Array[String] = ["shoulder.L", "upper_arm.L", "forearm.L", "hand.L", "palm", "thumb", "f_"]


## Fügt die Bewegung hinzu, falls sie noch fehlt (die Bibliothek teilen sich alle Instanzen des Modells)
static func add_to(anim: AnimationPlayer) -> void:
	var library := anim.get_animation_library("")
	if not library.has_animation(NAME):
		library.add_animation(NAME, _build(anim.get_animation(SOURCE), anim.get_animation(Martin3D.IDLE)))


static func _build(source: Animation, idle: Animation) -> Animation:
	var a: Animation = source.duplicate(true)
	a.loop_mode = Animation.LOOP_NONE
	a.length = 2.0 * GRAB + HOLD
	for t in a.get_track_count():
		var type := a.track_get_type(t)
		var path := a.track_get_path(t)
		var still := idle.find_track(path, type) if _left_arm(path.get_concatenated_subnames()) else -1
		while a.track_get_key_count(t) > 0:
			a.track_remove_key(t, 0)
		for i in roundi(a.length / STEP) + 1:
			var time := minf(i * STEP, a.length)
			var down := minf(minf(time, GRAB), a.length - time)
			var value: Variant = _sample(source, t, type, down)
			if still >= 0:
				value = lerp(_sample(idle, still, type, 0.0), value, LEFT_SHARE)
			a.track_insert_key(t, time, value)
	return a


static func _left_arm(bone: String) -> bool:
	return bone.contains(".L") and LEFT_ARM.any(func(part: String) -> bool: return bone.contains(part))


static func _sample(a: Animation, track: int, type: Animation.TrackType, time: float) -> Variant:
	match type:
		Animation.TYPE_POSITION_3D:
			return a.position_track_interpolate(track, time)
		Animation.TYPE_ROTATION_3D:
			return a.rotation_track_interpolate(track, time)
		_:
			return a.scale_track_interpolate(track, time)
