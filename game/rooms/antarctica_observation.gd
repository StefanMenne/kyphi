extends Room3D
## Antarktis: Außenbeobachtung unter der Glaskuppel (Teil 2). Das Fernrohr ist eingefroren und wird mit dem Tee
## aus der Thermoskanne aufgetaut. Dann zeigt es die Antenne: Ebene 1-6 mit je einer Windfahne (kein Wind,
## normaler Wind, Sturm; fest je Spiel, siehe Kontrollraum) und die oberste Ebene mit dem erfrorenen 412.

## Draußen steht das Rundumbild der Anlage (AntarcticSky). Maße wie in kyphi-assets/rooms3d/antarctica_observation/scene.py.

const CR := preload("res://game/rooms/antarctica_control_room.gd")
const STAIRWELL := preload("res://game/room3d/shaders/stairwell.gdshader")
const EYE := Vector3(0, 2.0, 0)
const RADIUS := 5.6
## Treppenloch: x von, z von, x bis, z bis
const HOLE := Vector4(-3.35, 0.55, -1.95, 3.55)
const TABLE := Vector3(-0.2, 0.93, -1.7)

var _sky := AntarcticSky.new()
var _map := AntennaMap.new()


func build() -> void:
	camera_box = AABB(Vector3(-3.7, 0.3, -3.7), Vector3(7.4, 3.6, 7.4))
	camera.max_dist = 5.5
	camera.min_pitch = -35.0
	camera.view(0.0, 3.0, 4.2)
	mirror_in_floor(["floor"], 0.72, ["stairs"])
	_sky.setup(self, EYE, RADIUS)
	_see_through_hole("stairs")
	_map.position = TABLE
	add_child(_map)
	_map.setup(_sky.tips)
	# um Tisch, Fernrohr, Windschreiber und Treppenloch herum
	floor_poly = PackedVector2Array([
		Vector2(-1.5, -4.4), Vector2(-1.5, -2.4), Vector2(-1.1, -0.5), Vector2(0.7, -0.5), Vector2(1.1, -1.2),
		Vector2(1.1, -4.6), Vector2(1.55, -4.6), Vector2(1.55, -1.5), Vector2(2.0, -0.7), Vector2(3.3, -0.7),
		Vector2(3.8, -1.4), Vector2(4.5, -1.6), Vector2(4.7, 0.2), Vector2(3.35, 0.5), Vector2(3.2, 1.7),
		Vector2(4.1, 2.2), Vector2(3.5, 3.5), Vector2(2.0, 4.6), Vector2(0.0, 5.0), Vector2(-1.5, 4.7),
		Vector2(-1.5, 0.2), Vector2(-4.7, 0.2), Vector2(-4.5, -1.8), Vector2(-3.4, -3.5)])
	entries = {
		"": [Vector3(-0.4, 0, 1.6), 180.0, ""],
		"antarctica_platform": [Vector3(-2.65, 0, 0.15), 150.0, ""],
	}
	walks = {"stairs": Vector2(-2.65, 0.2), "telescope": Vector2(2.97, -0.65), "recorder": Vector2(3.2, 1.4),
		"antennas": Vector2(-1.55, -4.2)}
	# Himmel, Mond von links, Schein des Hologramms und der Lichtlinie
	martin_light(Vector3(-60, 20, 0), 0.35, Color(0.5, 0.85, 0.8))
	martin_light(Vector3(-27, 142, 0), 0.4, Color(0.62, 0.79, 1.0))
	martin_lamp(TABLE + Vector3(0, 0.5, 0), 1.2, 3.5, Color(0.25, 0.8, 1.0))
	martin_lamp(Vector3(1.2, 3.2, 1.6), 1.2, 4.5, Color(1.0, 0.72, 0.42))
	martin_lamp(Vector3(-2.65, -0.8, 1.8), 1.5, 3.2, Color(1.0, 0.7, 0.35))

	_window("antennas", Vector3(0, 2.6, -6.0), Vector3(9.0, 3.4, 0.1))
	hotspot("stairs", "Treppe nach unten", "none")
	hotspot("antennas", "Antennenfeld")
	hotspot("telescope", "Fernrohr", "high")
	hotspot("recorder", "Windschreiber")
	set_verbs({"stairs": "go"})


## Das Treppenloch reicht unter den durchscheinenden Boden und ist nur durch das Loch zu sehen
func _see_through_hole(n: String) -> void:
	var m := ShaderMaterial.new()
	m.shader = STAIRWELL
	m.set_shader_parameter("albedo", (_node(n).material_override as StandardMaterial3D).albedo_texture)
	m.set_shader_parameter("hole", HOLE)
	_node(n).material_override = m


func highlight(hid: String, on: bool) -> void:
	if hid == "stairs":      # sonst leuchtet das Loch durch den Boden
		(_node(hid).material_override as ShaderMaterial).set_shader_parameter("glow", HIGHLIGHT if on else Color.TRANSPARENT)
	else:
		super(hid, on)


## Unsichtbare Klickfläche für die Aussicht
func _window(hid: String, center: Vector3, size: Vector3) -> void:
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mi.mesh = box
	mi.name = hid
	mi.position = center
	mi.layers = 0                # nur anzuklicken, nicht zu sehen
	mi.set_meta("glass", true)
	_model.add_child(mi)
	mi.owner = _model            # sonst findet _node ihn nicht


func refresh() -> void:
	show_part("tool_telescope_ice", not Game.flag("telescope_thawed"))


func place_player(from: String, pos = null) -> void:
	super(from, pos)
	if from == "antarctica_platform":
		camera.view(-22.0, 6.0, 4.5)     # über Martin hinweg auf Hologramm und große Antenne
		camera.snap()


func on_enter(from: String) -> void:
	if not Game.flag("observation_seen"):
		Game.set_flag("observation_seen")
		await say("Eine Glaskuppel mitten im Eis. Und draußen ein ganzer Wald aus Antennen.")


func look(hid: String) -> void:
	match hid:
		"stairs":
			await say("Die Treppe hinunter zum Bahnsteig.")
		"antennas":
			await say("Antennen, so weit man sieht. Die große direkt vor der Kuppel hat oben eine Plattform.")
		"telescope":
			if Game.flag("telescope_thawed"):
				await say("Das Fernrohr. Motorisiert, man kann es an der Antenne hoch- und runterfahren.")
			else:
				await say("Ein großes Fernrohr. Das Okular ist mit einer dicken Eisschicht überzogen.")
		"recorder":
			await say("Ein alter Windschreiber. Die Nadel zittert ununterbrochen. Da oben stürmt es ohne Pause.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"stairs":
			await go("antarctica_platform")
		"telescope":
			if Game.flag("telescope_thawed"):
				await view_telescope()
			else:
				await say("Durchs Eis sehe ich nur Milchglas. Das Okular muss erst auftauen.")
		"recorder":
			await say("Den lasse ich schreiben. Viel Neues erzählt er nicht: Wind, Wind, Wind.")
		"antennas":
			await say("Zu weit weg. Von hier aus geht das nur mit dem Fernrohr.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["telescope", "thermos"]:
			if Game.flag("telescope_thawed"):
				await say("Das Okular ist schon frei. Den Rest Tee trinke ich lieber selbst.")
				return
			await Game.main.flush_gesture()
			Game.main.sounds.event("tea")
			await say("Ein Schluck heißer Tee aufs Okular …")
			Game.set_flag("telescope_thawed")
			refresh()
			await say("Das Eis schmilzt. Schnell abwischen, bevor es wieder gefriert. Frei!")
		["telescope", "salt"]:
			await say("Salz auf eine Linse? Damit wäre sie hinüber.")
		_:
			await super(hid, item)


func view_telescope() -> void:
	if Game.fast:
		Game.set_flag("saw_412")
		return
	var v := TelescopeView.new()
	add_child(v)
	await v.closed
	v.queue_free()


## Fernrohr-Ansicht: Vollbild mit rundem Rand, Hoch/Runter schwenken um eine Ebene, Verlassen. Bilder und Ankerpunkte
## kommen aus kyphi-assets/rooms3d (antarctica_observation/scene.py, telescope_views).
class TelescopeView extends CanvasLayer:
	signal closed

	const DIR := "res://assets/scenes/antarctica_telescope/"
	const W := 1344.0
	const H := 768.0
	const TOP := 7
	## Bild nach rechts gerückt, damit Mast und Fahne im runden Ausschnitt liegen
	const SHIFT := 75.0
	## Spitze des Fahnenmasts je Ebene (Bildpunkte) und Bildpunkte je Meter
	const MASTS := [Vector2(320, 108), Vector2(374, 120), Vector2(385, 138), Vector2(401, 163), Vector2(419, 191), Vector2(438, 218)]
	const SCALES := [203.3, 196.4, 188.8, 178.3, 166.4, 154.2]
	## In den Fahnenbildern: Spitze des Masts, Bildpunkte je Meter
	const VANE_ORIGIN := Vector2(100, 80)
	const VANE_SCALE := 200.0
	## Fahne im Wind: Welle läuft vom Mast nach außen
	const FLUTTER := """
shader_type canvas_item;
uniform float amount;
uniform float speed;
void fragment() {
	float x = max(UV.x - 0.21, 0.0);
	vec2 at = UV + vec2(0.0, amount * x * (sin(x * 17.0 - TIME * speed) + 0.4 * sin(x * 31.0 - TIME * speed * 1.7)));
	vec4 c = texture(TEXTURE, at);
	c.rgb *= 1.0 + 6.0 * amount * cos(x * 17.0 - TIME * speed) * step(0.001, x);
	COLOR = c * COLOR;
}
"""

	var level := 1
	var _bg := TextureRect.new()
	var _vane := TextureRect.new()
	var _flutter := ShaderMaterial.new()
	var _label := Label.new()
	var _up := Button.new()
	var _down := Button.new()
	var _busy := false

	func _ready() -> void:
		layer = 5
		var black := ColorRect.new()
		black.color = Color.BLACK
		black.size = Vector2(W, 864)
		add_child(black)
		_bg.size = Vector2(W, H)
		_bg.position.x = SHIFT
		add_child(_bg)
		_flutter.shader = Shader.new()
		_flutter.shader.code = FLUTTER
		_vane.material = _flutter
		_vane.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		add_child(_vane)
		var ring := TextureRect.new()
		ring.texture = load("res://assets/ui/scope_ring.png")
		ring.size = Vector2(W, H)
		add_child(ring)
		_label.add_theme_font_size_override("font_size", 30)
		_label.add_theme_color_override("font_color", Color(0.9, 0.95, 1.0))
		_label.add_theme_constant_override("outline_size", 6)
		_label.add_theme_color_override("font_outline_color", Color.BLACK)
		_label.position = Vector2(40, 30)
		add_child(_label)
		var col := VBoxContainer.new()
		col.position = Vector2(W - 210, H / 2 - 130)
		col.add_theme_constant_override("separation", 16)
		add_child(col)
		for b in [_up, _down]:
			b.custom_minimum_size = Vector2(170, 70)
			b.add_theme_font_size_override("font_size", 28)
			col.add_child(b)
		_up.text = "▲ Hoch"
		_down.text = "▼ Runter"
		_up.pressed.connect(_move.bind(1))
		_down.pressed.connect(_move.bind(-1))
		var leave := Button.new()
		leave.text = "Verlassen"
		leave.custom_minimum_size = Vector2(170, 60)
		leave.add_theme_font_size_override("font_size", 24)
		leave.pressed.connect(func(): if not _busy: closed.emit())
		col.add_child(leave)
		_show()

	func _show() -> void:
		var top := level == TOP
		_bg.texture = load(DIR + ("top.jpg" if top else "level_%d.jpg" % level))
		_label.text = "Spitze" if top else "Ebene %d" % level
		_up.disabled = top
		_down.disabled = level == 1
		_vane.visible = not top
		if not top:
			var wind := int(CR.wind()[level - 1])
			var k: float = SCALES[level - 1] / VANE_SCALE
			_vane.texture = load(DIR + "vane_%s.png" % ["calm", "breeze", "storm"][wind])
			_vane.size = _vane.texture.get_size() * k
			_vane.position = _bg.position + MASTS[level - 1] - VANE_ORIGIN * k
			_flutter.set_shader_parameter("amount", [0.004, 0.035, 0.05][wind])
			_flutter.set_shader_parameter("speed", [1.0, 4.0, 26.0][wind])

	func _move(d: int) -> void:
		if _busy:
			return
		_busy = true
		var tw := create_tween()
		tw.tween_property(_bg, "modulate", Color(0.2, 0.2, 0.2), 0.18)
		tw.parallel().tween_property(_vane, "modulate", Color(0.2, 0.2, 0.2), 0.18)
		await tw.finished
		level = clampi(level + d, 1, TOP)
		_show()
		tw = create_tween()
		tw.tween_property(_bg, "modulate", Color.WHITE, 0.25)
		tw.parallel().tween_property(_vane, "modulate", Color.WHITE, 0.25)
		await tw.finished
		if level == TOP and not Game.flag("saw_412"):
			Game.set_flag("saw_412")
			await Game.say("martin", "Da oben liegt jemand. Er rührt sich nicht.")
			await Game.say("martin", "Vielleicht hat er noch etwas bei sich, das mir weiterhilft.")
		_busy = false
