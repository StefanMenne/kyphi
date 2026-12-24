class_name AntarcticSky
extends Node3D
## Himmel über der Anlage in der Antarktis: das Rundumbild (Knoten sky) mit bewegtem Polarlicht (Textur von
## sky_aurora) und violette Blitze zwischen den Antennenspitzen (sky_tips). Gebaut in kyphi-assets/rooms3d
## (build/outdoor.py). Aufruf in build() des Raums, nach mirror_in_floor.

const SKY := preload("res://game/room3d/shaders/sky.gdshader")
const FOGGED := preload("res://game/room3d/shaders/fogged.gdshader")
const VIOLET := Color(0.62, 0.38, 1.0)
const FLASH_TIME := 0.38
## Blitze zeichnet das Spiel etwas vor der Himmelskugel
const NEARER := 0.96

## Antennenspitzen als Richtung und Abstand von der Mitte der Himmelskugel (m)
var tips: Array[Vector3] = []
var _center: Vector3
var _radius: float
var _skies: Array[ShaderMaterial] = []
var _bolts := ImmediateMesh.new()
var _bolt_material := StandardMaterial3D.new()
var _wait := 2.0
var _flash := 0.0


func setup(room: Room3D, center: Vector3, floor_radius := 0.0) -> void:
	_center = center
	var aurora: Texture2D = (room._node("sky_aurora").material_override as StandardMaterial3D).albedo_texture
	for node in room._with_mirror("sky"):
		var m := ShaderMaterial.new()
		m.shader = SKY
		m.set_shader_parameter("body", (node.material_override as StandardMaterial3D).albedo_texture)
		m.set_shader_parameter("aurora", aurora)
		m.set_shader_parameter("floor_radius", floor_radius)
		m.set_shader_parameter("mirrored", not _skies.is_empty())
		node.material_override = m
		_skies.append(m)
	_radius = room._node("sky").mesh.get_aabb().size.x / 2.0
	var v: PackedVector3Array = room._node("sky_tips").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for p in v:
		if tips.all(func(t: Vector3): return t.distance_to(p - center) > 0.5):
			tips.append(p - center)
	for n in ["sky_aurora", "sky_tips"]:
		room.show_part(n, false)
	room.camera.far = _radius * 1.3
	_bolt_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_bolt_material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_bolt_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_bolt_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_bolt_material.vertex_color_use_as_albedo = true
	var mi := MeshInstance3D.new()
	mi.mesh = _bolts
	mi.position = center
	mi.material_override = _bolt_material
	mi.custom_aabb = AABB(Vector3.ONE * -_radius, Vector3.ONE * 2.0 * _radius)
	add_child(mi)
	room.add_child(self)


## Lichtstrahl von der Spitze einer Antenne in den Himmel
func beam(tip: Vector3) -> void:
	var mesh := ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 6:
		var d := Vector3(cos(PI * k / 6.0), 0, sin(PI * k / 6.0))
		for s: float in [-1.0, 1.0]:
			var steps := 8
			for i in steps:
				var h0 := 110.0 * i / steps
				var h1 := 110.0 * (i + 1) / steps
				var c0 := Color(0.15, 0.95, 0.5, 0.16 * exp(-h0 / 35.0))
				var c1 := Color(0.15, 0.95, 0.5, 0.16 * exp(-h1 / 35.0))
				var a := Vector3(0, h0, 0)
				var b := Vector3(0, h1, 0)
				var wa := d * s * (0.5 + h0 * 0.10)
				var wb := d * s * (0.5 + h1 * 0.10)
				for v: Array in [[a, c0], [b, c1], [b + wb, Color(c1, 0)], [a, c0], [b + wb, Color(c1, 0)], [a + wa, Color(c0, 0)]]:
					mesh.surface_set_color(v[1])
					mesh.surface_add_vertex(v[0])
	mesh.surface_end()
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = tip
	mi.material_override = _bolt_material.duplicate()
	add_child(mi)


## Nebel wie im Rundumbild auf alle undurchsichtigen Teile eines Modells
static func fog(model: Node3D) -> void:
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var old := mi.material_override as StandardMaterial3D
		if old and old.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
			var m := ShaderMaterial.new()
			m.shader = FOGGED
			m.set_shader_parameter("albedo", old.albedo_texture)
			mi.material_override = m


func _process(dt: float) -> void:
	_wait -= dt
	if _wait <= 0.0:
		_wait = randf_range(1.5, 6.0)
		_flash = 1.0
		_strike()
	if _flash > 0.0:
		_flash = maxf(_flash - dt / FLASH_TIME, 0.0)
		# flackert beim Verlöschen
		var glow := _flash * (0.55 + 0.45 * signf(sin(_flash * 26.0)))
		_bolt_material.albedo_color = Color(1, 1, 1, glow)
		for m in _skies:
			m.set_shader_parameter("flash", 0.35 * glow)
		if _flash == 0.0:
			_bolts.clear_surfaces()


## Blitz von einer Spitze zu einer benachbarten oder hinauf ins Polarlicht
func _strike() -> void:
	var from: Vector3 = tips.pick_random()
	var near := tips.filter(func(t: Vector3): return t != from and t.normalized().angle_to(from.normalized()) < 0.35)
	var a := from.normalized()
	var b := (a + Vector3(randf_range(-0.12, 0.12), randf_range(0.2, 0.4), randf_range(-0.12, 0.12))).normalized()
	if not near.is_empty() and randf() < 0.7:
		b = (near.pick_random() as Vector3).normalized()
	_bolts.clear_surfaces()
	_bolts.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var line := _jagged(a, b, 6)
	_ribbon(line, 0.0012)
	for i in 2:
		var at: Vector3 = line[randi_range(8, line.size() - 9)]
		_ribbon(_jagged(at, (at + Vector3(randf_range(-0.1, 0.1), randf_range(-0.02, 0.12), randf_range(-0.1, 0.1))).normalized(), 5), 0.0006)
	_bolts.surface_end()


## Zackenlinie durch fortgesetztes Halbieren, auf der Einheitskugel; mit leichtem Bogen nach oben
func _jagged(a: Vector3, b: Vector3, depth: int) -> Array[Vector3]:
	var line: Array[Vector3] = [a, b]
	var off := a.distance_to(b) * 0.16
	for k in depth:
		var next: Array[Vector3] = [line[0]]
		for i in range(1, line.size()):
			var mid := (line[i - 1] + line[i]) / 2.0 + Vector3(randf_range(-off, off), randf_range(-off, off), randf_range(-off, off))
			if k == 0:
				mid.y += off
			next.append(mid.normalized())
			next.append(line[i])
		line = next
		off *= 0.52
	return line


## Heller Kern und breiter Schein; width als Winkel
func _ribbon(line: Array[Vector3], width: float) -> void:
	for layer: Array in [[7.0, Color(VIOLET, 0.0), 0.35], [1.0, Color(0.92, 0.86, 1.0, 0.7), 1.0]]:
		for i in range(1, line.size()):
			var a := line[i - 1]
			var b := line[i]
			var side: Vector3 = a.cross(b - a).normalized() * width * layer[0]
			var core: Color = Color(layer[1], 1.0) * Color(1, 1, 1, layer[2])
			for s: float in [-1.0, 1.0]:
				_quad(a, b, side * s, core, layer[1])


func _quad(a: Vector3, b: Vector3, side: Vector3, core: Color, edge: Color) -> void:
	var r := _radius * NEARER
	for v: Array in [[a, core], [b, core], [b + side, edge], [a, core], [b + side, edge], [a + side, edge]]:
		_bolts.surface_set_color(v[1])
		_bolts.surface_add_vertex(v[0] * r)
