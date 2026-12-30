class_name Reach
extends RefCounted
## Wo muss Martin stehen, damit seine Hand den Hotspot trifft? Ausgangspunkt ist der Laufpunkt des Hotspots (er gibt vor,
## von welcher Seite). Von dort rückt Martin so weit vor oder zurück, dass die Hand die Fläche gerade berührt, weder in der
## Luft endet noch darin steckt, und sein Körper nirgends anstößt. Vor Türen steht er so, dass die Hand an der Klinke liegt,
## vor kleinen Dingen so, dass sie über ihnen ist.

## Fingerspitzen beim Zugreifen gegenüber Martin (x links, y hoch, z vorn), gemessen an den Animationen in martin.glb
const TIP := {"low": Vector3(-0.19, 0.24, 0.28), "heavy": Vector3(0.0, 0.25, 0.28),
	"hip": Vector3(0.14, 1.24, 0.56), "high": Vector3(0.0, 0.88, 0.47)}
const BODY := 0.22                                   # m, halbe Tiefe des Körpers mit etwas Luft
const BODY_AT: Array[float] = [0.12, 0.45, 0.8, 1.15, 1.45]      # Höhen, in denen er nicht anstoßen darf
const SMALL := 0.45                                  # m; vor schmaleren Dingen steht er mittig
const HANDLE := 0.09                                 # m, Klinke vom Rand des Türblatts
const OVERHEAD := 1.9                                # m; was höher hängt, erreicht er ohnehin nicht
const FAR := 2.5                                     # m, so weit wird nach der Fläche gesucht
const MAX_MOVE := 0.95                               # m; weiter weg ist Absicht (etwas Großes, das man nicht anfasst)
const OFF_FLOOR := 0.6                               # m, so weit darf er neben der Lauffläche stehen
const ELBOW_ROOM := 0.6                              # m bis zu einer Person
const TOUCH := 0.12                                  # m; näher als das gilt als berührt
const NUDGE := 0.35                                  # m; so weit rückt er auch vor, wenn er nicht ganz heranreicht (Werkbank)

var _room: Room3D
var _picker: RoomPicker


func _init(room: Room3D, picker: RoomPicker) -> void:
	_room = room
	_picker = picker


## Standpunkt und Blickrichtung (Länge 1) für die Geste kind, {} wenn der Laufpunkt bleiben soll
func stand(hs: Dictionary, node: MeshInstance3D, kind: String) -> Dictionary:
	var start: Vector3 = hs["walk"]
	var tip: Vector3 = TIP[kind]
	var box := node.global_transform * node.get_aabb()
	var target := box.get_center()
	var dir := _flat(target - start)
	var small := maxf(box.size.x, box.size.z) < SMALL
	var door := _room.doors.has(hs["id"])
	if door:
		var leaf := _door(node, start)
		target = leaf[0]
		dir = leaf[1]
	if dir == Vector3.ZERO or box.position.y > start.y + OVERHEAD:
		return {}
	var left := Vector3.UP.cross(dir)
	var from := start
	if small or door:
		# seitlich so, dass die Hand vor dem Ziel ist
		from += left * (left.dot(target - start) - tip.x)
	# flache Dinge: die Hand kommt über ihre Mitte, sonst nur bis an die Fläche
	var skip: Array[MeshInstance3D] = []
	if small and box.end.y < start.y + tip.y:
		skip.append(node)
	# etwas zurück anfangen: Der Laufpunkt kann schon zu nah sein
	var back := minf(0.5, _picker.distance(from + Vector3.UP * 1.0, -dir, 0.5 + BODY) - BODY)
	from -= dir * maxf(back, 0.0)
	var go := FAR
	for dy: float in [-0.05, 0.0, 0.05]:
		for dx: float in [-0.04, 0.04]:
			go = minf(go, _picker.distance(from + left * (tip.x + dx) + Vector3.UP * (tip.y + dy), dir, FAR + tip.z, skip) - tip.z)
	for y in BODY_AT:
		for x: float in [-0.17, 0.0, 0.17]:
			go = minf(go, _picker.distance(from + left * x + Vector3.UP * y, dir, FAR + BODY, skip) - BODY)
	go = minf(go, dir.dot(target - from) - tip.z if small or door else FAR)
	var p := from + dir * go
	p.y = _room.ground(Vector2(p.x, p.z))
	var move := Vector2(p.x - start.x, p.z - start.z).length()
	var short := dir.dot(target - p) - tip.z if small or door else \
		_picker.distance(p + left * tip.x + Vector3.UP * tip.y, dir, FAR) - tip.z
	if move > (MAX_MOVE if short < TOUCH else NUDGE) or not _free(p) or not _clear_way(p):
		return {}
	return {"at": p, "dir": dir}


## Klinke und Richtung zur Tür: Das Türblatt dreht sich um den Ursprung seines Knotens, die Klinke ist am anderen Rand
func _door(node: MeshInstance3D, start: Vector3) -> Array:
	var box := node.get_aabb()
	var along := Vector3.RIGHT if box.size.x > box.size.z else Vector3.BACK
	var far := box.end if absf(box.end.dot(along)) > absf(box.position.dot(along)) else box.position
	var handle := box.get_center()
	handle += along * (far.dot(along) - signf(far.dot(along)) * HANDLE - handle.dot(along))
	var at := node.global_transform * handle
	var dir := _flat(node.global_transform.basis * along).cross(Vector3.UP)
	return [at, dir if dir.dot(at - start) > 0.0 else -dir]


## Boden unter ihm und Platz ringsum. Außerhalb der Lauffläche darf er stehen, die hält nur etwas Abstand.
func _free(p: Vector3) -> bool:
	var y := _room.ground(Vector2(p.x, p.z))
	var foot := Vector3(p.x, y, p.z)
	if _picker.distance(foot + Vector3.UP * 0.5, Vector3.DOWN, 0.7) > 0.6:
		return false
	for h: float in [0.45, 1.15]:
		for i in 8:
			if _picker.distance(foot + Vector3.UP * h, Vector3.BACK.rotated(Vector3.UP, i * TAU / 8.0), 0.17) < 0.16:
				return false
	return true


## Von der Lauffläche aus frei zu erreichen, auch kein Gitter dazwischen (dicht nebeneinander liegende Strahlen)
func _clear_way(p: Vector3) -> bool:
	var edge := _room.floor_point(p)
	var way := Vector3(p.x - edge.x, 0, p.z - edge.z)
	if way.length() > OFF_FLOOR or _room.npcs.values().any(func(n: Npc3D) -> bool:
			return n.visible and Vector2(n.position.x - p.x, n.position.z - p.z).length() < ELBOW_ROOM):
		return false
	if way.length() < 0.02:
		return true
	var dir := way.normalized()
	var left := Vector3.UP.cross(dir)
	for y in BODY_AT:
		for i in range(-6, 7):
			if _picker.distance(edge + left * i * 0.03 + Vector3.UP * (y + i * 0.007), dir, way.length() + 0.1) < way.length() + 0.1:
				return false
	return true


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0, v.z).normalized()
