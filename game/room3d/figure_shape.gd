class_name FigureShape
extends RefCounted
## Klickfläche einer 3D-Figur: je Knochen ein Quader um die Punkte des Netzes, die vor allem an ihm hängen. So passt sie zu
## jeder Haltung (stehen, sitzen, liegen, gehen).

const EVERY := 3      # jeder dritte Punkt genügt

## Knochen -> AABB in seinen Koordinaten
var _boxes := {}
var _skel: Skeleton3D


func _init(skel: Skeleton3D, meshes: Array[MeshInstance3D]) -> void:
	_skel = skel
	for mi in meshes:
		if mi.skin == null:
			continue
		var bones := PackedInt32Array()
		for b in mi.skin.get_bind_count():
			var n := mi.skin.get_bind_name(b)
			bones.append(skel.find_bone(n) if n != "" else mi.skin.get_bind_bone(b))
		for s in mi.mesh.get_surface_count():
			_add(mi.mesh.surface_get_arrays(s), mi.skin, bones)


func _add(arrays: Array, skin: Skin, bones: PackedInt32Array) -> void:
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var binds: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var each := binds.size() / points.size()
	for i in range(0, points.size(), EVERY):
		var best := i * each
		for k in range(best + 1, (i + 1) * each):
			if weights[k] > weights[best]:
				best = k
		var p := skin.get_bind_pose(binds[best]) * points[i]
		var bone := bones[binds[best]]
		_boxes[bone] = (_boxes[bone] as AABB).expand(p) if _boxes.has(bone) else AABB(p, Vector3.ZERO)


## Quader in der jetzigen Haltung, soweit der Sehstrahl in ihre Nähe kommt (margin: m): [Lage, Umkehrung, AABB]
func boxes(from: Vector3, dir: Vector3, margin: float) -> Array[Array]:
	var found: Array[Array] = []
	for bone: int in _boxes:
		var at := _skel.global_transform * _skel.get_bone_global_pose(bone)
		var inv := at.affine_inverse()
		var box: AABB = _boxes[bone]
		if box.grow(margin / at.basis.x.length()).intersects_ray(inv * from, inv.basis * dir) != null:
			found.append([at, inv, box])
	return found


## Entfernung bis zum Treffer des Sehstrahls oder INF
static func hit(near_boxes: Array[Array], from: Vector3, dir: Vector3) -> float:
	var near := INF
	for b in near_boxes:
		var p = (b[2] as AABB).intersects_ray((b[1] as Transform3D) * from, (b[1] as Transform3D).basis * dir)
		if p != null:
			near = minf(near, from.distance_to((b[0] as Transform3D) * (p as Vector3)))
	return near
