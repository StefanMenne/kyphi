class_name Steam
extends CPUParticles3D
## Dampfschwaden, die langsam aufsteigen (Töpfe der Küche, Dunst im Luftschacht). area: halbe Maße des Bereichs, aus dem
## sie kommen; size: Größe eines Schwadens (m); density: Deckkraft in der Mitte


func _init(at: Vector3, area := Vector3(0.05, 0.05, 0.05), count := 14, size := 0.2, density := 0.2, speed := 0.27) -> void:
	position = at
	amount = count
	lifetime = 2.2
	preprocess = 2.2
	emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	emission_box_extents = area
	direction = Vector3.UP
	spread = 6.0
	gravity = Vector3(0, 0.08, 0)
	initial_velocity_min = speed * 0.8
	initial_velocity_max = speed * 1.2
	scale_amount_min = 0.7
	scale_amount_max = 1.5
	var g := Gradient.new()
	g.offsets = [0.0, 0.3, 1.0]
	g.colors = [Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0)]
	color_ramp = g
	var puff := QuadMesh.new()
	puff.size = Vector2(size, size)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.vertex_color_use_as_albedo = true
	m.albedo_color = Color(1.0, 0.98, 0.94, density)
	m.albedo_texture = SoftShadow._blob_texture()
	puff.material = m
	mesh = puff


## Schwaden über alles davor hinweg zeichnen: Wo sie Wände schneiden, sähe man sonst harte Kanten. Dicht vor der Kamera
## blenden sie aus, damit keiner das ganze Bild füllt.
func draw_on_top() -> void:
	var m := (mesh as QuadMesh).material as StandardMaterial3D
	m.no_depth_test = true
	m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	m.distance_fade_min_distance = 0.4
	m.distance_fade_max_distance = 1.0
