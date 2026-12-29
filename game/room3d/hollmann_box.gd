class_name HollmannBox
extends RefCounted
## Hollmanns Kiste auf dem Boden des Depots: bewegt Deckel, Werkzeug und Zwischenboden und zeigt den Messschieber. Die
## Teile stehen im GLB so, wie die Kiste gepackt ist (box_on_floor() in kyphi-assets/rooms3d/depot/scene.py), der
## Boden liegt dort zweimal: flach und hochgeklappt (tool_box_board_up).

enum State { CLOSED, OPEN, EMPTY_TOP }

## Lagen im Maß der Kiste: Mitte des Deckels links an der Kiste, Weg des Werkzeugs rechts neben sie
const LID_LEANING := Vector3(-0.262, 0.245, 0.0)
const LID_ANGLE := 65.0
const TOOLS_ASIDE := Vector3(0.52, -0.04, 0.14)
const BOARD_ANGLE := -93.0
## Blick in die offene Kiste, im Maß der Kiste
const VIEW_AT := Vector3(0.03, 0.08, 0.0)
const VIEW_PITCH := 62.0
const VIEW_DIST := 0.95
## beim Messen flacher, damit man den Messschieber von der Seite sieht
const MEASURE_AT := Vector3(0.08, 0.16, 0.0)
const MEASURE_PITCH := 34.0

var _lid: Node3D
var _tools: Node3D
var _board: Node3D
var _board_up: Node3D
var _calipers: Array[Node3D] = []
var _frame: Transform3D
var _lid_home: Transform3D
var _tools_home: Transform3D
var _board_home: Transform3D
var _up_home: Transform3D


## part: Name -> Knoten im Raum
func _init(part: Callable) -> void:
	_frame = part.call("tool_box").transform
	_lid = part.call("tool_box_lid")
	_tools = part.call("tool_box_tools")
	_board = part.call("tool_box_board")
	_board_up = part.call("tool_box_board_up")
	_calipers = [part.call("tool_caliper_outside"), part.call("tool_caliper_inside")]
	_lid_home = _lid.transform
	_tools_home = _tools.transform
	_board_home = _board.transform
	_up_home = _board_up.transform


func view(measuring := false) -> Transform3D:
	var b := Basis(Vector3.RIGHT, deg_to_rad(-MEASURE_PITCH if measuring else -VIEW_PITCH))
	return _frame * Transform3D(b, (MEASURE_AT if measuring else VIEW_AT) + b.z * VIEW_DIST)


## Zustand ohne Bewegung; shown: die Kiste steht da
func show_state(shown: bool, state: State) -> void:
	_lid.visible = shown
	_tools.visible = shown
	show_caliper(-1)
	_move_lid(0.0 if state == State.CLOSED else 1.0)
	_move_tools(1.0 if state == State.EMPTY_TOP else 0.0)
	_turn_board(1.0 if state == State.EMPTY_TOP else 0.0)
	if not shown:
		_board.hide()
		_board_up.hide()


func open_lid() -> void:
	await _animate(_move_lid, 0.9)


## Werkzeug neben die Kiste, dann den Zwischenboden hoch
func lift_board() -> void:
	await _animate(_move_tools, 1.0)
	Game.main.sounds.event("board")
	await _animate(_turn_board, 1.0)


## 0 außen, 1 innen, -1 keiner
func show_caliper(which: int) -> void:
	for i in _calipers.size():
		_calipers[i].visible = i == which


func _animate(step: Callable, time: float) -> void:
	if Game.fast:
		step.call(1.0)
		return
	var t := _lid.create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_method(step, 0.0, 1.0, time)
	await t.finished


func _move_lid(k: float) -> void:
	var leaning := _frame * Transform3D(Basis(Vector3.BACK, deg_to_rad(LID_ANGLE)), LID_LEANING)
	_lid.transform = _lid_home.interpolate_with(leaning, k)
	_lid.position.y += 0.12 * sin(k * PI)


func _move_tools(k: float) -> void:
	_tools.transform = _tools_home
	_tools.position += _frame.basis * TOOLS_ASIDE * k + Vector3(0, 0.25 * sin(k * PI), 0)


func _turn_board(k: float) -> void:
	var a := deg_to_rad(BOARD_ANGLE)
	_board.transform = _board_home * Transform3D(Basis(Vector3.RIGHT, a * k), Vector3.ZERO)
	_board_up.transform = _up_home * Transform3D(Basis(Vector3.RIGHT, a * (k - 1.0)), Vector3.ZERO)
	_board.visible = k < 0.4
	_board_up.visible = not _board.visible
