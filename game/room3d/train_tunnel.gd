class_name TrainTunnel
extends Node
## Fahrt des Zugs, gesehen durch die Glaswand: Tunnel (train_tunnel.gdshader) und sein Licht in der Kabine
## (train_spill.gdshader). Der Ablauf folgt dem Ton train_ride.ogg.

## Marken im Ton (s): zweiter Ton, Doppelknall, dritter Ton oben, Bremsen von und bis, Ende
const PUSH := 2.8
const BANG: Array[float] = [7.4, 7.56]
const TOP := 9.8
const BRAKE := 14.8
const STOP := 21.8
const END := 23.4

## Tempo im Tunnel (m/s): vor dem zweiten Ton, vor dem Knall, Höchsttempo
const SLOW := 11.0
const FAST := 150.0
const FULL := 420.0
const RING := 14.0                       # m, wie STEP im Shader
const SHOCK_SPEED := 190.0               # m/s, die Druckwelle läuft voraus
const GOLD := Color(1.0, 0.62, 0.25)
const CYAN := Color(0.3, 0.82, 1.0)
const WARM := Color(1.0, 0.80, 0.52)

var time := -1.0                         # s im Ton, -1 = steht
var _way := 0.0
var _windows: Array[ShaderMaterial] = []
var _spill: Array[ShaderMaterial] = []


## Fenster in das Modell (und sein Spiegelbild) hängen; at: Mitte der Glasfläche, size: Breite und Höhe
func add_window(model: Node3D, at: Vector3, size: Vector2, mirrored: bool) -> void:
	var m := ShaderMaterial.new()
	m.shader = preload("res://game/room3d/shaders/train_tunnel.gdshader")
	m.set_shader_parameter("glyphs", preload("res://assets/scenes/train_tunnel/glyphs.jpg"))
	m.render_priority = -3 if mirrored else -1       # hinter der Karte, im Spiegelbild auch unter dem Boden
	var mi := MeshInstance3D.new()
	mi.mesh = _pane(size, 0.10)
	mi.material_override = m
	mi.position = at
	mi.visible = false
	mi.set_meta("glass", true)
	model.add_child(mi)
	_windows.append(m)
	m.set_meta("pane", mi)


## Die eingebrannten Teile fangen das Licht des Tunnels auf
func light_up(parts: Array, floors: Array[String]) -> void:
	var done := {}
	for mi: MeshInstance3D in parts:
		var base := mi.material_override as StandardMaterial3D
		if base == null or done.has(base):
			continue
		done[base] = true
		var m := ShaderMaterial.new()
		m.shader = preload("res://game/room3d/shaders/train_spill.gdshader")
		m.set_shader_parameter("albedo", base.albedo_texture)
		m.set_shader_parameter("gloss", 1.0 if mi.name in floors else 0.35)
		m.render_priority = 0 if mi.name in floors else -2      # vor dem durchscheinenden Boden
		base.next_pass = m
		_spill.append(m)


func start() -> void:
	_way = 0.0
	time = 0.0
	_show()


func stop() -> void:
	time = -1.0
	_show()


## Bild zur Zeit t, ohne die Fahrt abzuspielen (für Prüfbilder)
func seek(t: float) -> void:
	_way = 0.0
	time = 0.0
	while time < t:
		_way += speed(time) * 0.01
		time += 0.01
	_show()


func _process(dt: float) -> void:
	if time < 0.0:
		return
	_way += speed(time + dt * 0.5) * dt
	time += dt
	_show()


static func speed(t: float) -> float:
	if t < PUSH:
		return SLOW * smoothstep(0.2, PUSH, t)
	if t < BANG[0]:
		return SLOW * pow(FAST / SLOW, smoothstep(PUSH, BANG[0], t))
	if t < BRAKE:
		return lerpf(FAST, FULL, smoothstep(BANG[0], TOP, t))
	return FULL * pow(1.0 - clampf((t - BRAKE) / (STOP - BRAKE), 0.0, 1.0), 2.6)


## 0 einzelne Ringe, 1 Lichtströme
static func rush(t: float) -> float:
	return smoothstep(BANG[0], TOP, t) * (1.0 - smoothstep(BRAKE, BRAKE + 3.0, t))


## Helligkeit der beiden Schläge: weich ansteigend, kein Blitzen
static func flash(t: float) -> float:
	var f := 0.0
	for at in BANG:
		if t > at:
			f = maxf(f, minf((t - at) / 0.06, 1.0) * exp(-(t - at) * 2.6))
	return f


## Sicht durch das Glas
static func clear(t: float) -> float:
	return smoothstep(0.2, 1.8, t) * (1.0 - smoothstep(STOP - 0.2, STOP + 1.0, t)) if t >= 0.0 else 0.0


func _show() -> void:
	var t := time
	var v := speed(maxf(t, 0.0))
	var shutter := lerpf(0.018, 2.0 * RING / FULL, smoothstep(FAST * 0.4, FULL, v))
	var shock := Vector2(-1, -1)
	for i in 2:
		if t > BANG[i] and t < BANG[i] + 2.0:
			shock[i] = 1.0 + (t - BANG[i]) * SHOCK_SPEED
	for m in _windows:
		(m.get_meta("pane") as MeshInstance3D).visible = clear(t) > 0.0
		m.set_shader_parameter("open", clear(t))
		m.set_shader_parameter("way", fposmod(_way, RING * 1000.0))
		m.set_shader_parameter("blur", v * shutter)
		m.set_shader_parameter("rush", rush(maxf(t, 0.0)))
		m.set_shader_parameter("flash", flash(t))
		m.set_shader_parameter("shock", shock)
		m.set_shader_parameter("bend", 0.0011 * sin(t * 0.55) * (1.0 - 0.6 * rush(maxf(t, 0.0))))
	_light_cabin(t, v)


## Jeder Ring zieht als Schein durch die Kabine; schnell hintereinander verschmelzen sie zu gleichmäßigem Licht
func _light_cabin(t: float, v: float) -> void:
	var phase := _way / RING
	var pulse := pow(0.5 + 0.5 * cos(TAU * phase), 3.0)
	var steady := smoothstep(RING * 1.2, RING * 3.5, v)       # ab 3 Ringen je Sekunde kein Flackern mehr
	var ring := GOLD if posmod(roundi(phase), 2) == 0 else CYAN
	var color := ring.lerp(GOLD.lerp(CYAN, 0.45), steady).lerp(WARM, rush(maxf(t, 0.0)))
	var power := lerpf(pulse, 0.45, steady) * 1.1 + 1.5 * rush(maxf(t, 0.0))
	var bang := flash(t)
	color = color.lerp(Color(0.85, 0.94, 1.0), bang)
	for m in _spill:
		m.set_shader_parameter("light", color)
		m.set_shader_parameter("power", (power + 2.0 * bang) * clear(t))


## Rechteck mit runden Ecken (Radius r), das nach vorn zeigt
func _pane(size: Vector2, r: float) -> ArrayMesh:
	var points := PackedVector2Array()
	for i in 4:
		var c: Vector2 = Vector2(size.x / 2 - r, size.y / 2 - r) * [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)][i]
		for k in 9:
			points.append(c + Vector2.from_angle(PI / 2 * (i + k / 8.0)) * r)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in points.size():
		for q: Vector2 in [Vector2.ZERO, points[(i + 1) % points.size()], points[i]]:
			st.add_vertex(Vector3(q.x, q.y, 0))
	return st.commit()
