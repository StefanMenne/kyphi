class_name SoftShadow
extends Node3D
## Weicher Bodenschatten für Martin, wie ihn großflächiges Deckenlicht wirft: ein breiter Fleck unter dem Körper
## und je ein dunklerer unter den Füßen, der mit dem Heben des Fußes verblasst.

const Y := 0.006
const BODY_ALPHA := 0.72
const FOOT_ALPHA := 0.85
const FOOT_LIFT := 0.22     # m über dem Boden: ab hier ist der Fußschatten weg

var _skel: Skeleton3D
var _ground: Callable       # Höhe des Bodens an (x, z)
var _normal: Callable       # Normale des Bodens an (x, z)
var _hip := -1
var _feet: Array[int] = []
var _toes: Array[int] = []
var _rest := 0.0            # Höhe des Fußknochens beim Stehen
var _body: MeshInstance3D
var _foot: Array[MeshInstance3D] = []


func _init(skel: Skeleton3D, ground: Callable, normal: Callable) -> void:
	_skel = skel
	_ground = ground
	_normal = normal
	_skel.skeleton_updated.connect(_update)
	_hip = _skel.find_bone("DEF-spine")
	var tex := _blob_texture()
	_body = _blob(tex, Vector2(1.25, 1.0))
	for side in ["L", "R"]:
		_feet.append(_skel.find_bone("DEF-foot." + side))
		_toes.append(_skel.find_bone("DEF-toe." + side))
		_foot.append(_blob(tex, Vector2(0.27, 0.46)))
	_rest = _skel.get_bone_global_rest(_feet[0]).origin.y


## nach der Animation und FootIK
func _update() -> void:
	if not is_inside_tree():     # beim Raumwechsel
		return
	var hip := _bone(_hip)
	_lay(_body, hip, Y, 0.0)
	_fade(_body, BODY_ALPHA)
	for i in 2:
		var heel := _bone(_feet[i])
		var toe := _bone(_toes[i])
		var mid := (heel + toe) / 2.0
		_lay(_foot[i], mid, Y + 0.001, atan2(toe.x - heel.x, toe.z - heel.z))
		_fade(_foot[i], FOOT_ALPHA * clampf(1.0 - (heel.y - _ground.call(Vector2(heel.x, heel.z)) - _rest) / FOOT_LIFT, 0.0, 1.0))


## Legt den Fleck unter p flach auf den Boden, im Gelände geneigt; yaw: Drehung (rad)
func _lay(mi: MeshInstance3D, p: Vector3, over: float, yaw: float) -> void:
	var at := Vector2(p.x, p.z)
	var up: Vector3 = _normal.call(at)
	mi.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, up)) * Basis(Vector3.UP, yaw), Vector3(p.x, _ground.call(at), p.z) + up * over)


func _bone(i: int) -> Vector3:
	return _skel.global_transform * _skel.get_bone_global_pose(i).origin


func _fade(mi: MeshInstance3D, alpha: float) -> void:
	(mi.material_override as StandardMaterial3D).albedo_color.a = alpha


func _blob(tex: Texture2D, size: Vector2) -> MeshInstance3D:
	var q := PlaneMesh.new()
	q.size = size
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = tex
	m.albedo_color = Color(0.05, 0.04, 0.035)
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = m
	mi.top_level = true
	add_child(mi)
	return mi


static func _blob_texture() -> Texture2D:
	var g := Gradient.new()
	g.offsets = [0.0, 0.35, 0.7, 1.0]
	g.colors = [Color(1, 1, 1, 1), Color(1, 1, 1, 0.72), Color(1, 1, 1, 0.2), Color(1, 1, 1, 0)]
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	return t
