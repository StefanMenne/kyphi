class_name Room
extends Node2D
## Basis aller Schauplätze, zugleich der gemalte 2D-Raum (3D-Räume: Room3D): Hintergrund und Ebenen aus dem Katalog, Hotspots, Laufbereich.
## Alle Koordinaten sind Pixel des Hintergrundbilds. Die Geometrie (Lauffläche, Tiefe,
## Eingänge, Bereiche und Laufpunkte der Hotspots, Position verschiebbarer Sprites) steht in game/rooms/<id>.json und
## lässt sich im Entwicklermodus (F9) bearbeiten.

const LOOK_FAIL := ["Nichts Besonderes.", "Sieht aus wie immer."]
const USE_FAIL := ["Das bringt mir nichts.", "Lieber nicht.", "Nein."]
const ITEM_FAIL := ["Das passt nicht zusammen.", "Damit komme ich nicht weiter.", "Nein."]

var id := ""
## Verzeichnis unter assets/scenes
var asset_dir := ""
var bg_size := Vector2.ZERO
## Lauffläche
var floor_poly := PackedVector2Array()
## Figurhöhe in Pixeln abhängig von der Fußhöhe: [Vector2(y, Höhe) hinten, Vector2(y, Höhe) vorn]
var depth: Array = [Vector2(400, 300), Vector2(768, 500)]
## Herkunftsraum -> [Position, Blickrichtung, Tür-Ebene oder ""]; "" ist der Start
var entries := {}
## Tönung von Martin, nach dem Licht der Szene
var tint := Color.WHITE
## Martin ist in diesem Raum zu sehen (im Zugabteil nicht)
var show_player := true
## Martin trägt hier den Kälteanzug (draußen in der Antarktis)
var suit := false
## Deckkraft von Martins Schatten, nach dem Licht der Szene
var shadow_alpha := 0.6
var hotspots: Array = []
var layers := {}
## verschiebbare Sprites: id -> Sprite2D (Position aus dem Layout; ein Hotspot gleicher id zieht im Editor mit)
var movables := {}
## einfache Figuren dieses Raums (add_npc): Name -> Npc
var npcs := {}


func setup() -> void:
	var info: Dictionary = Game.catalog["scenes"][asset_dir]
	bg_size = Vector2(info["size"][0], info["size"][1])
	add_sprite(load("res://assets/" + info["background"]), Vector2.ZERO)
	for lid in info["layers"]:
		var l: Dictionary = info["layers"][lid]
		var s := add_sprite(load("res://assets/" + l["file"]), Vector2(l["x"], l["y"]))
		s.visible = false
		layers[lid] = s
	build()
	load_layout()
	refresh()


func add_sprite(tex: Texture2D, pos: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.position = pos
	add_child(s)
	return s


## Hotspots, Laufbereich und Eingänge festlegen.
func build() -> void:
	pass


## Ebenen nach dem Spielzustand ein- und ausblenden.
func refresh() -> void:
	pass


func on_enter(_from: String) -> void:
	pass


func movable(sid: String, s: Sprite2D) -> void:
	movables[sid] = s


## Einfache Figur npc_id (Npc) hinter alle Ebenen außer dem Hintergrund legen, im Layout-Editor verschiebbar;
## Untertitel-Punkt und Sprechen übernimmt der Raum (speaker_anchor, set_talking). npc_id ist zugleich der
## Sprecher; dir: Bildverzeichnis, wenn die Figur hier in anderer Größe oder Kleidung steht (kowalke_hall).
func add_npc(npc_id: String, extra: Array = [], dir := "") -> Npc:
	var n := Npc.new(dir if dir != "" else npc_id, extra)
	n.name = npc_id
	add_child(n)
	movable(npc_id, n)
	move_child(n, 1)
	npcs[npc_id] = n
	return n


## Blickrichtung beim Benutzen ("left", "right", "back") steht mit dem Laufpunkt in game/rooms/<id>.json.
## gesture: "auto" (nach der Höhe der Hotspot-Mitte über den Füßen: "low" am Boden, "hip" bis Brusthöhe,
## "high" darüber), fest "low"/"hip"/"high" oder "none" (ohne Gegenstand keine Geste, z. B. Personen und
## offene Durchgänge)
func hotspot(hid: String, name: String, gesture := "auto") -> void:
	hotspots.append({"id": hid, "name": name, "area": Rect2(), "walk": Vector2.ZERO, "face": "back",
		"gesture": gesture, "verb": "use"})


## Verb im Aktionsmenü statt "use": hid -> "talk" oder "take" (nur Icon und Text, die Aktion bleibt use());
## "go" (Türen, Durchgänge) öffnet kein Menü, ein Klick geht direkt.
func set_verbs(verbs: Dictionary) -> void:
	for hid in verbs:
		find_hotspot(hid)["verb"] = verbs[hid]


## Geste beim Benutzen des Hotspots ("" = keine).
## Grenzen für die Höhe der Geste (Körperhöhen über den Füßen): darunter "low", darüber "high", dazwischen "hip"
const GESTURE_LOW := 0.25
const GESTURE_HIGH := 0.7


func gesture_for(hs: Dictionary, with_item: bool, feet = null) -> String:
	if hs["gesture"] == "none" and not with_item:
		return ""
	if hs["gesture"] in ["low", "hip", "high"]:
		return hs["gesture"]
	# Höhe der Hotspot-Mitte über den Füßen in Körperhöhen
	var up: float = (feet.y - (hs["area"] as Rect2).get_center().y) / height_at(feet.y)
	return "low" if up < GESTURE_LOW else ("hip" if up < GESTURE_HIGH else "high")


func layout_path() -> String:
	return "res://game/rooms/%s.json" % id


func load_layout() -> void:
	apply_layout(JSON.parse_string(FileAccess.get_file_as_string(layout_path())))


static func _vec(p: Array) -> Vector2:
	return Vector2(p[0], p[1])


static func _poly(ps: Array) -> PackedVector2Array:
	var poly := PackedVector2Array()
	for p in ps:
		poly.append(_vec(p))
	return poly


## Geometrie aus einem Dictionary im Format von game/rooms/<id>.json übernehmen.
func apply_layout(d: Dictionary) -> void:
	floor_poly = _poly(d["floor"])
	depth = [_vec(d["depth"][0]), _vec(d["depth"][1])]
	entries = {}
	for k in d["entries"]:
		var e: Dictionary = d["entries"][k]
		entries[k] = [Vector2(e["pos"][0], e["pos"][1]), e["face"], e["door"]]
	var sprites: Dictionary = d.get("sprites", {})
	for sid in movables:
		if sid in sprites:
			movables[sid].position = Vector2(sprites[sid][0], sprites[sid][1])
		else:
			push_warning("Sprite %s fehlt in %s" % [sid, layout_path()])
	for hs in hotspots:
		var g = d["hotspots"].get(hs["id"])
		if g == null:
			# neu im Code: in der Bildmitte, im Entwicklermodus zu platzieren
			push_warning("Hotspot %s fehlt in %s" % [hs["id"], layout_path()])
			hs["area"] = Rect2(bg_size / 2 - Vector2(50, 50), Vector2(100, 100))
			hs["walk"] = bg_size / 2
			continue
		hs["area"] = Rect2(g["area"][0], g["area"][1], g["area"][2], g["area"][3])
		hs["walk"] = Vector2(g["walk"][0], g["walk"][1])
		hs["face"] = g.get("face", "back")


## Schreibt die aktuelle Geometrie zurück (ganzzahlig, ein Eintrag pro Zeile).
func save_layout() -> void:
	var v := func(p: Vector2) -> String: return "[%d, %d]" % [roundi(p.x), roundi(p.y)]
	var lines := ["{"]
	lines.append(' "floor": [%s],' % ", ".join(Array(floor_poly).map(v)))
	lines.append(' "depth": [%s],' % ", ".join(depth.map(v)))
	lines.append(' "entries": {')
	var es := []
	for k in entries:
		var e: Array = entries[k]
		es.append('  %s: {"pos": %s, "face": %s, "door": %s}' % [
			JSON.stringify(k), v.call(e[0]), JSON.stringify(e[1]), JSON.stringify(e[2])])
	lines.append(",\n".join(es))
	lines.append(" },")
	if not movables.is_empty():
		var ss := []
		for sid in movables:
			ss.append("%s: %s" % [JSON.stringify(sid), v.call(movables[sid].position)])
		lines.append(' "sprites": {%s},' % ", ".join(ss))
	lines.append(' "hotspots": {')
	var hs_lines := []
	for hs in hotspots:
		var r: Rect2 = hs["area"]
		hs_lines.append('  %s: {"area": [%d, %d, %d, %d], "walk": %s, "face": %s}' % [JSON.stringify(hs["id"]),
			roundi(r.position.x), roundi(r.position.y), roundi(r.size.x), roundi(r.size.y), v.call(hs["walk"]),
			JSON.stringify(hs["face"])])
	lines.append(",\n".join(hs_lines))
	lines.append(" }")
	lines.append("}")
	var f := FileAccess.open(ProjectSettings.globalize_path(layout_path()), FileAccess.WRITE)
	f.store_string("\n".join(lines) + "\n")


func layer_rect(lid: String) -> Rect2:
	var s: Sprite2D = layers[lid]
	return Rect2(s.position, s.texture.get_size())


func is_active(_hid: String) -> bool:
	return true


func display_name(hs: Dictionary) -> String:
	return hs["name"]


func find_hotspot(hid: String) -> Variant:
	for hs in hotspots:
		if hs["id"] == hid:
			return hs
	return null


func hotspot_at(p: Vector2) -> Variant:
	for i in range(hotspots.size() - 1, -1, -1):
		var hs: Dictionary = hotspots[i]
		if not is_active(hs["id"]):
			continue
		if (hs["area"] as Rect2).has_point(p):
			return hs
	return null


## Figurhöhe an der Fußhöhe y.
func height_at(y: float) -> float:
	if is_equal_approx(depth[0].x, depth[1].x):
		return depth[0].y
	return lerpf(depth[0].y, depth[1].y, (y - depth[0].x) / (depth[1].x - depth[0].x))


static func _clamp_poly(p: Vector2, poly: PackedVector2Array) -> Vector2:
	if poly.is_empty() or Geometry2D.is_point_in_polygon(p, poly):
		return p
	var best := p
	var best_d := INF
	for i in poly.size():
		var q := Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % poly.size()])
		if q.distance_to(p) < best_d:
			best_d = q.distance_to(p)
			best = q
	return best


## Auf die Lauffläche.
func clamp_to_floor(p: Vector2) -> Vector2:
	return _clamp_poly(p, floor_poly)


## Bildschirmpunkt für Untertitel einer Figur dieses Raums, sonst null.
func speaker_anchor(speaker: String):
	return npcs[speaker].speech_anchor() if npcs.has(speaker) else null


func set_talking(speaker: String, on: bool) -> void:
	if npcs.has(speaker):
		npcs[speaker].talking = on


# Schnittstelle zu main.gd, soweit sie in 3D-Räumen (Room3D) anders ist

## Passende Martin-Figur; main.gd legt je Art eine an und behält sie.
func create_player() -> Node:
	return Player3D.new()


## Martin an den Eingang für den Herkunftsraum stellen, oder an eine gespeicherte Position (saved_position)
func place_player(from: String, pos = null) -> void:
	var p: Player3D = Game.main.player
	var e: Array = entries.get(from, entries[""])
	p.position = pos if pos != null else e[0]
	p.face(e[1], true)
	p.update_scale()
	if e.size() > 2 and e[2] != "":
		layers[e[2]].visible = true


func saved_position() -> Vector2:
	return Game.main.player.position


## Ohne Laufen an den Laufpunkt des Hotspots
func jump_player(hs: Dictionary) -> void:
	var p: Player3D = Game.main.player
	p.stop()
	p.position = clamp_to_floor(hs["walk"])
	p.update_scale()


func face_hotspot(hs: Dictionary, instant := false) -> void:
	Game.main.player.face(hs["face"], instant, (hs["area"] as Rect2).get_center())


## Beim Ansehen dreht sich Martin nur in 3D-Räumen um.
func face_for_look(_hs: Dictionary) -> void:
	pass


## Ziel eines Klicks auf den Boden, null wenn dort keiner ist
func walk_target(mouse: Vector2) -> Variant:
	return mouse


## Tür, durch die Martin hereinkam, wieder schließen
func close_entry_door(from: String) -> void:
	var door: String = entries.get(from, ["", "", ""])[2]
	if door != "":
		await Game.wait(0.3)
		layers[door].visible = false


# Interaktionen; die Räume überschreiben sie mit match und rufen für den Rest super() auf.

func look(_hid: String) -> void:
	await say(LOOK_FAIL.pick_random())


func use(_hid: String) -> void:
	await refuse(USE_FAIL.pick_random())


func use_item(_hid: String, _item: String) -> void:
	await refuse(ITEM_FAIL.pick_random())


func say(text: String, voice := "") -> void:
	await Game.say("martin", text, voice)


## Martin lehnt ab, ohne etwas zu tun: ohne Benutzen-/Nehmen-Geste.
func refuse(text: String, voice := "") -> void:
	Game.main.pending_gesture = ""
	await say(text, voice)


func narrate(text: String) -> void:
	await Game.say("", text)


## Gegenstand aus dem Raum aufnehmen; die Ebene blendet refresh() über das Flag aus.
func take(item: String, line := "") -> void:
	await Game.main.flush_gesture()
	Game.add_item(item)
	Game.set_flag("took_" + item)
	refresh()
	if line != "":
		await say(line)


## Raum verlassen, die Tür ist dabei kurz offen.
func go(room_id: String, door_layer := "") -> void:
	await Game.main.flush_gesture()
	if door_layer != "":
		layers[door_layer].visible = true
		await Game.wait(0.35)
	await Game.main.change_room(room_id, id)
