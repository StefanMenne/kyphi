class_name Island
extends Node3D
## Insel von Area 52 im Freien: Himmel, Meer, Gras im Wind und die Höhe des Geländes. Höhen und Grasbüschel stecken als Daten
## im Modell des Raums (leerer Knoten island, geschrieben von kyphi-assets/rooms3d/build/island.py). Aufruf in build() des Raums.

const SKY := preload("res://assets/outdoor/island_sky.png")
const SEA_Y := -14.0
const SEA_RADIUS := 1400.0
const FAR := 1800.0
## Pflasterweg zur Vogelwarte wie in yard.py (WAY): halbe Breite, Höhe über dem Gelände (m)
const WAY: PackedVector2Array = [Vector2(28.1, -4.6), Vector2(27.5, -6.9), Vector2(26.5, -9.2), Vector2(24.6, -11.0), Vector2(23.2, -12.4), Vector2(22.9, -13.65)]
const WAY_HALF := 0.62
const WAY_LIFT := 0.035
## Gras: Kantenlänge einer Kachel und Sichtweite (m)
const TILE := 5.0
const GRASS_RANGE := 24.0
## Sonne wie beim Einbrennen (island.py: SUN)
const SUN := Vector3(-0.50, -0.62, -0.60)

var _x := 0.0
var _z := 0.0
var _step := 1.0
var _rows := 1
var _heights := PackedFloat32Array()
var _materials: Array[ShaderMaterial] = []
var _sea_material: ShaderMaterial
var _waves: NoiseTexture2D


func setup(room: Room3D) -> void:
	var source := room._model.find_child("island", true, false)
	var data: Dictionary = JSON.parse_string(source.get_meta("extras")["data"])
	_x = data["x"]
	_z = data["z"]
	_step = data["step"]
	_rows = data["rows"]
	_heights = PackedFloat32Array(data["heights"])
	_sky(room._env)
	_sea()
	_grass(PackedFloat32Array(data["grass"]))
	room.camera.far = FAR
	room.camera.ground = height
	room.add_child(self)


## Höhe des Geländes samt Pflasterweg an (x, z)
func height(p: Vector2) -> float:
	return _terrain(p) + _way(p)


func normal(p: Vector2) -> Vector3:
	var d := 0.25
	return Vector3(_terrain(p - Vector2(d, 0)) - _terrain(p + Vector2(d, 0)), 2.0 * d, _terrain(p - Vector2(0, d)) - _terrain(p + Vector2(0, d))).normalized()


func _way(p: Vector2) -> float:
	if absf(p.x - 25.5) > 3.6 or absf(p.y + 9.1) > 5.0:
		return 0.0
	var away := INF
	for i in WAY.size() - 1:
		away = minf(away, p.distance_to(Geometry2D.get_closest_point_to_segment(p, WAY[i], WAY[i + 1])))
	return WAY_LIFT * (1.0 - smoothstep(WAY_HALF - 0.15, WAY_HALF, away))


## Außerhalb des Rasters gilt sein Rand
func _terrain(p: Vector2) -> float:
	var cols := _heights.size() / _rows
	var a := clampf((p.x - _x) / _step, 0.0, cols - 1.001)
	var b := clampf((p.y - _z) / _step, 0.0, _rows - 1.001)
	var i := int(a)
	var j := int(b)
	var k := i * _rows + j
	return lerpf(lerpf(_heights[k], _heights[k + 1], b - j), lerpf(_heights[k + _rows], _heights[k + _rows + 1], b - j), a - i)


func set_night(on: bool) -> void:
	for m in _materials:
		m.set_shader_parameter("night", 1.0 if on else 0.0)


func _material(shader: Shader) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader
	_materials.append(m)
	return m


func _sky(env: Environment) -> void:
	var m := _material(preload("res://game/room3d/shaders/island_sky.gdshader"))
	m.set_shader_parameter("picture", SKY)
	m.set_shader_parameter("aspect", float(SKY.get_width()) / SKY.get_height())
	env.sky = Sky.new()
	env.sky.sky_material = m
	env.sky.radiance_size = Sky.RADIANCE_SIZE_32
	env.background_mode = Environment.BG_SKY
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED


func _sea() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * SEA_RADIUS * 2.0
	var mi := MeshInstance3D.new()
	mi.mesh = plane
	mi.position.y = SEA_Y
	_sea_material = _material(preload("res://game/room3d/shaders/island_sea.gdshader"))
	_sea_material.set_shader_parameter("waves", wave_texture())
	mi.material_override = _sea_material
	add_child(mi)


## Wellen als nahtlose Normalenkarte
func wave_texture() -> Texture2D:
	if _waves == null:
		_waves = NoiseTexture2D.new()
		_waves.noise = FastNoiseLite.new()
		(_waves.noise as FastNoiseLite).frequency = 0.022
		_waves.width = 256
		_waves.height = 256
		_waves.seamless = true
		_waves.as_normal_map = true
		_waves.bump_strength = 6.0
	return _waves


## Brandung: weißer Schaum am Ufer, wo das Höhenraster aus dem Meer ragt
func add_surf() -> void:
	var cols := _heights.size() / _rows
	var land := Image.create_empty(cols, _rows, false, Image.FORMAT_L8)
	for i in cols:
		for j in _rows:
			land.set_pixel(i, j, Color.WHITE if _heights[i * _rows + j] > SEA_Y else Color.BLACK)
	# weich: so wird aus dem Umriss der Abstand zum Ufer
	land.resize(cols / 20, _rows / 20, Image.INTERPOLATE_LANCZOS)
	land.resize(cols, _rows, Image.INTERPOLATE_CUBIC)
	_sea_material.set_shader_parameter("shore", ImageTexture.create_from_image(land))
	_sea_material.set_shader_parameter("shore_area", Vector4(_x - _step / 2.0, _z - _step / 2.0, cols * _step, _rows * _step))


## grass: je Büschel x, y, z, Größe, Sonne 0..1, Art (0 Gras, 1 trocken, 2 Grasnelke)
func _grass(grass: PackedFloat32Array) -> void:
	var m := _material(preload("res://game/room3d/shaders/grass.gdshader"))
	var meshes: Array[ArrayMesh] = [_tuft(false), _tuft(true)]
	var tiles := {}                          # Kachel und Netz -> Büschel (Anfang in grass)
	for i in range(0, grass.size(), 6):
		var key := Vector3i(floori(grass[i] / TILE), floori(grass[i + 2] / TILE), 1 if grass[i + 5] == 2.0 else 0)
		if not tiles.has(key):
			tiles[key] = []
		tiles[key].append(i)
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 52
	for key: Vector3i in tiles:
		var corner := Vector3(key.x * TILE, 0, key.y * TILE)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = meshes[key.z]
		mm.instance_count = tiles[key].size()
		for n in mm.instance_count:
			var i: int = tiles[key][n]
			var b := Basis(Vector3.UP, rnd.randf() * TAU).scaled(Vector3(1, grass[i + 3], 1))
			mm.set_instance_transform(n, Transform3D(b, Vector3(grass[i], grass[i + 1], grass[i + 2]) - corner))
			mm.set_instance_custom_data(n, Color(rnd.randf(), grass[i + 4], 1.0 if grass[i + 5] == 1.0 else 0.0))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.position = corner
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = GRASS_RANGE
		add_child(mi)


## Büschel aus einzelnen Halmen, wahlweise mit Grasnelken
func _tuft(flowers: bool) -> ArrayMesh:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 7
	var v := PackedVector3Array()
	var uv := PackedVector2Array()
	for i in 9:
		var foot := Vector3(rnd.randf_range(-0.17, 0.17), -0.02, rnd.randf_range(-0.17, 0.17))
		var side := Vector3.RIGHT.rotated(Vector3.UP, rnd.randf() * TAU) * 0.0085
		v.append_array([foot - side, foot + side, foot + Vector3(rnd.randf_range(-0.07, 0.07), rnd.randf_range(0.11, 0.27), rnd.randf_range(-0.07, 0.07))])
		uv.append_array([Vector2.ZERO, Vector2.ZERO, Vector2(0, 1)])
	for i in 4 if flowers else 0:
		var head := Vector3(rnd.randf_range(-0.15, 0.15), rnd.randf_range(0.14, 0.23), rnd.randf_range(-0.15, 0.15))
		for k in 5:
			var a := k * TAU / 5.0
			var b := a + TAU / 5.0
			v.append_array([head + Vector3(cos(a), 0, sin(a)) * 0.02, head + Vector3(cos(b), 0, sin(b)) * 0.02, head + Vector3(0, 0.02, 0)])
			uv.append_array([Vector2(1, 0.4), Vector2(1, 0.4), Vector2(1, 1)])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_TEX_UV] = uv
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.custom_aabb = AABB(Vector3(-0.4, -0.05, -0.4), Vector3(0.8, 0.55, 0.8))
	return mesh
