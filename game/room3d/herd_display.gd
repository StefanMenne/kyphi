class_name HerdDisplay
extends MeshInstance3D
## Bild der großen Anzeige im Leitstand: Erde (display_earth.gdshader) und davor die Herde, 50.000 Punkte auf ihren Bahnen
## (display_herd.gdshader). Liegt auf dem Schirm des Raummodells, dessen Mitte der Ursprung ist;
## nicht als dessen Kind, sonst suchte der RoomPicker Dreiecke in der Punktwolke.

const MAP := preload("res://assets/rooms3d/earth_map.jpg")
const COUNT := 50000
## Schalen: Halbmesser (Erde = 1), Anteil der Herde
const SHELLS := [[1.14, 0.34], [1.24, 0.30], [1.42, 0.20], [1.85, 0.10], [2.6, 0.06]]


func _init(screen: MeshInstance3D) -> void:
	var earth := ShaderMaterial.new()
	earth.shader = preload("res://game/room3d/shaders/display_earth.gdshader")
	earth.set_shader_parameter("map", MAP)
	screen.material_override = earth
	mesh = _herd()
	var points := ShaderMaterial.new()
	points.shader = preload("res://game/room3d/shaders/display_herd.gdshader")
	material_override = points
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# die Punkte liegen erst im Shader auf dem Schirm
	custom_aabb = screen.mesh.get_aabb().grow(0.01)
	transform = screen.transform


static func _herd() -> ArrayMesh:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 52
	var orbits := PackedVector3Array()
	var axes := PackedVector3Array()
	for shell: Array in SHELLS:
		for i in int(COUNT * shell[1]):
			# Bahnebenen in Gruppen, wie bei echten Schwärmen
			var tilt := deg_to_rad([53.0, 53.0, 70.0, 97.0][rnd.randi() % 4])
			var node := TAU * (rnd.randi() % 72) / 72.0
			axes.append(Vector3(sin(tilt) * sin(node), cos(tilt), sin(tilt) * cos(node)))
			orbits.append(Vector3(rnd.randf() * TAU, shell[0] + rnd.randfn(0.0, 0.012), rnd.randf()))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = orbits
	arrays[Mesh.ARRAY_NORMAL] = axes
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_POINTS, arrays)
	return m
