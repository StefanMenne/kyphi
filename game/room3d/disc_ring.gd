class_name DiscRing
extends Node3D
## Die Halle der Scheibenhalle: stellt die Musterstücke tool_disc, axle und sector des Raums rundum auf. Maße wie in
## rooms3d/inner_earth_disc_hall/scene.py (kyphi-assets).

const HUB := Vector3(0, -105, 680)
const DISCS := 72
const RING := 500.0
const DISC_RADIUS := 150.0
const SECTORS := 36
## Diese Scheibe steht (Revision, siehe Maschinenraum); gezählt ab dem Podest, im Bild links
const STANDING := 3
## Der Kreis zerfällt in so viele Abschnitte; was nicht im Bild ist, wird nicht gezeichnet
const GROUPS := 12
const HALL := preload("res://game/room3d/shaders/hall.gdshader")
const DISC := preload("res://game/room3d/shaders/disc.gdshader")
const DOME := preload("res://game/room3d/shaders/hall_dome.gdshader")

var _disc_material := ShaderMaterial.new()


func _init(room: Room3D) -> void:
	_disc_material.shader = DISC
	_place(room._node("tool_disc"), DISCS, 0.5, _disc_material)
	_place(room._node("axle"), DISCS, 0.0, _baked(room._node("axle")))
	_place(room._node("sector"), SECTORS, 0.0, _baked(room._node("sector")))
	var sky := ShaderMaterial.new()
	sky.shader = DOME
	room._node("dome").material_override = sky


## Winkel 90 Grad liegt am Podest; count Stück im Kreis, um shift Schritte versetzt
func _place(part: MeshInstance3D, count: int, shift: float, material: ShaderMaterial) -> void:
	part.hide()
	@warning_ignore("integer_division")
	var each := count / GROUPS
	for g in GROUPS:
		var many := MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		many.use_custom_data = true
		many.mesh = part.mesh
		many.instance_count = each
		for i in each:
			# im Uhrzeigersinn und dagegen jeweils vom Podest weg: Nahes verdeckt Fernes, das dann nichts kostet
			var step := g * each + (i if g * 2 < GROUPS else each - 1 - i)
			var a := PI / 2 + TAU * (step + shift) / count
			many.set_instance_transform(i, Transform3D(Basis(Vector3.UP, a), Vector3.ZERO))
			many.set_instance_custom_data(i, Color(0.0 if step == STANDING - 1 else 1.0, fposmod(step * 0.618, 1.0), 0, 0))
		var node := MultiMeshInstance3D.new()
		node.multimesh = many
		node.material_override = material
		node.position = HUB
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)


static func _baked(part: MeshInstance3D) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = HALL
	m.set_shader_parameter("baked", (part.material_override as StandardMaterial3D).albedo_texture)
	return m


## Trifft der Sehstrahl eine Scheibe? Der Ring gilt dabei als geschlossener Schlauch
static func hit(from: Vector3, dir: Vector3) -> bool:
	for i in 16:
		var p := from + dir * (45.0 + i * 60.0) - HUB
		if Vector2(Vector2(p.x, p.z).length() - RING, p.y).length() < DISC_RADIUS:
			return true
	return false


## Scheiben unter dem Mauszeiger heller
func highlight(on: bool) -> void:
	_disc_material.set_shader_parameter("lift", 0.06 if on else 0.0)
