class_name LockFog
extends MeshInstance3D
## Dampf der Zugschleuse (lock_fog.gdshader): Strahlen aus Ritzen und Ventilen und eine Nebelwand, die durch die Halle
## rollt. Kind der Schleuse; at(t) stellt das Bild zur Zeit t des Tons ein (Marken in TrainLock).

const RED := Color(1.0, 0.10, 0.05)
const CYAN := Color(0.12, 0.85, 1.0)
## Schritte je Sehstrahl; auf langsamen Rechnern bis hinunter zu FEW
const STEPS := 34
const FEW := 14
const LAMPS: Array[Vector3] = [Vector3(0, 3.65, 0.6), Vector3(-3.02, 1.93, 0.6), Vector3(3.02, 1.93, 0.6)]
## Ventile: Ursprung, Richtung. Die ersten beiden sind die unten rechts und links, die am Schluss zuerst zischen
const VALVES := [
	[Vector3(2.75, 0.35, 0.2), Vector3(-0.62, 0.10, 0.78)],
	[Vector3(-2.75, 0.35, 0.2), Vector3(0.62, 0.10, 0.78)],
	[Vector3(2.75, 2.3, 0.2), Vector3(-0.45, -0.22, 0.86)],
	[Vector3(-2.75, 2.3, 0.2), Vector3(0.45, -0.22, 0.86)],
	[Vector3(1.3, 3.2, 0.2), Vector3(-0.10, -0.62, 0.78)],
	[Vector3(-1.3, 3.2, 0.2), Vector3(0.10, -0.62, 0.78)],
]

var _mat := ShaderMaterial.new()
var _steps := STEPS
var _pace := 0.02                        # s je Bild, geglättet


func _init() -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	mesh = quad
	extra_cull_margin = 1000.0
	visible = false
	set_meta("glass", true)
	var n := NoiseTexture3D.new()
	n.width = 64
	n.height = 64
	n.depth = 64
	n.seamless = true
	var f := FastNoiseLite.new()
	f.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	f.frequency = 0.035
	f.fractal_octaves = 4
	n.noise = f
	_mat.shader = preload("res://game/room3d/shaders/lock_fog.gdshader")
	_mat.render_priority = 100
	_mat.set_shader_parameter("noise", n)
	_mat.set_shader_parameter("lamps", PackedVector3Array(LAMPS))
	material_override = _mat


func _process(dt: float) -> void:
	if visible:
		_pace = lerpf(_pace, dt, 0.15)
		if _pace > 0.045:
			_steps = maxi(_steps - 1, FEW)


## lamp: Helligkeit der Signallampen, safe: sie leuchten türkis
func at(t: float, lamp: float, safe: bool) -> void:
	visible = t >= 0.0
	var dust := maxf(t - TrainLock.SLAM, 0.0)
	var blast := t - TrainLock.AIR
	var last := t - TrainLock.HISS[2]
	var suck := smoothstep(TrainLock.AIR + 1.6, TrainLock.OFF, t) if last < 0.0 else 0.0
	var bank := 0.75 * smoothstep(0.0, 0.08, dust) * exp(-dust * 1.6)          # Staub beim Aufschlag
	var reach := 2.6 * (1.0 - exp(-dust * 3.0))
	var height := 0.45
	var flow := 1.5 * (1.0 - exp(-dust * 2.0))
	if blast > 0.0:                                 # Nebelwand, dann saugt die Turbine sie zurück
		bank = maxf(bank, 1.0 * smoothstep(0.0, 0.25, blast) * (1.0 - 0.35 * suck))
		reach = maxf(reach, 8.0 * (1.0 - exp(-blast * 1.2))) * (1.0 - 0.6 * suck)
		height = lerpf(lerpf(0.5, 1.45, smoothstep(0.0, 1.8, blast)), 0.7, suck)
		flow += 5.0 * (1.0 - exp(-blast * 0.6)) - 1.3 * pow(clampf(t - TrainLock.AIR - 1.6, 0.0, TrainLock.OFF - TrainLock.AIR - 1.6), 2.0)
		bank *= 1.0 - 0.7 * smoothstep(TrainLock.OFF, TrainLock.HISS[0], t)
	if last > 0.0:                                  # der ganze Raum füllt sich
		var fill := smoothstep(0.2, 2.5, last)
		bank = maxf(bank, lerpf(0.95, 2.4, pow(fill, 1.6)) * smoothstep(0.0, 0.2, last))
		reach = maxf(reach, 14.0 * (1.0 - exp(-last * 0.8)))
		height = lerpf(0.6, 5.5, fill * fill)
		flow += 8.0 * (1.0 - exp(-last * 0.6))
	for p in [["bank", bank], ["reach", reach], ["height", height], ["flow", flow], ["streak", suck], ["time", t],
			["room_glow", 0.35 if safe else 0.22],
			["bright", 1.0 + 0.55 * smoothstep(0.6, 2.4, last)], ["steps", _steps]]:
		_mat.set_shader_parameter(p[0], p[1])
	var color := CYAN if safe else RED
	_mat.set_shader_parameter("lamp_color", Vector3(color.r, color.g, color.b) * lamp)
	_mat.set_shader_parameter("to_lock", global_transform.affine_inverse())
	_set_jets(t)


func _set_jets(t: float) -> void:
	var from := PackedVector4Array()
	var aim := PackedVector4Array()
	for i in VALVES.size():
		var power := _burst(t - TrainLock.AIR, 0.7, 0.9)
		var age := t - TrainLock.AIR
		if t > TrainLock.HISS[0]:
			var start: float = TrainLock.HISS[i] if i < 2 else TrainLock.HISS[2]
			age = t - start
			power = _burst(age, 0.22, 0.25) if i < 2 else 0.0
			if t > TrainLock.HISS[2]:
				age = t - TrainLock.HISS[2]
				power = _burst(age, 1.4, 0.9)
		var o: Vector3 = VALVES[i][0]
		var d: Vector3 = (VALVES[i][1] as Vector3).normalized()
		from.append(Vector4(o.x, o.y, o.z, (5.0 if i < 2 and t > TrainLock.OFF else 2.6) * power))
		aim.append(Vector4(d.x, d.y, d.z, 0.2 + 5.5 * (1.0 - exp(-maxf(age, 0.0) * 5.0))))
	_mat.set_shader_parameter("jets", from)
	_mat.set_shader_parameter("aims", aim)


## Stoß: sofort da, hold Sekunden voll, verklingt mit fade
static func _burst(age: float, hold: float, fade: float) -> float:
	return 0.0 if age <= 0.0 else minf(age / 0.05, 1.0) * exp(-maxf(age - hold, 0.0) / fade)
