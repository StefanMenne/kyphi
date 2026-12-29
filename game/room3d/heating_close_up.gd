class_name HeatingCloseUp
extends CanvasLayer
## Nahansicht der Schalttafel: eigene Kamera dicht vor der Tafel, unsichtbare Klickflächen auf den Drehschaltern (je
## Klick eine Stufe weiter) und „Zurück“.

signal closed

const DISTANCE := 1.12
const CLICK := 96.0
const SCREEN := Vector2(1344, 768)

## Stellt die Heizung ein; false, wenn die Sicherung fliegt
var _set: Callable
var _board: HeatingBoard
var _h: Array
var _locked := false
var _camera := Room3DCamera.new()


func _init(board: HeatingBoard, levels: Array, set_heating: Callable) -> void:
	layer = 5  # unter der Oberfläche (Untertitel bleiben sichtbar)
	_board = board
	_h = levels.duplicate()
	_set = set_heating


func _ready() -> void:
	add_child(_camera)
	_camera.global_transform = _board.global_transform.translated_local(Vector3(0, 0.045, HeatingBoard.FRONT + DISTANCE))
	_camera.make_current()
	var back_plane := Control.new()        # Klicks daneben sollen nicht in den Raum gehen
	back_plane.size = SCREEN
	back_plane.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(back_plane)
	for i in _h.size():
		var c := Control.new()
		c.size = Vector2(CLICK, CLICK)
		c.position = _camera.to_screen(_board.to_global(HeatingBoard.knob_at(i))) - c.size / 2.0
		c.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		c.gui_input.connect(_on_knob.bind(i))
		add_child(c)
	var back := Button.new()
	back.text = "Zurück"
	back.add_theme_font_size_override("font_size", 26)
	back.position = Vector2(SCREEN.x / 2.0 - 90, 700)
	back.custom_minimum_size = Vector2(180, 52)
	back.pressed.connect(func(): if not _locked: closed.emit())
	add_child(back)


func _on_knob(event: InputEvent, i: int) -> void:
	if _locked or not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var h := _h.duplicate()
	h[i] = (int(h[i]) + 1) % HeatingBoard.STATES.size()
	_board.show_levels(h)
	Game.main.sounds.event("switch")
	if _set.call(h):
		_h = h
		return
	_locked = true
	await get_tree().create_timer(0.3).timeout
	_h.fill(0)
	_board.show_levels(_h)
	await Game.say("martin", "Zack. Zu viel auf einmal, die Sicherung ist rausgeflogen. Alles wieder auf Aus.")
	_locked = false
