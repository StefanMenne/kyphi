class_name CarryPlate
extends LimbIK
## Martin trägt die Untertasse mit dem glimmenden Räucherkegel auf der rechten Hand vor sich her und hält sie ans Paneel.
## Der Teller bleibt dabei waagerecht. Formen wie tool_saucer (kyphi-assets/rooms3d/workshop/scene.py) und
## tool_incense_cone (depot/scene.py).

const SAUCER := [Vector2(0, 0.002), Vector2(0.040, 0.002), Vector2(0.042, 0), Vector2(0.046, 0), Vector2(0.048, 0.004),
	Vector2(0.082, 0.018), Vector2(0.083, 0.0205), Vector2(0.080, 0.0205), Vector2(0.046, 0.008), Vector2(0, 0.007)]
const CONE := [Vector2(0, 0), Vector2(0.0145, 0), Vector2(0.0145, 0.002), Vector2(0.0035, 0.032)]
const EMBER := [Vector2(0.0035, 0.032), Vector2(0.002, 0.0355), Vector2(0, 0.0365)]
const CONE_Y := 0.007                   # Kegel auf dem Spiegel der Untertasse
const FINGERS := Vector3(0.35, -0.10, 0.93)     # Richtung der Finger, leicht abwärts unter dem Teller
const ON_HAND := 0.030                  # Boden des Tellers über dem Handteller
## Handteller gegenüber der Brust (DEF-spine.003), in Martins Achsen: getragen und ans Paneel gehalten
const CARRIED := Vector3(-0.14, -0.20, 0.33)
const HELD_OUT := Vector3(-0.08, -0.06, 0.37)
const TIME := 0.6

var plate := Node3D.new()
## 0 getragen, 1 hingehalten
var out := 0.0

var _chest := -1


func _init() -> void:
	plate.top_level = true
	add_child(plate)
	plate.add_child(_lathe(SAUCER, _material(Color(0.86, 0.85, 0.81), 0.25)))
	var cone := _lathe(CONE, _material(Color(0.13, 0.08, 0.06), 0.8))
	var glow := _material(Color(0.9, 0.3, 0.08), 0.8)
	glow.emission_enabled = true
	glow.emission = Color(1.0, 0.32, 0.06)
	glow.emission_energy_multiplier = 2.5
	cone.add_child(_lathe(EMBER, glow))
	cone.position.y = CONE_Y
	plate.add_child(cone)


## Spitze des Kegels im Raum
func tip() -> Vector3:
	return plate.global_position + Vector3(0, CONE_Y + 0.037, 0)


func hold_out(on: bool) -> void:
	await create_tween().set_trans(Tween.TRANS_SINE).tween_property(self, "out", 1.0 if on else 0.0, TIME).finished


func _process_modification_with_delta(_dt: float) -> void:
	var skel := get_skeleton()
	_find_bones(skel)
	if _chest < 0:
		_chest = skel.find_bone("DEF-spine.003")
	var palm := skel.get_bone_global_pose(_chest).origin + CARRIED.lerp(HELD_OUT, out)
	_arm(skel, 1, palm, FINGERS, Vector3.DOWN, 1.0, 0.0)
	# auf der Hand, wo sie wirklich ist (der Arm reicht nicht überallhin)
	var hand := skel.get_bone_global_pose(_bones["handR"]).origin + FINGERS * (PALM + 0.02)
	plate.global_transform = Transform3D(skel.global_basis.orthonormalized(), skel.global_transform * hand + Vector3(0, ON_HAND, 0))


static func _material(color: Color, roughness: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## Drehkörper aus einem Profil (Radius, Höhe)
static func _lathe(profile: Array, material: Material) -> MeshInstance3D:
	const SEGMENTS := 40
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in profile.size() - 1:
		var a: Vector2 = profile[i]
		var b: Vector2 = profile[i + 1]
		var n := Vector2(b.y - a.y, a.x - b.x).normalized()
		for k in SEGMENTS:
			var q := [Basis(Vector3.UP, TAU * k / SEGMENTS), Basis(Vector3.UP, TAU * (k + 1) / SEGMENTS)]
			for v in [[0, a], [0, b], [1, b], [0, a], [1, b], [1, a]]:
				st.set_normal(q[v[0]] * Vector3(n.x, n.y, 0))
				st.add_vertex(q[v[0]] * Vector3(v[1].x, v[1].y, 0))
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = material
	return mi
