extends Room3D
## Antarktis: Bahnsteig unter dem Eis (Teil 2), eine eingefrorene ägyptische Säulenhalle. Links die Schleuse zum Zug,
## hinten die Türen zu Kontrollraum und Schleuse, darüber der Pharao im Eis, rechts die Treppe zur Außenbeobachtung.
## Maße wie in kyphi-assets/rooms3d/antarctica_platform/scene.py.

## Mitte der Zugschleuse in der linken Wand (x, z)
const LOCK := Vector2(-7.0, 5.9)
const FLOORS: Array[String] = ["floor_1", "floor_2", "floor_3", "floor_4"]
## Mitte der Treppe; so weit geht Martin hinauf, bevor der Raum wechselt
const STAIRS_X := 5.7
const STAIRS_GO := 4.6

var _lock := TrainLock.new()
var _stairs := Stairs.new(8.0, 16, 4.9, 6.5)


func build() -> void:
	camera_box = AABB(Vector3(-6.3, 0.25, 0.6), Vector3(12.6, 5.0, 12.6))
	camera.max_dist = 9.0
	camera.min_pitch = -16.0
	camera.view(0.0, -3.0, 6.5)
	for i in 4:
		clear_from_inside("pillar_%d" % (i + 1))
	mirror_in_floor(FLOORS, 0.72, TrainLock.NOT_MIRRORED)
	_lock.setup(self, Vector3(LOCK.x, 0, LOCK.y), 90.0)
	# Halle zwischen den Säulen, links bis in die Schleuse, rechts bis auf die Treppe
	floor_poly = PackedVector2Array([
		Vector2(-2.6, 0.75), Vector2(2.6, 0.75), Vector2(2.6, 3.0), Vector2(4.3, 3.0), Vector2(4.3, 8.25),
		Vector2(5.2, 8.25), Vector2(5.2, STAIRS_GO), Vector2(6.2, STAIRS_GO), Vector2(6.2, 9.0), Vector2(2.6, 9.0),
		Vector2(2.6, 12.6), Vector2(-2.6, 12.6), Vector2(-2.6, 8.9), Vector2(-5.9, 8.9),
		_lock.floor_at(-2.2, 0.8), _lock.floor_at(-2.2, -0.85), _lock.floor_at(2.2, -0.85), _lock.floor_at(2.2, 0.8),
		Vector2(-5.9, 3.1), Vector2(-2.6, 3.1)])
	doors = {"control_door": 75.0, "airlock_door": -60.0}
	var train := _lock.point(TrainLock.DOOR_X, 0.9)
	entries = {
		"": [Vector3(0, 0, 8.0), 180.0, ""],
		"train_cabin": [train, 90.0, ""],
		"antarctica_control_room": [Vector3(-0.85, 0, 1.3), 0.0, "control_door"],
		"antarctica_airlock": [Vector3(0.85, 0, 1.3), 0.0, "airlock_door"],
		"antarctica_observation": [floor_point(Vector3(STAIRS_X, 0, STAIRS_GO)), 0.0, ""],
	}
	var platform := _lock.floor_at(TrainLock.DOOR_X, 0.5)
	walks = {"train": platform, "train_door": platform, "stairs": Vector2(STAIRS_X, STAIRS_GO),
		"control_door": Vector2(-0.6, 1.25), "airlock_door": Vector2(0.6, 1.25), "pharaoh": Vector2(0, 3.2)}
	# kaltes Licht von oben, Tageslicht aus dem Schacht, warmer Schein aus dem Zug
	martin_light(Vector3(-65, 15, 0), 0.4, Color(0.66, 0.84, 1.0))
	martin_lamp(Vector3(STAIRS_X, 4.6, 0.5), 2.0, 7.0, Color(0.75, 0.9, 1.0))
	martin_lamp(_lock.point(TrainLock.DOOR_X, -1.6) + Vector3(0, 1.7, 0), 1.3, 4.5, Color(1.0, 0.78, 0.45))

	hotspot("train", "Zug in der Schleuse", "none")
	hotspot("train_door", "Offene Zugtür", "none")
	hotspot("control_door", "Tür zum Kontrollraum", "hip")
	hotspot("airlock_door", "Tür zur Schleuse", "hip")
	hotspot("stairs", "Treppe nach oben", "none")
	hotspot("pharaoh", "Pharao im Eis")
	add_parts("airlock_door", ["airlock_frame"])
	add_parts("control_door", ["control_frame"])
	add_parts("train_door", ["leaf_left", "leaf_right"])
	set_verbs({"train": "go", "train_door": "go", "control_door": "go", "airlock_door": "go", "stairs": "go"})


func ground(p: Vector2) -> float:
	return _stairs.ground(p) if _stairs.covers(p) else _lock.ground(p)


func ground_step(p: Vector2) -> float:
	return _stairs.ground_step(p) if _stairs.covers(p) else ground(p)


func ground_slope(p: Vector2) -> float:
	return _stairs.slope(p) if _stairs.covers(p) else ground(p)


func steps(p: Vector2) -> float:
	return _stairs.steps(p) if _stairs.covers(p) else NAN


func place_player(from: String, pos = null) -> void:
	super(from, pos)
	match from:
		"train_cabin":
			camera.view(72.0, -1.0, 5.5)      # zwischen den Säulen hindurch auf die Schleuse
			camera.snap()
		"antarctica_observation":
			camera.view(160.0, 12.0, 3.5)    # von oben in die Halle
			camera.snap()


func on_enter(from: String) -> void:
	if from == "train_cabin" and not Game.flag("antarctica_seen"):
		Game.set_flag("antarctica_seen")
		await say("Kalt. Richtig kalt.")
		await say("Das muss die Antarktis sein. Hoffentlich gibt es hier Kaffee.")


func look(hid: String) -> void:
	match hid:
		"train", "train_door":
			await say("Der Zug wartet in der Schleuse. Die Tür steht offen.")
		"control_door":
			await say("Die Tür zum Kontrollraum. Dahinter brummt ein Lüfter.")
		"airlock_door":
			await say("Eine Stahltür mit Warnschild. Durchs Fenster sieht man Spinde.")
		"stairs":
			await say("Eine Treppe nach oben. Von dort fällt kaltes Licht herein.")
		"pharaoh":
			await say("Ein Pharao im Eis. Zwölftausend Kilometer vom Nil. Den hat jemand hergebracht.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"train", "train_door":
			if not Game.fast:
				await _lock.depart()
			await go("train_cabin")
		"control_door":
			await go("antarctica_control_room", "control_door")
		"stairs":
			await go("antarctica_observation")
		"airlock_door":
			await go("antarctica_airlock", "airlock_door")
		_:
			await super(hid)
