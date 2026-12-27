class_name Stairs
extends RefCounted
## Gerade Treppe, die in Richtung -z ansteigt: Höhen für Boden, Füße und Gang (Room3D.ground, ground_step, steps).

const TREAD := 0.34
const RISE := 0.17
## So viele Stufentiefen vor der Treppe passt Martin seine Schritte an, sonst tritt er auf die erste Kante
const APPROACH := 3.0

## z der untersten Stufenkante, Zahl der Stufen, Bereich in x, Höhe des Fußes
var foot: float
var count: int
var x0: float
var x1: float
var base: float


func _init(foot_z: float, steps_count: int, from_x: float, to_x: float, base_y := 0.0) -> void:
	foot = foot_z
	count = steps_count
	x0 = from_x
	x1 = to_x
	base = base_y


func height() -> float:
	return count * RISE


func top() -> float:
	return foot - count * TREAD


func covers(p: Vector2) -> bool:
	return p.x >= x0 and p.x <= x1


func _at(p: Vector2) -> float:
	return (foot - p.y) / TREAD


## Rampe für den Körper, etwas unter slope(): gebeugte Knie, sonst reicht das hintere Bein nicht hinunter
func ground(p: Vector2) -> float:
	return base + clampf((_at(p) + 0.5) * RISE - 0.06, 0.0, height())


## Schräge durch die Mitten der Stufen, für Füße in der Luft
func slope(p: Vector2) -> float:
	return base + clampf((_at(p) + 0.5) * RISE, 0.0, height())


func ground_step(p: Vector2) -> float:
	return base + ceilf(_at(p)) * RISE if p.y < foot and p.y > top() else ground(p)


## Zahl der Stufen ab dem Fuß (Kommazahl), auch kurz davor und dahinter (APPROACH), sonst NAN
func steps(p: Vector2) -> float:
	return _at(p) if p.y < foot + APPROACH * TREAD and p.y > top() - APPROACH * TREAD else NAN
