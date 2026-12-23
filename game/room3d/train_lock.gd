class_name TrainLock
extends Node3D
## Zugschleuse der Bahnhöfe: offenes Schott, Einsteigen und Abfahrt (Ton, Türen, Schott, Dampf, Signallampen).
## Der Knoten steht wie die Schleuse im Raum: Öffnung bei z = 0, Halle bei z > 0. Maße und Teile wie in
## kyphi-assets/rooms3d/build/train_lock.py.

const DOOR_X := -1.1
const TRAIN_FLOOR := 0.1
## Weg eines Türblatts des Zugs und des Schotts
const LEAF := 0.50
const SHUTTER := 3.2
## Marken im Ton der Abfahrt (s)
const SHUTTER_FROM := 1.25
const SHUTTER_TO := 4.0
const DEPARTURE_END := 7.2
## Spiegelt sich nicht im polierten Boden, weil es unter ihn reicht
const NOT_MIRRORED: Array[String] = ["chamber", "chassis"]

var _room: Room3D
var _steam := CPUParticles3D.new()
var _sound := AudioStreamPlayer.new()


## In build() nach mirror_in_floor() aufrufen; yaw in Grad
func setup(room: Room3D, pos: Vector3, yaw: float) -> void:
	_room = room
	position = pos
	rotation.y = deg_to_rad(yaw)
	room.add_child(self)
	room.slide(["tool_shutter"], Vector3(0, SHUTTER, 0), 0.0)
	_setup_steam()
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


## Dampf, der nach dem Schließen unter dem Schott austritt
func _setup_steam() -> void:
	_steam.position = Vector3(0, 0.1, 0.15)
	_steam.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_steam.emission_box_extents = Vector3(2.5, 0.05, 0.05)
	_steam.amount = 90
	_steam.lifetime = 2.2
	_steam.direction = Vector3(0, 0.25, 1)
	_steam.spread = 25.0
	_steam.gravity = Vector3(0, 0.25, 0)
	_steam.initial_velocity_min = 0.5
	_steam.initial_velocity_max = 1.4
	_steam.damping_min = 0.5
	_steam.damping_max = 0.8
	_steam.scale_amount_min = 0.7
	_steam.scale_amount_max = 1.8
	_steam.emitting = false
	var g := Gradient.new()
	g.offsets = [0.0, 0.15, 1.0]
	g.colors = [Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0)]
	_steam.color_ramp = g
	var puff := QuadMesh.new()
	puff.size = Vector2(0.8, 0.8)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.vertex_color_use_as_albedo = true
	m.albedo_color = Color(0.78, 0.83, 0.9, 0.5)
	m.albedo_texture = SoftShadow._blob_texture()
	puff.material = m
	_steam.mesh = puff
	add_child(_steam)


## Martin steigt ein, die Kamera zeigt die ganze Schleuse: Türen zu, Schott herunter, Dampf (passend zum Ton)
func depart() -> void:
	var player: Martin3D = Game.main.player
	_room.floor_poly = PackedVector2Array([floor_at(DOOR_X - 0.1, 0), floor_at(DOOR_X + 0.1, 0),
		floor_at(DOOR_X + 0.1, -2.3), floor_at(DOOR_X - 0.1, -2.3)])
	await player.walk_to(point(DOOR_X, -2.3))
	var overview := Node3D.new()
	overview.position = point(0, 4.5)
	_room.add_child(overview)
	_room.camera.target = overview
	_room.camera.view(rad_to_deg(rotation.y), 1.0, 6.5)
	await Game.wait(0.6)
	_sound.play()
	_room.slide(["leaf_left"], basis * Vector3(LEAF, 0, 0), 0.7)
	_room.slide(["leaf_right"], basis * Vector3(-LEAF, 0, 0), 0.7)
	_blink()
	await Game.wait(SHUTTER_FROM)
	player.hide()
	_room.slide(["tool_shutter"], Vector3(0, -SHUTTER, 0), SHUTTER_TO - SHUTTER_FROM)
	await Game.wait(SHUTTER_TO - SHUTTER_FROM)
	_steam.emitting = true
	await Game.wait(1.6)
	_steam.emitting = false
	await Game.wait(DEPARTURE_END - SHUTTER_TO - 1.6)


func _blink() -> void:
	var m := _room._node("signals").material_override as StandardMaterial3D
	var t := create_tween().set_loops()
	t.tween_property(m, "albedo_color", Color(0.25, 0.25, 0.25), 0.25)
	t.tween_property(m, "albedo_color", Color.WHITE, 0.25)
