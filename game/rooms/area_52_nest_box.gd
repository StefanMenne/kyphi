extends Room
## Area 52: Nistkasten 12 (Nahansicht ohne Martin). Grundbild: Deckel offen, im Nest ein Ei und die Ringdose mit dem
## sechsten Zünder. Ebenen: closed (nach der Falle), closed_purple (zu und Deckel purpurn), tin_gone (nach der Nacht:
## Deckel wieder offen, Dose weg).
## Die Falle: Saft der Purpurschnecke auf die Dose, Deckel zu; der Saft bleibt im Dunkeln farblos.


func _init() -> void:
	asset_dir = "area_52_nest_box"
	show_player = false


func build() -> void:
	hotspot("back", "Zurück", "none")
	hotspot("nest", "Nest", "none")
	hotspot("lid", "Deckel", "none")
	hotspot("tin", "Blechdose", "none")
	hotspot("egg", "Ei", "none")
	set_verbs({"back": "go"})


func closed() -> bool:
	return Game.flag("tin_marked") and not Game.flag("a52_night_done")


func refresh() -> void:
	var c := closed()
	layers["closed"].visible = c and not Game.flag("lid_purple")
	layers["closed_purple"].visible = c and Game.flag("lid_purple")
	layers["tin_gone"].visible = Game.flag("a52_night_done") and not c


func is_active(hid: String) -> bool:
	if hid == "tin":
		return not closed() and not Game.flag("a52_night_done")
	if hid in ["egg", "nest"]:
		return not closed()
	return true


func on_enter(_from: String) -> void:
	if Game.flag("a52_night_done"):
		if not Game.flag("nest_box_after_night"):
			Game.set_flag("nest_box_after_night")
			await say("Der Deckel steht offen, die Dose ist weg. Und das Ei liegt kalt im Nest.")
	elif closed():
		await say("Der Deckel ist zu. So soll es bleiben, bis jemand anderes ihn öffnet.")
	elif not Game.flag("nest_box_seen"):
		Game.set_flag("nest_box_seen")
		await say("Ein Ei, Nistmaterial und eine flache Blechdose. „Vogelringe 2,8 mm“.")
		if Game.has("detonator_wire"):
			await say("Darin ein Zünder mit Schild: Stufe 0, Los 2291. Dieselbe Nummer wie am Draht aus Stollen 7.")
		else:
			await say("Darin ein Zünder mit Schild: Stufe 0, Los 2291.")
		await say("Der bleibt, wo er ist. In meinem Zimmer wäre er ein Geständnis.")


func look(hid: String) -> void:
	match hid:
		"back":
			await go("area_52_cliff_path")
		"tin":
			if Game.flag("a52_night_done"):
				await say("Die Dose ist weg.")
				return
			await say("Eine Ringdose. Darin der sechste Zünder. Stufe 0, Los 2291.")
		"egg":
			await say("Ein Sturmschwalbenei. Weiß, warm.")
		"nest":
			await say("Trockenes Gras und Federn. Die Dose liegt halb darunter.")
		"lid":
			if closed():
				await say("Der Deckel ist zu.")
			else:
				await say("Der Klappdeckel steht offen.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"back":
			await go("area_52_cliff_path")
		"tin":
			await say("Der bleibt, wo er ist. In meinem Zimmer wäre er ein Geständnis.")
		"egg", "nest":
			await say("Finger weg vom Gelege.")
		"lid":
			if closed():
				await say("Der bleibt zu.")
			else:
				await say("Zumachen kann ich ihn, wenn ich hier fertig bin.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["tin", "sea_snail"]:
			await mark_tin()
		["lid", "sea_snail"]:
			await say("Außen auf den Deckel? In der Sonne wäre das sofort purpurn. Das sähe jeder.")
		["egg", _], ["nest", _]:
			await say("Finger weg vom Gelege.")
		["tin", "tweezers"]:
			await say("Herausnehmen will ich die Dose gerade nicht.")
		_:
			await super(hid, item)


func mark_tin() -> void:
	if Game.flag("tin_marked"):
		await say("Die Dose ist schon eingestrichen.")
		return
	await Game.main.flush_gesture()
	await say("Mit der Pinzette ein paar milchige Tropfen auf die Dose. Den Zünder selbst lasse ich sauber.")
	Game.remove_item("sea_snail")
	Game.set_flag("tin_marked")
	refresh()
	await narrate("[Martin klappt den Deckel zu und setzt die Schnecke unten in der Bucht zurück.]")
	await say("Farblos. Solange es dunkel bleibt.")
	if not Game.flag("bait_set"):
		await say("Fehlt nur noch, dass V. von Kasten 12 erfährt. Hingehen und es erzählen kann ich schlecht.")
