extends Room3D
## ABC GmbH: Materiallager (concept/abc_gmbh.md, „Materiallager“). Links die Tür zur Werkstatt, hinten links das Regal
## „Kleinteile“ mit der Kiste Sicherungen; rechts das Gitter mit Vorhängeschloss, dahinter Schläuche, Fass „HFC“ und die
## Palette Streusalz. Martin kommt nie hinter das Gitter; Schlauch (hose_fetched) und Salz (Abc.rig) holt Kowalke. Das Fass
## ist beim Ansehen eine Nahansicht, damit der Anhänger lesbar ist.
## Maße wie in kyphi-assets/rooms3d/abc_store/scene.py.

const CAGE := AABB(Vector3(-0.62, 0, 0), Vector3(3.4, 2.95, 1.95))
const BARREL_VIEW := [Vector3(1.04, 0.88, 1.88), Vector3(1.04, 0.72, 1.2)]


func build() -> void:
	camera_box = AABB(Vector3(-2.5, 0.25, 0.3), Vector3(5.0, 2.45, 4.5))
	camera.max_dist = 4.0
	camera.solids = [CAGE]
	floor_poly = PackedVector2Array([Vector2(-2.25, 0.85), Vector2(-1.05, 0.85), Vector2(-1.05, 2.35), Vector2(2.3, 2.35),
		Vector2(2.3, 4.05), Vector2(-2.25, 4.05)])
	doors = {"door": -80.0}
	entries = {
		"": [Vector3(-0.8, 0, 3.4), 180.0, ""],
		"abc_workshop": [Vector3(-2.1, 0, 3.15), 90.0, "door"],
	}
	walks = {"door": Vector2(-2.2, 3.2), "shelf": Vector2(-1.65, 0.85), "fuses": Vector2(-1.36, 0.85), "padlock": Vector2(0.3, 2.35),
		"grille": Vector2(0.0, 2.35), "hoses": Vector2(-0.1, 2.35), "barrel": Vector2(1.0, 2.35), "pallet": Vector2(1.95, 2.35)}
	containers = ["shelf", "grille"]
	martin_light(Vector3(-65, 20, 0), 0.5, Color(1.0, 0.92, 0.78))
	martin_light(Vector3(-15, 170, 0), 0.2, Color(1.0, 0.92, 0.80))
	martin_lamp(Vector3(-1.05, 2.0, 2.75), 0.5, 3.0, Color(1.0, 0.82, 0.58))
	hotspot("door", "Tür zur Werkstatt", "hip")
	hotspot("shelf", "Regal „Kleinteile“")
	hotspot("fuses", "Kiste mit Sicherungen")
	hotspot("grille", "Gitter")
	hotspot("padlock", "Vorhängeschloss")
	hotspot("hoses", "Schlauchregal")
	hotspot("barrel", "Fass „HFC“")
	hotspot("pallet", "Palette")
	set_verbs({"door": "go", "fuses": "take"})
	for part in ["hose_rack", "tool_hose"]:
		add_click_area(_node(part), "hoses")
	for part in ["tool_salt", "salt_sign"]:
		add_click_area(_node(part), "pallet")


func refresh() -> void:
	show_part("tool_hose", not Game.flag("hose_fetched"))
	show_part("tool_salt", Abc.rig() == "stuck")


func is_active(hid: String) -> bool:
	return hid == "barrel" or not in_close_up()


## Nahansicht des Fasses durch das Gitter: Martin geht erst hin
func _look_at_barrel() -> void:
	if in_close_up():
		return
	var player: Martin3D = Game.main.player
	if not await player.walk_to(find_hotspot("barrel")["walk"]):
		return
	await player.face(_things["barrel"]["center"])
	enter_close_up(Transform3D(Basis.IDENTITY, BARREL_VIEW[0]).looking_at(BARREL_VIEW[1]))


func look(hid: String) -> void:
	match hid:
		"door":
			await say("Die Tür zur Werkstatt.")
		"shelf":
			await say("Kleinteile. Schrauben, Dübel, Kabelbinder, alles beschriftet.")
		"fuses":
			if Game.flag("fuse_measured"):
				await say("Sicherungen in allen Größen. Auch zehn mal achtunddreißig.")
			else:
				await say("Eine Kiste voller Sicherungen. Lauter verschiedene Größen.")
		"grille":
			await say("Ein Drahtgitter bis unter die Decke. Dahinter lagert das Wertvolle.")
		"padlock":
			await say("Ein Vorhängeschloss. Den Schlüssel hat bestimmt Kowalke.")
		"hoses":
			if Game.flag("hose_fetched"):
				await say("Ein Haken ist leer. Der Schlauch ist auf dem Weg nach unten.")
			else:
				await say("Hydraulikschläuche, aufgerollt. Neu nur gegen Materialschein, nehme ich an.")
		"barrel":
			await _look_at_barrel()
			Game.set_flag("hfc_seen")
			await say("Ein Fass „HFC“. Roter Anhänger: „LEER – Lieferung KW 47“.")
			if Game.flag("need_hose"):
				await say("Das ist die Flüssigkeit, die unten ausgelaufen ist.")
		"pallet":
			if Abc.rig() != "stuck":
				await say("Streusalz. Zwei Säcke fehlen. Die sind jetzt im Spültank.")
			else:
				await say("„Winterdienst – Streusalz“. Eine ganze Palette. Im Berg schneit es selten.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"door":
			await go("abc_workshop", hid)
		"fuses":
			if Game.has("fuse") or Game.flag("gate_fuse_in"):
				await refuse("Eine Sicherung reicht mir.")
			elif not Game.flag("fuse_measured"):
				await refuse("Ich weiß nicht, welche. Ich müsste das Maß kennen.")
			else:
				await take("fuse", "Zehn mal achtunddreißig. Die passt in die Schleuse der Antarktis.")
		"shelf":
			await refuse("Kleinteile brauche ich gerade keine.")
		"grille", "padlock":
			await refuse("Abgeschlossen. Da komme ich nicht ran.")
		"hoses":
			await refuse("Dafür brauche ich einen Materialschein. Und jemanden mit Schlüssel.")
		"barrel":
			await refuse("Leer. Und hinter dem Gitter.")
		"pallet":
			await refuse("Da komme ich nicht ran.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["grille", "material_slip_signed"], ["padlock", "material_slip_signed"], ["hoses", "material_slip_signed"]:
			await refuse("Den Schein muss ich Kowalke geben. Er hat den Schlüssel.")
		["grille", "material_slip"], ["padlock", "material_slip"], ["hoses", "material_slip"]:
			await refuse("Ohne Unterschrift ist der Schein nichts wert. Und den Schlüssel hat Kowalke.")
		["fuses", "caliper"]:
			await refuse("Ich weiß nicht, welche Größe ich suche. Messen muss ich die Sicherung, die fehlt.")
		_:
			await super(hid, item)
