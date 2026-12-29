class_name RoomPicker
extends RefCounted
## Was liegt unter der Maus? Der Sehstrahl trifft die gezeichneten Netze selbst, nicht Quader darum: Anzuklicken ist genau
## das, was man sieht, und Wände, Felsen und Möbel verdecken, was dahinter liegt.
##
## - Alles Sichtbare hält den Klick auf, auch Teile ohne Hotspot. Ein Teil kann zu mehreren Hotspots gehören, es gilt der
##   erste aktive: ein Knopf aus der Ferne zur ganzen Tafel, in der Nahansicht für sich.
## - Glas lässt ihn durch; liegt dahinter nichts, gilt sein eigener Hotspot.
## - Offene Regale, Spinde und Gitter (add_niche) gelten auch in ihren Lücken, soweit dort nichts anderes liegt.
## - Kleine Dinge gelten auch knapp daneben, selbst wenn dort etwas Größeres liegt (Pinzette auf der Werkbank), größere nur in
##   ihren Lücken (Stufen, Gitter, Dreibein).

const NEAR: Array[float] = [5.0, 10.0]   # Umkreis (Bildpunkte)
const RAYS := 8                          # Strahlen je Kreis
const SMALL := 44.0                      # Bildpunkte; darunter ist ein Ding klein
const GLASS := 0.5                       # Deckkraft, darunter ist ein Teil Glas

static var _lock := Mutex.new()          # schützt die Suchbäume an den Netzen

## Netz -> seine Hotspots (hid)
var _owners := {}
var _parts: Array[MeshInstance3D] = []
var _figures: Array[Npc3D] = []
## hid -> Netz, dessen Quader wie Glas gilt
var _niches := {}
var _active: Callable
## Kandidaten einer Abfrage: [Netz, hid, aktiv, Glas, in das Netz umrechnen, Dreiecke] oder [Figur, hid, aktiv, Glas, Quader]
var _seen: Array[Array] = []


## active: hid -> ob der Hotspot gerade gilt
func _init(active: Callable) -> void:
	_active = active


## Alle Netze des Modells; Schatten zählen nicht
func scan(model: Node3D) -> void:
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if not mi.name.begins_with("shadow_"):
			_parts.append(mi)
			_triangles(mi)      # im Spiel schon vom RoomPreloader erledigt


## own: der eigene Knoten des Hotspots; er geht vor, wenn das Teil auch zu einem anderen gehört
func add(mi: MeshInstance3D, hid: String, own := false) -> void:
	if not _owners.has(mi):
		_owners[mi] = []
	_owners[mi].insert(0 if own else _owners[mi].size(), hid)


## Suchbaum eines Netzes bauen; er bleibt am Netz. Der RoomPreloader tut das in einem anderen Thread, vielleicht während der
## Raum dasselbe Netz schon benutzt: Der erste Baum bleibt, sonst würde er beim Lesen freigegeben.
static func prepare(mesh: Mesh, faces: PackedVector3Array) -> void:
	if _tree_of(mesh):
		return
	var t := TriangleMesh.new()
	t.create_from_faces(faces)
	_lock.lock()
	if not mesh.has_meta("triangles"):
		mesh.set_meta("triangles", t)
	_lock.unlock()


static func _tree_of(mesh: Mesh) -> TriangleMesh:
	_lock.lock()
	var t: TriangleMesh = mesh.get_meta("triangles") if mesh.has_meta("triangles") else null
	_lock.unlock()
	return t


static func _triangles(mi: MeshInstance3D) -> TriangleMesh:
	var t := _tree_of(mi.mesh)
	if t == null:
		prepare(mi.mesh, mi.get_meta("faces") if mi.has_meta("faces") else mi.mesh.get_faces())
		t = _tree_of(mi.mesh)
	return t


func add_niche(mi: MeshInstance3D, hid: String) -> void:
	_niches[hid] = mi


func has_niche(hid: String) -> bool:
	return _niches.has(hid)


func add_figure(npc: Npc3D) -> void:
	_figures.append(npc)


## Alle Teile eines Hotspots
func parts_of(hid: String) -> Array[MeshInstance3D]:
	var found: Array[MeshInstance3D] = []
	for mi: MeshInstance3D in _owners:
		if hid in _owners[mi]:
			found.append(mi)
	return found


## Hotspot unter dem Bildpunkt oder ""
func at(camera: Room3DCamera, mouse: Vector2) -> String:
	var from := camera.global_position
	if not _look_around(from, camera.ray(mouse)):
		return ""
	var hid := _pick(from, camera.ray(mouse))
	var small := {}      # kleine Dinge in der Nähe; sie gehen vor, wenn sie auf oder vor etwas Größerem liegen
	for s in _seen:
		if s[2] and _is_small(camera, s[1]):
			small[s[1]] = true
	if small.has(hid) or (hid != "" and small.is_empty()):
		return hid
	for r in NEAR:
		var ring: Array[String] = []
		for i in RAYS:
			ring.append(_pick(from, camera.ray(mouse + Vector2.from_angle(i * TAU / RAYS) * r)))
		for i in RAYS:
			if small.has(ring[i]) or (hid == "" and ring[i] != "" and ring[i] == ring[(i + RAYS / 2) % RAYS]):
				return ring[i]
	return hid


## Sammelt, was im Umkreis der Maus liegen kann; false, wenn kein Hotspot dabei ist
func _look_around(from: Vector3, dir: Vector3) -> bool:
	_seen.clear()
	var found := false
	for mi in _parts:
		if not mi.is_visible_in_tree():
			continue
		var inv := mi.global_transform.affine_inverse()
		var box := mi.get_aabb()
		var eye := inv * from
		var margin := (eye.distance_to(box.get_center()) + box.size.length() / 2.0) * NEAR[-1] / Room3DCamera.FOCAL
		if box.grow(margin).intersects_ray(eye, inv.basis * dir) == null:
			continue
		var hid := owner_of(mi)
		_seen.append([mi, hid, hid != "", is_glass(mi), inv, _triangles(mi)])
		found = found or hid != ""
	for npc in _figures:
		var hid := String(npc.name)
		if npc.is_visible_in_tree() and _active.call(hid):
			var boxes := npc.click_boxes(from, dir, from.distance_to(npc.global_position) * NEAR[-1] / Room3DCamera.FOCAL)
			if not boxes.is_empty():
				_seen.append([npc, hid, true, false, boxes])
				found = true
	for hid: String in _niches:
		var mi: MeshInstance3D = _niches[hid]
		if mi.is_visible_in_tree() and _active.call(hid):
			_seen.append([mi, hid, true, true, mi.global_transform.affine_inverse(), null])
			found = true
	return found


## Hotspot, für den das Teil gerade steht, oder ""
func owner_of(mi: MeshInstance3D) -> String:
	for hid: String in _owners.get(mi, []):
		if _active.call(hid):
			return hid
	return ""


## Durchsichtig: Material mit geringer Deckkraft oder, bei eigenen Shadern, Kennzeichen „glass“ am Knoten
func is_glass(mi: MeshInstance3D) -> bool:
	if mi.has_meta("glass"):
		return true
	var m := mi.material_override as StandardMaterial3D
	return m != null and m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED and m.albedo_color.a < GLASS


func _pick(from: Vector3, dir: Vector3) -> String:
	var solid := INF
	var hid := ""
	var glass := INF
	var pane := ""
	for s in _seen:
		var far := INF
		if s[0] is Npc3D:
			far = FigureShape.hit(s[4], from, dir)
		else:
			var inv: Transform3D = s[4]
			var mi: MeshInstance3D = s[0]
			var p = mi.get_aabb().intersects_ray(inv * from, inv.basis * dir) if s[5] == null else \
				(s[5] as TriangleMesh).intersect_ray(inv * from, (inv.basis * dir).normalized()).get("position")
			if p != null:
				far = from.distance_to(mi.global_transform * (p as Vector3))
		if s[3]:
			if s[2] and far < glass:
				glass = far
				pane = s[1]
		elif far < solid:
			solid = far
			hid = s[1]
	return pane if hid == "" and glass < solid else hid


## Abstand vom Punkt from in Richtung dir (Länge 1) bis zur nächsten sichtbaren Fläche, höchstens far. Ohne die Teile in
## skip und ohne Personen; Glas zählt mit.
func distance(from: Vector3, dir: Vector3, far: float, skip: Array[MeshInstance3D] = []) -> float:
	var best := far
	for mi in _parts:
		if not mi.is_visible_in_tree() or mi in skip:
			continue
		var inv := mi.global_transform.affine_inverse()
		if mi.get_aabb().grow(0.01).intersects_segment(inv * from, inv * (from + dir * best)) == null:
			continue
		var hit := _triangles(mi).intersect_ray(inv * from, (inv.basis * dir).normalized())
		if not hit.is_empty():
			best = minf(best, from.distance_to(mi.global_transform * (hit["position"] as Vector3)))
	return best


func _is_small(camera: Room3DCamera, hid: String) -> bool:
	if _figures.any(func(npc: Npc3D) -> bool: return npc.name == hid):
		return false
	var box := Rect2()
	for mi in parts_of(hid):
		if mi.is_visible_in_tree():
			var aabb := mi.get_aabb()
			for i in 8:
				var p := camera.to_screen(mi.global_transform * aabb.get_endpoint(i))
				box = box.expand(p) if box.has_area() or box.position != Vector2.ZERO else Rect2(p, Vector2.ZERO)
	return minf(box.size.x, box.size.y) < SMALL and box.position != Vector2.ZERO
