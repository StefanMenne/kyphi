class_name Player3D
extends Node2D
## Martin als 3D-Figur (assets/characters/martin3d/, erzeugt im Repo kyphi-3d, siehe README.md dort). Aufrufe:
## walk_to, stop, face, gesture, set_suit, update_scale, head_screen_pos, talking, room, suit, facing, dir.
## Die frühere 2D-Figur (Sprites, player.gd, walker.gd) liegt im Git-Tag martin2d.
##
## Er ist ein Node2D im Raum (Position = Fußpunkt in Pixeln des Hintergrunds, Skalierung nach
## room.height_for), damit Ebenen, Verdecken, Scrollen, mehrere Laufflächen und Strecken unverändert gelten. Die
## Figur rendert in einen eigenen SubViewport, den ein Sprite zeigt. Dessen Kamera ist ein Ausschnitt (Frustum)
## des Hintergrundbilds als waagerechte Lochkamera mit Shift: Brennweite aus FOV, Horizont aus der Tiefentabelle,
## Abstand so, dass Martin genau room.height_for(position) Pixel hoch ist. Waagerecht liegt der Bildhauptpunkt immer
## auf Martin (er wird nie schräg von der Seite gesehen): Gemalte, vor allem breite scrollende Hintergründe haben
## keine einheitliche Mitte, und ein Hauptpunkt in der Bildmitte verzerrt ihn am Rand stark. Martin selbst steht
## immer im Ursprung.
##
## Gehen: Schritt in Metern auf dem Boden (Tempo aus martin.json), über die örtliche Abbildung Boden -> Bild in
## Pixel umgerechnet; vorher dreht er sich. Stehen: Idle_Subtle. Gesten: low/hip/high -> Pick_Up/Interact/
## PickUp_Table. Sprechen: Mund-Aufkleber mit zufälligen Formen (ohne Martin_Mouth im GLB ohne Mund). Nach 30 s
## Stehen: Idle_ShakeOff. Schleife oder einmal: loop aus martin.json. Kälteanzug: nur in
## 3D-Räumen (Martin3D), hier wird suit nur gemerkt.

const GLB := "res://assets/characters/martin3d/martin.glb"
const INFO := "res://assets/characters/martin3d/martin.json"
const FIGURE_H := 1.8            # m, Scheitel bis Sohle
## Bezugsgröße der Knotenskalierung (scale = Figurhöhe in Pixeln / BODY_PX); Kinder gleichen sie aus
const BODY_PX := 323.5
const FOV := 40.0                # vertikaler Bildwinkel des Hintergrunds, Grad
const TURN_SPEED := 10.0         # rad/s (exponentiell)
const GESTURES := {"low": "Pick_Up", "hip": "Interact", "high": "PickUp_Table"}
const IDLE := "Idle_Subtle"
const STRETCH := "Idle_ShakeOff"
const STRETCH_AFTER := 30.0
const MOUTH_FRAMES := 5
## Ausschnitt um die Figur: Seitenlänge in Figurhöhen; Mitte über der Hüfte
const WINDOW := 1.5
const WINDOW_UP := 0.12

var room: Room
var suit := false
var talking := false
var show_shadow := true
## Blickrichtung (Grad um die Hochachse, 0 = zum Betrachter, 90 = nach rechts)
var yaw := 60.0
## "fr", "fl", "br", "bl", "b" (vorn/hinten dreiviertel rechts/links, hinten)
var facing: String:
	get:
		var a := wrapf(yaw, -180.0, 180.0)
		if absf(a) > 150.0:
			return "b"
		if absf(a) > 90.0:
			return "br" if a > 0 else "bl"
		return "fr" if a >= 0 else "fl"
var dir: String:
	get:
		return "left" if facing.ends_with("l") else "right"

var _vp := SubViewport.new()
var _cam := Camera3D.new()
var _sprite := Sprite2D.new()
var _martin: Node3D
var _skel: Skeleton3D
var _hips := -1
var _anim: AnimationPlayer
var _shadow: MeshInstance3D
var _shadow_mat: StandardMaterial3D
var _mouth: StandardMaterial3D
var _info := {}
var _speed := 1.2
## Abbildung am Fußpunkt (Pixel je Meter Bodenweg nach rechts / zum Betrachter), jedes Bild neu
var _jx := Vector2(100, 0)
var _jz := Vector2(0, 30)
var _h := 300.0
var _proj := {}
var _token := 0
var _walking := false
var _target := Vector2.ZERO
var _routing := false
var _route_token := 0
var _busy := false
var _want_yaw := 60.0
var _idle_t := 0.0
var _mouth_next := 0.0


func _init() -> void:
	_info = JSON.parse_string(FileAccess.get_file_as_string(INFO))
	_speed = float(_info["Walk"]["speed"])
	_vp.transparent_bg = true
	_vp.own_world_3d = true
	_vp.msaa_3d = Viewport.MSAA_4X
	_vp.size = Vector2i(256, 256)
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_vp)
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.9, 0.9, 0.9)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_cam.environment = env
	_cam.projection = Camera3D.PROJECTION_FRUSTUM
	_cam.near = 0.05
	_cam.far = 200.0
	_vp.add_child(_cam)
	# neutrales Licht: von oben vorn links, schwach von hinten rechts
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-50, -25, 0)
	key.light_energy = 1.1
	key.light_color = Color(1.0, 0.98, 0.95)
	_vp.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-20, 150, 0)
	fill.light_energy = 0.35
	_vp.add_child(fill)

	_martin = (load(GLB) as PackedScene).instantiate()
	_vp.add_child(_martin)
	_fix_materials(_martin)
	_shadow = _blob_shadow()
	_martin.add_child(_shadow)
	_setup_mouth()
	_skel = _martin.find_children("*", "Skeleton3D")[0]
	_hips = _skel.find_bone("DEF-spine")
	_anim = _martin.find_child("AnimationPlayer", true, false)
	for n in _anim.get_animation_list():
		var looped: bool = (_info.get(n, {}) as Dictionary).get("loop", n in [IDLE, "Walk"])
		_anim.get_animation(n).loop_mode = Animation.LOOP_LINEAR if looped else Animation.LOOP_NONE
	_anim.play(IDLE)

	_sprite.centered = false
	_sprite.texture = _vp.get_texture()
	add_child(_sprite)
	_want_yaw = yaw


# Kamera und Ausschnitt

## Lochkamera des Hintergrunds: waagerecht (Senkrechte bleiben überall senkrecht, wie in den Bildern) mit
## verschobenem Objektiv: der Bildhauptpunkt liegt auf dem Horizont der Fläche (aus ihrer Tiefentabelle) und
## waagerecht auf Martin.
func _camera_for(h: float) -> void:
	var size := room.bg_size if room else Vector2(1344, 768)
	var c := Vector2(position.x, size.y / 2.0)
	var f := size.y / 2.0 / tan(deg_to_rad(FOV) / 2.0)
	if room:
		var dp: Array = room.areas[room.cur_area]["depth"]
		if dp[1].y - dp[0].y > 1.0 and dp[1].x - dp[0].x > 1.0:
			var horizon: float = dp[0].x - dp[0].y * (dp[1].x - dp[0].x) / (dp[1].y - dp[0].y)
			c.y = clampf(horizon, -size.y, size.y * 0.9)
	var basis := Basis.IDENTITY
	var s := position
	var ray := (basis * Vector3((s.x - c.x) / f, -(s.y - c.y) / f, -1.0)).normalized()
	_proj = {"c": c, "f": f, "basis": basis, "pos": -ray * 5.0}
	# Abstand so, dass die Figur h Pixel hoch ist
	var d := 5.0
	for i in 4:
		_proj["pos"] = -ray * d
		var hp := s.y - _project(Vector3(0, FIGURE_H, 0)).y
		if hp <= 1.0:
			break
		d *= hp / h
	_proj["pos"] = -ray * d


func _project(p: Vector3) -> Vector2:
	var q: Vector3 = (_proj["basis"] as Basis).transposed() * (p - (_proj["pos"] as Vector3))
	var f: float = _proj["f"]
	var c: Vector2 = _proj["c"]
	return Vector2(c.x + f * q.x / -q.z, c.y - f * q.y / -q.z)


func _update_view() -> void:
	_h = room.height_for(position) if room else 300.0
	_camera_for(_h)
	_jx = (_project(Vector3(0.1, 0, 0)) - position) * 10.0
	_jz = (_project(Vector3(0, 0, 0.1)) - position) * 10.0
	# Ausschnitt um die Hüfte (folgt der Figur auch bei Aktionen mit Ortswechsel)
	var hip := _skel.global_transform * _skel.get_bone_global_pose(_hips).origin if _hips >= 0 else Vector3(0, 1.0, 0)
	var side := WINDOW * _h
	var wc := _project(hip) - Vector2(0, WINDOW_UP * _h)
	# Auflösung nach der tatsächlichen Bildschirmgröße (Fenster größer als 1344×864 -> mehr Pixel)
	var screen_k := get_viewport().get_final_transform().x.x * (room.global_scale.x if room else 1.0)
	var px := clampi(int(ceil(side * screen_k / 32.0)) * 32, 64, 2048)
	if _vp.size.x != px:
		_vp.size = Vector2i(px, px)
	var f: float = _proj["f"]
	var c: Vector2 = _proj["c"]
	var n := _cam.near
	_cam.transform = Transform3D(_proj["basis"], _proj["pos"])
	_cam.size = side * n / f
	_cam.frustum_offset = Vector2((wc.x - c.x) * n / f, -(wc.y - c.y) * n / f)
	# Sprite in lokalen Koordinaten (der Knoten ist mit k skaliert)
	var k := scale.x if scale.x > 0.0 else 1.0
	_sprite.position = (wc - Vector2(side, side) / 2.0 - position) / k
	_sprite.scale = Vector2.ONE * side / px / k


# Ablauf je Bild

func _process(dt: float) -> void:
	if room == null:
		return
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if is_visible_in_tree() else SubViewport.UPDATE_DISABLED
	update_scale()
	_update_view()
	_update_mouth(dt)
	if _walking:
		_walk_step(dt)
	else:
		yaw = rad_to_deg(lerp_angle(deg_to_rad(yaw), deg_to_rad(_want_yaw), 1.0 - exp(-TURN_SPEED * dt)))
		if not _busy and _anim.current_animation == IDLE and not talking:
			_idle_t += dt
			if _idle_t >= STRETCH_AFTER and _anim.has_animation(STRETCH):
				_idle_t = 0.0
				gesture_anim(STRETCH)
		else:
			_idle_t = 0.0
	_martin.rotation.y = deg_to_rad(yaw)


func _walk_step(dt: float) -> void:
	var v := _target - position
	if v.length() < 1.0:
		_walking = false
		return
	if room.cur_link >= 0:
		_link_step(v, dt)
		return
	# Bildrichtung -> Bodenrichtung (Meter): v = jx * gx + jz * gz
	var det := _jx.x * _jz.y - _jx.y * _jz.x
	if absf(det) < 1e-6:
		position = _target
		_walking = false
		return
	var g := Vector2((v.x * _jz.y - v.y * _jz.x) / det, (_jx.x * v.y - _jx.y * v.x) / det)
	var want := rad_to_deg(atan2(g.x, g.y))
	yaw = rad_to_deg(lerp_angle(deg_to_rad(yaw), deg_to_rad(want), 1.0 - exp(-TURN_SPEED * dt)))
	_want_yaw = yaw
	# erst drehen, dann gehen
	var facing_k := clampf(cos(angle_difference(deg_to_rad(yaw), deg_to_rad(want))), 0.2, 1.0)
	var step_m := minf(_speed * facing_k * dt, g.length())
	var d := g.normalized() * step_m
	var np := position + _jx * d.x + _jz * d.y
	position = np if _routing else room.clamp_to_floor(np)


## Schritt auf einer Verbindungsstrecke (Treppe, Schacht): im Bild entlang der Linie, Tempo nach der Figurhöhe. Die
## Abbildung auf den Boden gilt hier nicht: Am Horizont der Fläche wird sie null, und Martin bliebe stehen.
func _link_step(v: Vector2, dt: float) -> void:
	var want := atan2(v.x, v.y)
	yaw = rad_to_deg(lerp_angle(deg_to_rad(yaw), want, 1.0 - exp(-TURN_SPEED * dt)))
	_want_yaw = yaw
	var facing_k := clampf(cos(angle_difference(deg_to_rad(yaw), want)), 0.2, 1.0)
	position = position.move_toward(_target, _speed * facing_k * dt * _h / FIGURE_H)


# Gehen (Wegplanung über Room.route)

func walk_to(target: Vector2) -> bool:
	if room.links.is_empty():
		return await _walk_leg(target)
	_route_token += 1
	var my := _route_token
	var legs := room.route(position, target)
	for leg in legs:
		if leg["link"] >= 0:
			room.cur_link = leg["link"]
		else:
			room.cur_link = -1
			room.cur_area = leg["area"]
		for pt in leg["points"]:
			if pt != legs[-1]["points"][-1] and position.distance_to(pt) < 0.2 * room.height_for(position):
				continue
			_routing = true
			var ok: bool = await _walk_leg(pt)
			if my != _route_token:
				return false
			_routing = false
			if not ok:
				return false
	if not _walking and _anim.current_animation == "Walk":
		_anim.play(IDLE, 0.3)
	return true


func _walk_leg(goal: Vector2) -> bool:
	_token += 1
	var my := _token
	_target = goal if _routing else room.clamp_to_floor(goal)
	if Game.fast:
		position = _target
		update_scale()
		await get_tree().process_frame
		return my == _token
	while _busy and my == _token:
		await get_tree().process_frame
	if my != _token:
		return false
	if (_target - position).length() < 1.0:
		return true
	if not _walking:
		_walking = true
		_anim.play("Walk", 0.2)
	while _walking and my == _token:
		await get_tree().process_frame
	if my != _token:
		return false
	if not _routing:
		_anim.play(IDLE, 0.3)
	return true


func stop() -> void:
	_route_token += 1
	_routing = false
	_token += 1
	if _walking:
		_walking = false
		_anim.play(IDLE, 0.3)


## Blickrichtung: "left"/"right" (zur Seite, leicht zum Betrachter), "back" (in den Raum), "front"; mit at
## (Mitte des Hotspots) dreht er sich dorthin. instant ohne Drehung.
func face(d: String, instant := false, at: Variant = null) -> void:
	var want: float = {"left": -60.0, "right": 60.0, "back": 180.0, "front": 0.0}.get(d, _want_yaw)
	if at != null and d in ["left", "right", "back"]:
		var s := maxf(_h / FIGURE_H, 1.0)
		var dx: float = ((at as Vector2).x - position.x) / s
		if d == "right":
			dx = maxf(dx, 0.4)
		elif d == "left":
			dx = minf(dx, -0.4)
		want = rad_to_deg(atan2(dx, -1.5 if d == "back" else -0.4))
	_want_yaw = want
	if instant or Game.fast:
		yaw = want
		return
	while absf(angle_difference(deg_to_rad(yaw), deg_to_rad(want))) > deg_to_rad(3.0) and is_inside_tree() \
			and _want_yaw == want and not _walking:
		await get_tree().process_frame


func turn_to(d: String, _abortable := true) -> bool:
	await face({"fr": "right", "fl": "left", "b": "back", "br": "back", "bl": "back"}.get(d, d))
	return true


## Geste Nehmen/Benutzen in der Höhe kind ("low", "hip", "high"; alt: "pickup", "use"); endet im Idle.
func gesture(kind: String) -> void:
	kind = {"pickup": "low", "use": "hip"}.get(kind, kind)
	if Game.fast or not GESTURES.has(kind):
		return
	while (_busy or _walking) and is_inside_tree():
		await get_tree().process_frame
	await gesture_anim(GESTURES[kind])


## Einmal-Aktion an Ort und Stelle (Fußmitte bleibt), Blickrichtung danach wie vorher.
func gesture_anim(a: String) -> void:
	if not _anim.has_animation(a):
		return
	_busy = true
	_idle_t = 0.0
	var my := _token
	var y0 := _want_yaw
	var ci: Dictionary = _info.get(a, {})
	# die Aufnahme ist auf ihre mittlere Blickrichtung ausgerichtet: Anfang auf die aktuelle Richtung legen
	yaw = y0 - float(ci.get("yaw_start", 0.0))
	_want_yaw = yaw
	_anim.play(a, 0.3)
	while _anim.current_animation == a and my == _token and is_inside_tree():
		await get_tree().process_frame
	# abgebrochen (stop): die neue Blickrichtung gilt, nicht zurückdrehen
	if my == _token:
		_want_yaw = y0
	if not _walking:
		_anim.play(IDLE, 0.4)
	_busy = false


func set_suit(on: bool) -> void:
	suit = on


func reload() -> void:
	stop()


func update_scale() -> void:
	if room == null:
		return
	var k := room.height_for(position) / BODY_PX
	scale = Vector2(k, k)
	_sprite.modulate = room.tint
	_shadow.visible = show_shadow
	_shadow_mat.albedo_color.a = room.shadow_alpha / 0.6


func head_screen_pos() -> Vector2:
	return get_global_transform_with_canvas() * Vector2(0, -BODY_PX - 20)


# Mund

func _setup_mouth() -> void:
	var mi := _martin.find_child("Martin_Mouth", true, false) as MeshInstance3D
	if not mi:
		return
	var m := mi.get_surface_override_material(0) as StandardMaterial3D
	if not m:
		m = (mi.mesh.surface_get_material(0) as StandardMaterial3D).duplicate() as StandardMaterial3D
		mi.set_surface_override_material(0, m)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.render_priority = 1
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mouth = m


## Platzhalter für Lippensynchronisation: zufällige Formen im Silbentakt, ab und zu kurz zu.
func _update_mouth(dt: float) -> void:
	if not _mouth:
		return
	if not talking:
		_mouth.uv1_offset.x = 0.0
		return
	_mouth_next -= dt
	if _mouth_next <= 0.0:
		var r := randf()
		var f := 0 if r < 0.15 else (1 if r < 0.45 else (2 if r < 0.65 else (4 if r < 0.85 else 3)))
		_mouth.uv1_offset.x = float(f) / MOUTH_FRAMES
		_mouth_next = randf_range(0.07, 0.14)


# Materialien und Schatten

## Das GLB hat Emission für Betrachter ohne Licht; hier mit Licht nicht gewünscht.
func _fix_materials(n: Node) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		for s in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(s)
			if m is StandardMaterial3D:
				var mm := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
				mm.emission_enabled = false
				mm.metallic = 0.0
				mm.roughness = 0.85
				mi.set_surface_override_material(s, mm)
	for c in n.get_children():
		_fix_materials(c)


func _blob_shadow() -> MeshInstance3D:
	var n := 64
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var r := Vector2(x + 0.5 - n / 2.0, y + 0.5 - n / 2.0).length() / (n / 2.0)
			var a := clampf(1.0 - r, 0.0, 1.0)
			img.set_pixel(x, y, Color(0, 0, 0, 0.6 * a * a * (3.0 - 2.0 * a)))
	_shadow_mat = StandardMaterial3D.new()
	_shadow_mat.albedo_texture = ImageTexture.create_from_image(img)
	_shadow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_shadow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var q := PlaneMesh.new()
	q.size = Vector2(0.9, 0.6)
	q.material = _shadow_mat
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.position.y = 0.01
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi
