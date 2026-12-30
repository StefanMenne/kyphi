class_name RouteMap
extends Node3D
## Leuchtende Streckenkarte im Zug (Meter, Mitte im Ursprung, Vorderseite +z): fünf Ziele, mit Linien an einen Stern
## in der Mitte gehängt. Die Scheiben der Ziele heißen st_<ziel> und dienen als Hotspots.

const LINE := Color(0.25, 0.85, 0.95)
const DOT := Color(0.75, 1.0, 1.0)
const HERE := Color(1.0, 0.72, 0.3)
const DARK := Color(0.2, 0.32, 0.38)
const DISC_R := 0.10

## Ziel -> {pos, core, glow, line, label} (Knoten; pos in der Karte)
var _stops := {}
var _train := Node3D.new()


## stations: Ziel -> [Name, Punkt (x, y) auf der Karte]
func setup(stations: Dictionary) -> void:
	_star(DOT)
	for sid: String in stations:
		var at := Vector3(stations[sid][1].x, stations[sid][1].y, 0)
		var disc := _disc("st_" + sid, DISC_R, Color(0.1, 0.35, 0.42, 0.35))
		disc.position = at
		var label := Label3D.new()
		label.text = stations[sid][0]
		label.pixel_size = 0.0012
		label.font_size = 64
		label.outline_size = 0
		# auf der Seite, auf der keine Linie ankommt
		label.position = at + Vector3(0, 0.15 if at.x == 0.0 else -0.16, 0.004)
		add_child(label)
		_stops[sid] = {"pos": at, "core": _disc("core_" + sid, 0.032, DOT, at + Vector3(0, 0, 0.004)), "glow": _glow(at, 0.34),
			"line": _line(at), "label": label}
	add_child(_train)
	_train.add_child(_mesh(_round(0.02), _flat(HERE)))
	_train.add_child(_glow_mesh(0.22, HERE))
	_train.hide()


## Als Spiegelbild: durchsichtige Teile vor dem Boden zeichnen (render_priority -1), damit er sie dämpft
func below_floor() -> void:
	for g: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
		if g is Label3D:
			(g as Label3D).render_priority = -2
		elif g.material_override.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			g.material_override.render_priority = -2


func mark(current: String, reachable: Callable) -> void:
	for sid: String in _stops:
		var color := HERE if sid == current else (DOT if reachable.call(sid) else DARK)
		_tint(_stops[sid]["core"], color)
		_tint(_stops[sid]["glow"], color)
		_tint(_stops[sid]["line"], LINE if sid != current else HERE)
		(_stops[sid]["label"] as Label3D).modulate = color.lerp(Color.WHITE, 0.4)


## Lichtpunkt fährt nach delay in time Sekunden von a über den Stern nach b
func ride(a: String, b: String, delay: float, time: float) -> void:
	_train.position = _stops[a]["pos"] + Vector3(0, 0, 0.008)
	_train.show()
	var t := create_tween()
	t.tween_interval(delay)
	t.tween_property(_train, "position", Vector3(0, 0, 0.008), time / 2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(_train, "position", _stops[b]["pos"] + Vector3(0, 0, 0.008), time / 2) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


## Karte durchsichtig werden lassen (k = 0) oder zeigen (1)
func fade(k: float) -> void:
	visible = k > 0.0
	for g: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
		if g is Label3D:
			(g as Label3D).modulate.a = k
			continue
		var m := g.material_override as StandardMaterial3D
		if not m.has_meta("alpha"):
			m.set_meta("alpha", m.albedo_color.a)
			m.set_meta("solid", m.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
		m.albedo_color.a = m.get_meta("alpha") * k
		if m.get_meta("solid"):
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA if k < 1.0 else BaseMaterial3D.TRANSPARENCY_DISABLED


func _flat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color
	if color.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


func _tint(mi: MeshInstance3D, color: Color) -> void:
	var m := mi.material_override as StandardMaterial3D
	m.albedo_color = Color(color, m.albedo_color.a)


func _mesh(mesh: Mesh, material: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = material
	return mi


## Runde Scheibe, die nach vorn zeigt
func _round(r: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 32:
		for q: Vector2 in [Vector2.ZERO, Vector2.from_angle(-TAU * (i + 1) / 32) * r, Vector2.from_angle(-TAU * i / 32) * r]:
			st.add_vertex(Vector3(q.x, -q.y, 0))
	return st.commit()


func _disc(n: String, r: float, color: Color, at := Vector3.ZERO) -> MeshInstance3D:
	var mi := _mesh(_round(r), _flat(color))
	(mi.material_override as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	if n != "":
		mi.name = n
	mi.position = at
	add_child(mi)
	return mi


func _glow_mesh(size: float, color: Color) -> MeshInstance3D:
	var quad := QuadMesh.new()
	quad.size = Vector2(size, size)
	var m := _flat(Color(color, 0.55))
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_texture = SoftShadow._blob_texture()
	var mi := _mesh(quad, m)
	mi.set_meta("glass", true)      # hält keinen Klick auf
	return mi


func _glow(at: Vector3, size: float) -> MeshInstance3D:
	var mi := _glow_mesh(size, DOT)
	mi.position = at + Vector3(0, 0, 0.002)
	add_child(mi)
	return mi


## Linie vom Stern zum Ziel, mit Abstand an beiden Enden
func _line(to: Vector3) -> MeshInstance3D:
	var box := BoxMesh.new()
	box.size = Vector3(to.length() - 0.13 - DISC_R, 0.006, 0.001)
	var mi := _mesh(box, _flat(LINE))
	mi.position = to.normalized() * (0.13 + box.size.x / 2)
	mi.rotation.z = atan2(to.y, to.x)
	add_child(mi)
	return mi


## Vierzackiger Stern in der Mitte
func _star(color: Color) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 8:
		var a := Vector2.from_angle(TAU * i / 8) * (0.085 if i % 2 == 0 else 0.02)
		var b := Vector2.from_angle(TAU * (i + 1) / 8) * (0.02 if i % 2 == 0 else 0.085)
		for q: Vector2 in [Vector2.ZERO, b, a]:
			st.add_vertex(Vector3(q.x, q.y, 0.004))
	var mi := _mesh(st.commit(), _flat(color))
	(mi.material_override as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	add_child(mi)
	_glow(Vector3.ZERO, 0.42)
