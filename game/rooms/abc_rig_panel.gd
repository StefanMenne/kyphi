extends Room
## ABC GmbH: Wartungsklappe des Bohrwagens in der Kammer (Nahansicht ohne Martin): links der Hydrauliktank mit
## Schauglas, in der Mitte der gerissene Schlauch, rechts die zwei Steckkupplungen. Hydraulikschlauch einsetzen
## (hose_new), Glykol und Tropfwasser in den Tank (tank_half bei einem, tank_full bei beidem, beliebige Reihenfolge).


func _init() -> void:
	asset_dir = "abc_rig_panel"
	show_player = false


func build() -> void:
	hotspot("back", "Zurück", "none")
	hotspot("panel", "Wartungsklappe", "none")
	hotspot("tank", "Hydrauliktank", "none")
	hotspot("hose", "Gerissener Schlauch", "none")
	hotspot("couplings", "Steckkupplungen", "none")
	set_verbs({"back": "go"})


func refresh() -> void:
	layers["hose_new"].visible = Game.flag("hose_replaced")
	var n := int(Game.flag("tank_glycol")) + int(Game.flag("tank_water"))
	layers["tank_half"].visible = n == 1
	layers["tank_full"].visible = n == 2


func display_name(hs: Dictionary) -> String:
	if hs["id"] == "hose" and Game.flag("hose_replaced"):
		return "Neuer Schlauch"
	return hs["name"]


func on_enter(_from: String) -> void:
	if not Game.flag("rig_panel_seen"):
		Game.set_flag("rig_panel_seen")
		await say("Der Tank ist leer, der Schlauch zerfetzt. Alles, was drin war, liegt als Pfütze auf der Sohle.")


func look(hid: String) -> void:
	match hid:
		"tank":
			if Game.flag("tank_full"):
				await say("Das Schauglas ist voll. Wasser und Glykol, wie es sich gehört.")
			elif Game.flag("tank_glycol"):
				await say("Halb voll, nur Glykol. HFC ist zur Hälfte Wasser.")
			elif Game.flag("tank_water"):
				await say("Halb voll, nur Wasser. Ohne Glykol ist das keine HFC.")
			else:
				await say("Der Hydrauliktank. Das Schauglas ist leer.")
		"hose", "couplings":
			if Game.flag("hose_replaced"):
				await say("Der neue Schlauch sitzt. Die Kupplungen sind eingerastet.")
			else:
				await say("Der Schlauch ist geplatzt, zwischen zwei Steckkupplungen aus Messing.")
		"back", "panel":
			await go("abc_chamber")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"back", "panel":
			await go("abc_chamber")
		"hose", "couplings":
			if Game.flag("hose_replaced"):
				await refuse("Der sitzt.")
			else:
				await refuse("Ohne neuen Schlauch nützt es nichts, den alten abzuziehen.")
		"tank":
			await refuse("Da muss etwas hinein. Mit den Händen geht das schlecht.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match item:
		"hydraulic_hose":
			if hid in ["hose", "couplings", "panel"]:
				await Game.main.flush_gesture()
				Game.remove_item("hydraulic_hose")
				Game.set_flag("hose_replaced")
				refresh()
				await say("Alten Schlauch ab, neuen auf. Klick, klick. Ohne Werkzeug.")
				return
		"glycol_canister":
			if hid in ["tank", "panel"]:
				await fill("tank_glycol", "glycol_canister", "Der ganze Kanister. Das Schauglas steht bei der Hälfte.")
				return
		"bucket_water":
			if hid in ["tank", "panel"]:
				await fill("tank_water", "bucket_water", "Tropfwasser hinterher. Das Schauglas steigt.")
				return
		"cup_water", "cup_salt_water":
			if hid in ["tank", "panel"]:
				await refuse("Ein Becher. Damit stehe ich morgen noch hier.")
				return
	await super(hid, item)


func fill(flag: String, item: String, line: String) -> void:
	if Game.flag(flag):
		await refuse("Davon ist schon genug drin.")
		return
	await Game.main.flush_gesture()
	Game.remove_item(item)
	Game.set_flag(flag)
	if Game.flag("tank_glycol") and Game.flag("tank_water"):
		Game.set_flag("tank_full")
	refresh()
	await say(line)
	if Game.flag("tank_full"):
		await say("Voll. Halb Glykol, halb Wasser. HFC, wie im Lehrbuch.")
