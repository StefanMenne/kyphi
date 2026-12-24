class_name HeatingBoard
extends Node3D
## Schalttafel der Leiterheizung an der Wand des Kontrollraums: Beschriftung, Lampen und Stellung der sechs Drehschalter
## (Teile tool_knob_1..6 des Raums). Der Knoten liegt in der Mitte der Tafel, seine Vorderseite zeigt nach +z.
## Maße wie heating_panel() in kyphi-assets/rooms3d/antarctica_control_room/scene.py.

const STATES := ["Aus", "Low", "High"]
const ANGLES := [-45.0, 0.0, 45.0]
const LAMP := [Color(0.10, 0.10, 0.10), Color(1.0, 0.72, 0.22), Color(1.0, 0.24, 0.15)]
const PITCH := 0.155          # Abstand der Schalter (m)
const KNOB_Y := 0.02
const FRONT := 0.156          # Vorderseite der Tafel

var _knobs: Array[Node3D] = []
var _lamps: Array[StandardMaterial3D] = []


## Mitte des Schalters i (0..5) auf der Tafel
static func knob_at(i: int) -> Vector3:
	return Vector3((i - 2.5) * PITCH, KNOB_Y, FRONT)


func _init(knobs: Array[Node3D]) -> void:
	_knobs = knobs
	_text("LEITERHEIZUNG ANTENNE", Vector3(0, 0.185, FRONT), 0.034, Color(0.06, 0.065, 0.07))
	for i in knobs.size():
		var c := knob_at(i)
		for s in STATES.size():
			var a := deg_to_rad(ANGLES[s])
			_text(STATES[s], c + Vector3(sin(a) * 0.084, cos(a) * 0.084, 0), 0.0105, Color(0.85, 0.87, 0.88))
		_text("Ebene %d" % (i + 1), Vector3(c.x, -0.145, FRONT), 0.013, Color(0.06, 0.065, 0.07))
		_lamps.append(_lamp(Vector3(c.x, -0.095, FRONT)))


## levels: Stufe 0..2 je Schalter
func show_levels(levels: Array) -> void:
	for i in _knobs.size():
		# die Schalter sind auf Low (oben) eingebrannt; Drehachse ist die Normale der Tafel
		_knobs[i].rotation.x = deg_to_rad(ANGLES[int(levels[i])])
		_lamps[i].albedo_color = LAMP[int(levels[i])]


func _text(text: String, pos: Vector3, height: float, color: Color) -> void:
	var l := Label3D.new()
	l.text = text
	l.font_size = 64
	l.pixel_size = height / 64.0 * 1.35
	l.outline_size = 0
	l.modulate = color
	l.position = pos
	l.double_sided = false
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	add_child(l)


func _lamp(pos: Vector3) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var ball := SphereMesh.new()
	ball.radius = 0.011
	ball.height = 0.022
	ball.material = m
	var mi := MeshInstance3D.new()
	mi.mesh = ball
	mi.position = pos
	add_child(mi)
	return m
