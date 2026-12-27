class_name ArmPose
extends SkeletonModifier3D
## Hält Knochen in einer Haltung, während der Rest des Körpers seine Animation spielt (der Arm mit Pjotrs Becher, mit Frau Ackermanns Feuerzeug). Die
## Haltungen stehen in einer Animation; time wählt die Stelle, mit loop läuft sie von selbst weiter.

var time := 0.0
var loop := false

var _pose: Animation
var _tracks := {}      # Knochen -> Spur


func _init(pose: Animation) -> void:
	_pose = pose


func _process_modification_with_delta(dt: float) -> void:
	if loop:
		time = fmod(time + dt, _pose.length)
	var skel := get_skeleton()
	if _tracks.is_empty():
		for t in _pose.get_track_count():
			if _pose.track_get_type(t) == Animation.TYPE_ROTATION_3D:
				_tracks[skel.find_bone(_pose.track_get_path(t).get_concatenated_subnames())] = t
	for bone: int in _tracks:
		skel.set_bone_pose_rotation(bone, _pose.rotation_track_interpolate(_tracks[bone], time))
