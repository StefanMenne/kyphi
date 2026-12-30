class_name TrainLock
extends Node3D
## Zugschleuse der Bahnhöfe: offenes Schott, Einsteigen und Abfahrt (Ton, Türen, Schott, Dampf LockFog, Signallampen).
## Der Knoten steht wie die Schleuse im Raum: Öffnung bei z = 0, Halle bei z > 0. Maße und Teile wie in
## kyphi-assets/rooms3d/build/train_lock.py.

const DOOR_X := -1.1
const TRAIN_FLOOR := 0.1
## Weg eines Türblatts des Zugs und des Schotts
const LEAF := 0.50
const SHUTTER := 3.2
## Marken im Ton train_departure.ogg (s): Schott fällt, schlägt auf, Riegel, Druckstoß, Turbine aus, Zischen rechts, links
## und lang, Ende
const FALL := 1.0
const SLAM := 2.4
const BOLTS: Array[float] = [2.95, 3.22]
const AIR := 3.6
const OFF := 8.8
const HISS: Array[float] = [9.55, 10.01, 10.5]
const END := 13.0
## Spiegelt sich nicht im polierten Boden, weil es unter ihn reicht
const NOT_MIRRORED: Array[String] = ["chamber", "chassis"]

signal departed

var _room: Room3D
var _fog := LockFog.new()
var _sound := AudioStreamPlayer.new()
var _time := -1.0                        # s im Ton, -1 = noch nicht abgefahren
var _view := Node3D.new()                # Blickpunkt der Kamera
var _closed := {}                        # Knoten von Schott und Türblättern -> [offene Stellung, Weg]


## In build() nach mirror_in_floor() aufrufen; yaw in Grad
func setup(room: Room3D, pos: Vector3, yaw: float) -> void:
	_room = room
	position = pos
	rotation.y = deg_to_rad(yaw)
	room.add_child(self)
	room.slide(["tool_shutter"], Vector3(0, SHUTTER, 0), 0.0)
	add_child(_fog)
	set_process(false)
	_sound.stream = preload("res://assets/sounds/train_departure.ogg")
	add_child(_sound)


## Punkt vor der Öffnung in Raumkoordinaten (x längs des Zugs, z in die Halle)
func point(x: float, z: float) -> Vector3:
	return transform * Vector3(x, 0, z)


func floor_at(x: float, z: float) -> Vector2:
	var p := point(x, z)
	return Vector2(p.x, p.z)


## Höhe des Bodens in der Schleuse: im Zug etwas höher
func ground(p: Vector2) -> float:
	return TRAIN_FLOOR if (transform.affine_inverse() * Vector3(p.x, 0, p.y)).z < -1.2 else 0.0


## Martin steigt ein, die Schleuse schließt und pumpt die Luft ab, am Ende verschwindet alles im Dampf. Ein Klick
## überspringt
func depart() -> void:
	var player: Martin3D = Game.main.player
	_room.floor_poly = PackedVector2Array([floor_at(DOOR_X - 0.1, 0), floor_at(DOOR_X + 0.1, 0),
		floor_at(DOOR_X + 0.1, -2.3), floor_at(DOOR_X - 0.1, -2.3)])
	await player.walk_to(point(DOOR_X, -2.3))
	prepare()
	await Game.wait(0.6)
	_sound.play()
	_time = 0.0
	set_process(true)
	await Game.main.ui.until_or_skip(departed)
	if _time < END:
		create_tween().tween_property(_sound, "volume_db", -60.0, 0.4)


## Kamera auf die Schleuse richten und die beweglichen Teile merken
func prepare() -> void:
	_view.position = point(0, 0) + Vector3(0, 0.45, 0)
	_room.add_child(_view)
	_room.camera.target = _view
	_frame(0.0)
	for part in [["tool_shutter", Vector3(0, -SHUTTER, 0)], ["leaf_left", basis * Vector3(LEAF, 0, 0)],
			["leaf_right", basis * Vector3(-LEAF, 0, 0)]]:
		for node in _room._with_mirror(part[0]):
			_closed[node] = [node.position, part[1]]


func _process(dt: float) -> void:
	_time = maxf(_time, _sound.get_playback_position()) if _sound.playing else _time + dt
	pose(_time)
	if _time >= END:
		set_process(false)
		departed.emit()


## Bild zur Zeit t des Tons
func pose(t: float) -> void:
	var fall := clampf((t - FALL) / (SLAM - FALL), 0.0, 1.0)
	for node: Node3D in _closed:
		var way := pow(fall, 2.2) if node.name == "tool_shutter" else smoothstep(0.0, 0.7, t)
		node.position = _closed[node][0] + _closed[node][1] * way
	if t > FALL:
		Game.main.player.hide()
	var safe := t > OFF
	var lamp := _lamp(t)
	var m := _room._node("signals").material_override as StandardMaterial3D
	if safe:
		m.albedo_texture = null
	m.albedo_color = LockFog.CYAN if safe else Color(lamp, lamp, lamp)
	_fog.at(t, lamp, safe)
	_frame(t)


## Signallampen: pulsieren mit der Turbine immer schneller, danach ruhig
static func _lamp(t: float) -> float:
	if t > OFF:
		return 1.0
	var pump := maxf(t - AIR, 0.0)
	return 0.62 + 0.38 * cos(TAU * (1.2 * t + 0.12 * pump * pump))


## Kamera: tief, fährt auf das Schott zu, bebt bei Aufschlag, Riegeln, Druckstoß und immer stärker mit der Turbine
func _frame(t: float) -> void:
	var near := smoothstep(0.0, AIR, t)
	_room.camera.view(rad_to_deg(rotation.y), lerpf(0.0, -6.0, near), lerpf(9.0, 7.4, near) - 0.5 * smoothstep(AIR, OFF, t))
	var shake := 0.012 * smoothstep(AIR, OFF, t) * (1.0 - smoothstep(OFF, OFF + 0.3, t)) + 0.006 * smoothstep(HISS[2], HISS[2] + 0.2, t) * exp(-maxf(t - HISS[2], 0.0))
	var hit := 0.0
	for h in [[SLAM, 1.0], [BOLTS[0], 0.15], [BOLTS[1], 0.15], [AIR, 0.7], [OFF, 0.35], [HISS[0], 0.12], [HISS[1], 0.12], [HISS[2], 0.3]]:
		if t > h[0]:
			hit += h[1] * exp(-(t - h[0]) * 5.5) * sin((t - h[0]) * 44.0)
	_room.camera.h_offset = shake * (0.6 * sin(t * 41.0) + 0.5 * sin(t * 67.3))
	_room.camera.v_offset = shake * (0.6 * sin(t * 53.0) + 0.5 * sin(t * 79.7)) + 0.07 * hit
