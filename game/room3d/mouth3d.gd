class_name Mouth3D
extends RefCounted
## Mund-Aufkleber einer 3D-Figur: Atlas mit fünf Mundbildern nebeneinander: 0 zu, 1 leicht offen, 2 weit offen, 3 rund,
## 4 Zähne. Beim Sprechen folgt er der Aufnahme (LipSync), ohne Zeiten dafür sind es zufällige Bilder.

const FRAMES := 5

var _material: StandardMaterial3D
var _next := 0.0


## mi: Mesh des Aufklebers, nach FigureParts.matte
func _init(mi: MeshInstance3D) -> void:
	_material = mi.get_surface_override_material(0)
	_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_material.render_priority = 1


func update(dt: float, talking: bool) -> void:
	if not talking:
		_material.uv1_offset.x = 0.0
		return
	var frame: int = Game.main.lips.frame()
	if frame >= 0:
		_material.uv1_offset.x = float(frame) / FRAMES
		return
	_next -= dt
	if _next <= 0.0:
		_material.uv1_offset.x = float(randi() % FRAMES) / FRAMES
		_next = randf_range(0.07, 0.14)
