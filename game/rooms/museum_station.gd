extends Room3D
## Bahnhof unter dem Museum (Teil 2): Ankunft mit dem Aufzug aus dem Altarraum, der Zug steht in der Schleuse.
## Durch die offene Zugtür steigt Martin ein, dann schließt das Schott und der Zug fährt ab.
## Der Aufzug fährt zurück in den Altarraum. Maße wie in kyphi-assets/rooms3d/museum_station/scene.py.

const DOOR_X := TrainLock.DOOR_X
## Weg eines Aufzugtürblatts
const LIFT_LEAF := 0.71

var _lock := TrainLock.new()


func build() -> void:
	var right := PackedVector2Array([Vector2(2.2, -0.85), Vector2(2.2, 0.8), Vector2(5.9, 0.8), Vector2(5.9, 2.6),
		Vector2(2.6, 2.6), Vector2(2.6, 4.6), Vector2(5.6, 4.6), Vector2(5.6, 7.6), Vector2(2.6, 7.6), Vector2(2.6, 9.6),
		Vector2(5.2, 9.6), Vector2(5.2, 12.6)])
	floor_poly = right.duplicate()
	for i in range(right.size() - 1, -1, -1):
		floor_poly.append(Vector2(-right[i].x, right[i].y))
	camera_box = AABB(Vector3(-6.1, 0.25, 0.5), Vector3(12.2, 4.9, 12.5))
	camera.max_dist = 8.0
	camera.min_pitch = -12.0
	camera.view(0.0, 3.0, 5.5)
	for i in 4:
		clear_from_inside("pillar_%d" % (i + 1))
	entries = {
		"": [Vector3(-4.6, 0, 11.2), 90.0, ""],
		"altar_room": [Vector3(-4.6, 0, 11.2), 90.0, ""],
		"train_cabin": [Vector3(DOOR_X, 0, -0.7), 0.0, ""],
	}
	# kaltes Licht von oben, warmer Schein der Reliefs von beiden Seiten
	martin_light(Vector3(-60, 10, 0), 0.35, Color(0.7, 0.82, 1.0))
	for x in [-5.8, 5.8]:
		martin_lamp(Vector3(x, 0.8, 6.1), 1.6, 7.0, Color(1.0, 0.7, 0.4))
	martin_lamp(Vector3(DOOR_X, 1.7, -2.0), 1.2, 4.0, Color(1.0, 0.8, 0.5))
	mirror_in_floor(["floor_1", "floor_2", "floor_3", "floor_4"], 0.8, TrainLock.NOT_MIRRORED)
	_lock.setup(self, Vector3.ZERO, 0.0)

	hotspot("reliefs", "Reliefs")
	hotspot("reliefs2", "Reliefs")
	hotspot("reliefs3", "Reliefs")
	hotspot("elevator", "Aufzug", "none")
	hotspot("side_door", "Panzertor")
	hotspot("train", "Zug in der Schleuse")
	hotspot("train_door", "Offene Zugtür", "none")
	add_parts("elevator", ["lift_1", "lift_2"])
	add_parts("train_door", ["leaf_left", "leaf_right"])
	set_verbs({"train_door": "go"})


func ground(p: Vector2) -> float:
	return _lock.ground(p)


func _slide_lift(open: bool, time: float) -> void:
	var by := LIFT_LEAF if open else -LIFT_LEAF
	if time > 0.0:
		Game.main.sounds.event("lift_doors")
	slide(["lift_1"], Vector3(0, 0, -by), time)
	slide(["lift_2"], Vector3(0, 0, by), time)


func place_player(from: String, pos = null) -> void:
	super(from, pos)
	if from == "altar_room":
		_slide_lift(true, 0.0)
		camera.view(38.0, 4.0, 5.5)      # Aufzug links, dahinter die Halle
		camera.snap()


func close_entry_door(from: String) -> void:
	if from == "altar_room":
		_slide_lift(false, 1.2)


func on_enter(from: String) -> void:
	if from == "altar_room" and not Game.flag("station_seen"):
		Game.set_flag("station_seen")
		await say("Ein Bahnhof. Unter dem Museum.")
		await say("Daher kommt also das Rauschen.")


func look(hid: String) -> void:
	match hid:
		"reliefs", "reliefs2", "reliefs3":
			await say("Ägyptische Reliefs, in den Fels gehauen. Sauber gearbeitet, aber höchstens zwanzig Jahre alt.")
		"elevator":
			await say("Der Aufzug zurück nach oben in den Altarraum.")
		"side_door":
			await say("Ein Panzertor, dick wie bei einem Tresor.")
		"train":
			await say("Ein Hochgeschwindigkeitszug, zwei Kilometer unter dem Museum. Den hat bestimmt nicht der Förderverein bezahlt.")
		"train_door":
			await say("Die Tür steht offen. Drinnen brennt Licht.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"elevator":
			if not Game.fast:
				_slide_lift(true, 0.9)
				await Game.wait(1.0)
			await go("altar_room")
		"side_door":
			await say("Rührt sich keinen Millimeter.")
		"train":
			await say("Der Zug steht in einer Schleuse. Rein komme ich nur durch die offene Tür.")
		"train_door":
			await board()
		_:
			await super(hid)


func board() -> void:
	if not Game.flag("departed"):
		await say("Na dann. Einsteigen, bitte.")
	Game.set_flag("departed")
	Game.set_flag("station", "museum")
	if not Game.fast:
		await _lock.depart()
	await Game.main.change_room("train_cabin", id)
