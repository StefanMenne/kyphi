class_name AntennaMap
extends Node3D
## Hologramm über dem Kartentisch der Außenbeobachtung: das Antennenfeld als Drahtgitter in Cyan, darüber Ringe, die von
## der großen Antenne ausgehen. Dreht sich langsam.

const CYAN := Color(0.25, 0.85, 1.0)
const RADIUS := 0.78
const REACH := 330.0                     # m, so weit reicht die Karte
const TALL := 1.2                        # Überhöhung
const BIG := 0.36                        # Höhe der großen Antenne auf der Karte

var _rings: Array[MeshInstance3D] = []
var _t := 0.0


## tips: Spitzen in Metern, zuerst die große Antenne
func setup(tips: Array[Vector3]) -> void:
	var lines := ImmediateMesh.new()
	lines.surface_begin(Mesh.PRIMITIVE_LINES)
	for i in 5:
		_circle(lines, Vector3.ZERO, RADIUS * (i + 1) / 5.0, 72, Color(CYAN, 0.35 if i < 4 else 0.9))
	for i in 24:
		var d := Vector3(cos(TAU * i / 24.0), 0, sin(TAU * i / 24.0))
		_line(lines, d * RADIUS * 0.2, d * RADIUS, Color(CYAN, 0.16))
	var main := tips[0]
	for tip in tips:
		var p := Vector3(tip.x - main.x, 0, tip.z - main.z) * RADIUS / REACH
		if p.length() < RADIUS:
			_tower(lines, p, BIG if tip == main else maxf(tip.y, 20.0) * TALL * RADIUS / REACH, 1.0 if tip == main else 0.6)
	lines.surface_end()
	_add(lines)
	for i in 3:
		var ring := ImmediateMesh.new()
		ring.surface_begin(Mesh.PRIMITIVE_LINES)
		_circle(ring, Vector3.ZERO, 1.0, 72, CYAN)
		ring.surface_end()
		_rings.append(_add(ring))


func _add(mesh: Mesh) -> MeshInstance3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	add_child(mi)
	return mi


func _line(mesh: ImmediateMesh, a: Vector3, b: Vector3, c: Color) -> void:
	for p in [a, b]:
		mesh.surface_set_color(c)
		mesh.surface_add_vertex(p)


func _circle(mesh: ImmediateMesh, at: Vector3, r: float, n: int, c: Color) -> void:
	for i in n:
		_line(mesh, at + Vector3(cos(TAU * i / n), 0, sin(TAU * i / n)) * r, at + Vector3(cos(TAU * (i + 1) / n), 0, sin(TAU * (i + 1) / n)) * r, c)


## Gittermast mit Schüssel
func _tower(mesh: ImmediateMesh, at: Vector3, h: float, bright: float) -> void:
	var c := Color(CYAN, bright)
	var w := h * 0.13
	var up := Vector3(0, h * 0.8, 0)
	var last := Vector3.ZERO
	for i in 5:
		var d := Vector3(cos(TAU * i / 4.0 + PI / 4), 0, sin(TAU * i / 4.0 + PI / 4))
		if i > 0:
			for k in 4:
				var a := k / 4.0
				var b := (k + 1) / 4.0
				var wide := func(t: float): return w * (1.0 - 0.8 * sqrt(t))
				_line(mesh, at + up * a + last * wide.call(a), at + up * b + d * wide.call(b), Color(CYAN, bright * 0.5))
				_line(mesh, at + up * a + d * wide.call(a), at + up * b + d * wide.call(b), c)
		last = d
	_circle(mesh, at + Vector3(0, h * 0.9, 0), h * 0.2, 20, c)
	for i in 10:
		var d := Vector3(cos(TAU * i / 10.0), 0, sin(TAU * i / 10.0))
		_line(mesh, at + up, at + Vector3(0, h * 0.9, 0) + d * h * 0.2, Color(CYAN, bright * 0.6))
	_line(mesh, at + up, at + Vector3(0, h, 0), c)


func _process(dt: float) -> void:
	_t += dt
	rotation.y = _t * 0.06
	for i in 3:
		var k := fposmod(_t * 0.16 + i / 3.0, 1.0)
		_rings[i].scale = Vector3.ONE * maxf(k * RADIUS, 0.001)
		_rings[i].position.y = BIG
		(_rings[i].material_override as StandardMaterial3D).albedo_color.a = (1.0 - k) * 0.9
