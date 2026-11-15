extends Room
## ABC GmbH: Aushang „Sprengplan Stollen 7“ am Werkstor (Nahansicht ohne Martin). Links die Ortsbrust von vorn,
## rechts der Stollen im Längsschnitt; jedes Bohrloch trägt seine Zündstufe. Bohrlöcher nur in der Ortsbrust, keine
## in der Firste, und keine Stufe 0. Ein Klick führt zurück.


func _init() -> void:
	asset_dir = "abc_blast_plan"
	show_player = false


func build() -> void:
	hotspot("face", "Ortsbrust", "none")
	hotspot("section", "Längsschnitt", "none")
	hotspot("back", "Zurück", "none")
	set_verbs({"back": "go"})


func on_enter(_from: String) -> void:
	if not Game.flag("blast_plan_seen"):
		Game.set_flag("blast_plan_seen")
		await say("Der Sprengplan für Stollen 7. Jedes Bohrloch mit seiner Zündstufe.")


func look(hid: String) -> void:
	match hid:
		"face":
			await say("Die Ortsbrust von vorn. Die Löcher in der Mitte zünden zuerst, Stufe 1, dann nach außen bis Stufe 6.")
		"section":
			await say("Der Stollen von der Seite. Gebohrt wird nur waagerecht in die Ortsbrust. Die Firste bleibt unberührt.")
			if Game.flag("wires_seen"):
				await say("Aber in der Kammer hängen Drähte aus der Firste. Die stehen in keinem Plan.")
		"back":
			await go("abc_station")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"face", "section":
			await refuse("Den lasse ich hängen. Den brauchen die hier noch.")
		"back":
			await go("abc_station")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	if item == "detonator_wire":
		await refuse("Stufe 0. Die kommt im ganzen Plan nicht vor. Die kleinste Stufe ist 1.")
		Game.set_flag("stage0_not_in_plan")
		return
	await super(hid, item)
