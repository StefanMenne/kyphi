class_name FigureParts
extends Object
## Gemeinsames der 3D-Figuren an Martins Skelett: Teile aus einem GLB anhängen, Material für das Licht der Räume.

## Hängt alle Meshes eines GLB mit gleichem Skelett an skel; Name -> MeshInstance3D
static func attach(skel: Skeleton3D, glb: Node) -> Dictionary:
	var parts := {}
	for mi: MeshInstance3D in glb.find_children("*", "MeshInstance3D", true, false):
		mi.owner = null
		mi.reparent(skel, false)
		mi.skeleton = NodePath("..")
		parts[String(mi.name)] = mi
	return parts


## Die GLBs leuchten zum Teil selbst (für Betrachter ohne Licht); hier soll das Licht des Raums gelten.
static func matte(mi: MeshInstance3D) -> void:
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for s in mi.mesh.get_surface_count():
		var m := mi.mesh.surface_get_material(s).duplicate() as StandardMaterial3D
		m.emission_enabled = false
		m.metallic = 0.0
		m.roughness = 0.85
		m.metallic_specular = 0.0
		mi.set_surface_override_material(s, m)
