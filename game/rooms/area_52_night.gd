class_name Night
extends Node
## Die Nacht an Kasten 12 (concept/area_52.md, „Die Nacht“) als Szene im Klippenweg: Eine Gestalt kommt vom Gästehaus zur Mauer, öffnet
## Kasten 12, die Sturmschwalbe fliegt auf, am Podest über der Bucht wirft sie die Dose ins Meer. Es ist Voss, aber man sieht sie nur dunkel und von hinten.
## Ein Klick überspringt die Szene. Danach ist das Bild schwarz.

const VOSS := "res://assets/characters/voss3d/voss.glb"
const CliffPath := preload("res://game/rooms/area_52_cliff_path.gd")
const BOX := CliffPath.BOX
const COLOR := Color(0.40, 0.42, 0.52)
## Weg (x, z): Anfang auf dem Pfad, Platz am Kasten; nach dem Schnitt der Weg auf das Podest der Holztreppe
const START := Vector2(28.6, -1.5)
const AT_BOX := Vector2(BOX.x, -2.74)
const TO_SEA := Vector2(42.4, 0.6)
const THROW_AT := Vector2(44.5, 0.6)
## Wurf: Anfangsgeschwindigkeit der Dose (m/s)
const THROW := Vector3(8.0, 6.8, 3.1)
## s vom Kontakt der Bewegung bis zum Loslassen
const RELEASE := 0.17
const BIRD_TIME := 3.0
const AMBIENCE := preload("res://assets/sounds/night_island.ogg")
const STEPS := preload("res://assets/sounds/night_steps.ogg")
const LID := preload("res://assets/sounds/nest_box_lid.ogg")
const FLUTTER := preload("res://assets/sounds/petrel_flutter.ogg")
const BIRD_SIZE := 0.6                     # im Vergleich zur Seeschwalbe

signal done

var _room: CliffPath
var _voss: Npc3D
var _focus := Node3D.new()
var _tin: Node3D
var _in_hand := false
var _flying := Vector3.ZERO
var _bird := MultiMeshInstance3D.new()
var _bird_age := -1.0


static func play() -> void:
	var main = Game.main
	if Game.fast:
		print("[Szene] Nacht an Kasten 12")
		return
	await main._wait_for_model("area_52_cliff_path")
	main._load_room("area_52_cliff_path", "")
	var scene := Night.new()
	main.room.add_child(scene)
	scene._run(main.room)
	await main.ui.until_or_skip(scene.done)
	main.ui.fade.color.a = 1.0
	# auch beim Überspringen: laufende Abläufe enden mit ihren Knoten
	scene._voss.queue_free()
	scene.queue_free()


func _run(room: CliffPath) -> void:
	_room = room
	room.set_night()
	_tin = room._node("tool_tin")
	(_tin as MeshInstance3D).material_override.albedo_color = Color(3.5, 3.6, 4.0)       # blankes Blech im Mondlicht
	_voss = room.add_npc3d("voss", VOSS, room._at(START), -90.0, 0.94)
	for mi: MeshInstance3D in _voss.parts.values():
		(mi.get_surface_override_material(0) as BaseMaterial3D).albedo_color *= COLOR
	_build_bird()
	add_child(_focus)
	room.camera.target = _focus
	_look(Vector2(24.2, -2.4), -6.0, 5.0, 6.4)
	room.camera.snap()
	Game.main.ui.fade_in(1.2)
	_play(AMBIENCE)
	var steps := _play(STEPS)
	await _voss.walk([Vector2(25.5, -1.9), AT_BOX], 180.0)
	steps.stop()
	_look(Vector2(BOX.x, -3.0), 32.0, 16.0, 2.7)
	await Game.wait(0.7)
	await _voss.act(Player3D.GESTURES["hip"], _open)
	await Game.wait(0.5)
	await _voss.act("PickUp_Table", func(): _in_hand = true)
	# Schnitt: von hinten vor dem Meer
	_voss.place(_room._at(TO_SEA), 90.0)
	_look(Vector2(44.2, 0.6), -97.0, -5.0, 3.9)
	_room.camera.snap()
	steps.play(5.0)
	await _voss.walk([THROW_AT], 90.0)
	steps.stop()
	await Game.wait(0.3)
	await _voss.act("Throw_Object", _let_go)
	await Game.wait(0.8)
	await Game.main.ui.fade_out(1.6)
	done.emit()


func _look(at: Vector2, yaw: float, pitch: float, dist: float) -> void:
	_focus.position = _room._at(at)
	_room.camera.view(yaw, pitch, dist)


func _play(sound: AudioStream) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = sound
	add_child(p)
	p.play()
	return p


func _open() -> void:
	_play(LID)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(_room._node("tool_lid"), "rotation:x", deg_to_rad(CliffPath.LID_OPEN), 0.5)
	await Game.wait(0.25)
	_play(FLUTTER)
	_bird_age = 0.0
	_bird.show()


func _let_go() -> void:
	await Game.wait(RELEASE)
	_in_hand = false
	_flying = THROW
	_tin.scale *= 2.0        # sonst sind es im Flug nur ein paar Pixel


func _build_bird() -> void:
	var m := ShaderMaterial.new()
	m.shader = preload("res://game/room3d/shaders/seabird.gdshader")
	m.set_shader_parameter("tint", Color(0.42, 0.48, 0.62))
	_bird.multimesh = MultiMesh.new()
	_bird.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_bird.multimesh.use_custom_data = true
	_bird.multimesh.mesh = Seabirds.bird_mesh()
	_bird.multimesh.instance_count = 1
	_bird.multimesh.set_instance_transform(0, Transform3D.IDENTITY)
	_bird.multimesh.set_instance_custom_data(0, Color(0.3, 1.7, 0, 0))
	_bird.material_override = m
	_bird.hide()
	add_child(_bird)


## Flatternd aus dem Kasten, einen Bogen über die Mauer, hinaus aufs Meer
func _bird_path(t: float) -> Vector3:
	return BOX + Vector3(0.35 * sin(t * 3.6) + 0.35 * t * t, 0.2 + 0.75 * t + 0.05 * t * t + 0.05 * sin(t * 11.0), 0.2 * sin(t * 3.0) - 0.45 * t * t)


func _process(dt: float) -> void:
	if _in_hand:
		_tin.global_position = _voss.hand()
	elif _flying != Vector3.ZERO:
		_flying.y -= 9.81 * dt
		_tin.global_position += _flying * dt
		_tin.rotate_x(-14.0 * dt)
	if _bird_age >= 0.0:
		_bird_age += dt
		var p := _bird_path(_bird_age)
		_bird.global_position = p
		_bird.global_basis = Basis.looking_at(_bird_path(_bird_age + 0.05) - p).scaled(Vector3.ONE * BIRD_SIZE)
		_bird.visible = _bird_age < BIRD_TIME
