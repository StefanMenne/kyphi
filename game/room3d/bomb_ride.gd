class_name BombRide
## Fahrt in der Rettungskapsel aus Martins Sicht: Blick durch den Sehschlitz in den Raum, während die Kapsel sinkt
## (Maschinenhalle: ins Standrohr; Kammer: aus der Firste herunter). Beginnt schwarz.

const DARK := 2.0      # s, Übergang ins Schwarze am Ende


## Fährt die Augen von from auf die Höhe to_y, Blickpunkt look (m); to_black: endet schwarz, sonst sichtbar
static func play(room: Room3D, from: Vector3, look: Vector3, to_y: float, time: float, to_black: bool) -> void:
	var ui: Node = Game.main.ui
	var eyes := Room3DCamera.new()
	room.add_child(eyes)
	eyes.global_transform = Transform3D(Basis.IDENTITY, from).looking_at(look)
	eyes.make_current()
	var slit := _slit(room.bg_size.x)
	room.add_child(slit)
	await ui.fade_in(0.8)
	await Game.wait(0.8 if to_black else 0.0)
	var t := room.create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN if to_black else Tween.EASE_OUT)
	t.tween_property(eyes, "position:y", to_y, time)
	if to_black:
		t.tween_property(ui.fade, "color:a", 1.0, DARK).set_delay(time - DARK)
	await t.finished
	if not to_black:
		await Game.wait(0.6)
		await ui.fade_out(0.5)
	slit.queue_free()
	room.camera.make_current()
	eyes.queue_free()


## Rand des Sehschlitzes, dicht vor den Augen
static func _slit(width: float) -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.layer = 0      # unter der Oberfläche und ihrer Schwarzblende
	var frame := StyleBoxFlat.new()
	frame.draw_center = false
	frame.border_color = Color(0.035, 0.037, 0.04)
	frame.set_border_width_all(400)
	frame.set_corner_radius_all(470)
	frame.border_blend = false
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", frame)
	panel.position = Vector2(70.0, 150.0) - Vector2(400, 400)
	panel.size = Vector2(width - 140.0, 380.0) + Vector2(800, 800)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(panel)
	return layer
