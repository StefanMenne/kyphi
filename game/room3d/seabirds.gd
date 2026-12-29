class_name Seabirds
extends MultiMeshInstance3D
## Seeschwalben vor einer Klippe: ein paar kreisen immer, rise() lässt die ganze Kolonie von unten auffliegen und aufs Meer
## hinaus ziehen. Der Knoten steht an der Kante der Klippe, das Meer liegt in Richtung -z.

const CIRCLING := 9
const COLONY := 320
const RISE_TIME := 11.0                 # s, danach ist die Kolonie außer Sicht
const SPAN := 0.75                      # m, Spannweite

var _seeds: Array[Vector4] = []
var _time := 0.0
## s seit dem Auffliegen, negativ: die Kolonie sitzt unten
var _risen := -1.0


func _init() -> void:
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = bird_mesh()
	multimesh.instance_count = CIRCLING + COLONY
	multimesh.visible_instance_count = CIRCLING
	custom_aabb = AABB(Vector3(-60, -30, -60), Vector3(120, 70, 62))
	cast_shadow = SHADOW_CASTING_SETTING_OFF
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 52
	for i in CIRCLING + COLONY:
		_seeds.append(Vector4(rnd.randf(), rnd.randf(), rnd.randf(), rnd.randf()))
		multimesh.set_instance_custom_data(i, Color(rnd.randf(), rnd.randf_range(0.8, 1.25), 0, 0))
	material_override = ShaderMaterial.new()
	(material_override as ShaderMaterial).shader = preload("res://game/room3d/shaders/seabird.gdshader")


## Rumpf und zwei geknickte Flügel; die Flügel schlägt der Shader
static func bird_mesh() -> ArrayMesh:
	var h := SPAN / 2.0
	var tris: Array[Vector3] = [Vector3(0, 0, -0.20), Vector3(0.035, 0, 0.0), Vector3(-0.035, 0, 0.0),
		Vector3(0.035, 0, 0.0), Vector3(0, 0, 0.22), Vector3(-0.035, 0, 0.0)]
	for s: float in [-1.0, 1.0]:
		var inner := [Vector3(0, 0, -0.07), Vector3(0, 0, 0.07), Vector3(s * h * 0.5, 0, -0.10), Vector3(s * h * 0.5, 0, 0.01)]
		tris.append_array([inner[0], inner[2], inner[1], inner[2], inner[3], inner[1], inner[2], Vector3(s * h, 0, 0.05), inner[3]])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = PackedVector3Array(tris)
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return mesh


func rise() -> void:
	_risen = 0.0
	multimesh.visible_instance_count = CIRCLING + COLONY


func _process(dt: float) -> void:
	_time += dt
	for i in CIRCLING:
		_fly(i, _circle(_seeds[i], _time), _circle(_seeds[i], _time + 0.1))
	if _risen < 0.0:
		return
	_risen += dt
	if _risen > RISE_TIME:
		_risen = -1.0
		multimesh.visible_instance_count = CIRCLING
		return
	for i in range(CIRCLING, CIRCLING + COLONY):
		_fly(i, _burst(_seeds[i], _risen), _burst(_seeds[i], _risen + 0.1))


func _fly(i: int, p: Vector3, ahead: Vector3) -> void:
	# Vor dem Abflug bewegt sich der Vogel noch nicht
	var b := Basis.looking_at(ahead - p) if not ahead.is_equal_approx(p) else Basis.IDENTITY
	multimesh.set_instance_transform(i, Transform3D(b, p))


func _circle(s: Vector4, t: float) -> Vector3:
	var a := s.x * TAU + t * lerpf(0.22, 0.40, s.y) * (1.0 if s.z > 0.4 else -1.0)
	var r := lerpf(5.0, 13.0, s.y)
	return Vector3(lerpf(-9, 9, s.w) + r * cos(a), lerpf(-1.0, 9.0, s.z) + 0.6 * sin(t * 0.7 + s.x * 9.0), -22.0 - 10.0 * s.x + r * 0.7 * sin(a))


## Bahn eines Vogels der Kolonie: steil von der Klippe hoch, im Bogen über das Tor, dann hinaus
func _burst(s: Vector4, t: float) -> Vector3:
	var u := maxf(t - s.x * 1.8, 0.0)
	var up := 1.0 - exp(-u * lerpf(0.45, 0.8, s.y))
	var swirl := s.z * TAU + u * lerpf(0.7, 1.3, s.w)
	var r := 1.0 + 5.0 * up
	return Vector3(lerpf(-13, 13, s.w) + r * cos(swirl) + u * lerpf(-1.0, 1.0, s.y),
		-13.0 + up * lerpf(12.0, 30.0, s.z), -7.0 - 9.0 * s.y - 0.36 * u * u + r * 0.6 * sin(swirl))
