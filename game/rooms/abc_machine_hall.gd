extends Room
## ABC GmbH: Maschinenhalle (concept/abc_gmbh.md, „Maschinenhalle“). 2944 px breit, Martin mittelgroß. Von links:
## Tor zum Werkstor, Lehrring an der Wand, Dahlbusch-Bombe auf zwei Böcken, Schneidrad, Bohrkernkisten,
## Rettungsbohranlage mit Standrohr, Spültank mit leeren Säcken, Versorgungsbohrung mit Dreibein, Winde und
## Kapsel, Grubentelefon. Kowalke steht am Bohrplatz, sobald die Bohrung läuft.
##
## Ebenen: rig_running (Leuchte grün), bore_through (Gestänge gezogen, Bombe am Seil der Anlage über dem
## Standrohr) mit trestles_empty, supply_down (Versorgungskapsel unten).

var kowalke: Npc


func _init() -> void:
	asset_dir = "abc_machine_hall"


func build() -> void:
	tint = Color(0.94, 0.95, 0.95)
	kowalke = add_npc("kowalke", [], "kowalke_hall")
	hotspot("gate", "Tor zum Werkstor", "none")
	hotspot("ring", "Roter Ring")
	hotspot("bomb", "Rettungskapsel")
	hotspot("cutter", "Schneidrad")
	hotspot("cores", "Bohrkernkisten")
	hotspot("rig", "Rettungsbohranlage")
	hotspot("standpipe", "Standrohr")
	# dieselbe Bombe am Seil der Bohranlage über dem Standrohr, sobald die Bohrung durch ist
	hotspot("bomb_hanging", "Rettungskapsel")
	hotspot("tank", "Spültank")
	hotspot("sacks", "Leere Säcke")
	hotspot("supply", "Versorgungsbohrung")
	hotspot("phone", "Grubentelefon")
	hotspot("kowalke", "Kowalke", "none")
	set_verbs({"gate": "go", "kowalke": "talk", "phone": "talk"})


func refresh() -> void:
	var through := Abc.rig_through()
	layers["rig_running"].visible = Abc.rig() == "running"
	layers["bore_through"].visible = through
	layers["trestles_empty"].visible = through
	layers["supply_down"].visible = Game.flag("supply_down")
	kowalke.visible = Abc.kowalke_in_hall()
	var hs = find_hotspot("kowalke")
	hs["area"] = Rect2(kowalke.position, kowalke.texture.get_size())


func display_name(hs: Dictionary) -> String:
	if hs["id"] == "ring" and Game.flag("ring_known"):
		return "Lehrring"
	if hs["id"] in ["bomb", "bomb_hanging"] and Game.flag("bomb_known"):
		return "Dahlbusch-Bombe"
	return hs["name"]


func is_active(hid: String) -> bool:
	match hid:
		"kowalke":
			return kowalke.visible
		"bomb":
			return not Abc.rig_through()
		"bomb_hanging":
			return Abc.rig_through()
	return true


func on_enter(from: String) -> void:
	if Abc.rig() == "running" and int(Game.value("rig_seen_at", -1)) < 0:
		Game.set_flag("rig_seen_at", int(Game.value("rooms_entered", 0)))
	if from == "abc_chamber" and Game.flag("rescued") and not Game.flag("rescue_told"):
		Game.set_flag("rescue_told")
		await narrate("[Oben warten Sanitäter. Sie tragen Mirko hinaus. Brenner schüttelt Kowalke die Hand, lange, und geht in sein Büro.]")
		await Game.say("kowalke", "Sie haben die beiden rausgeholt. Ich stemple heute nicht mehr für sie. Das war das Schönste, was ich je nicht getan habe.")
		return
	if not Game.flag("abc_hall_seen"):
		Game.set_flag("abc_hall_seen")
		await say("Eine Halle wie ein Kirchenschiff. Und mittendrin eine Bohranlage, die steht.")


func look(hid: String) -> void:
	match hid:
		"gate":
			await say("Das Tor zum Werkstor.")
		"ring":
			Game.set_flag("ring_known")
			await say("Ein roter Stahlring an einem Haken. Ein Lehrring: 38,5 Zentimeter. So weit ist die Kapsel.")
			await say("Wer da nicht durchpasst, passt auch nicht in die Kapsel.")
		"bomb", "bomb_hanging":
			Game.set_flag("bomb_known")
			if Abc.rig_through():
				await say("Die Dahlbusch-Bombe hängt über dem Bohrloch. Bereit.")
			else:
				await say("Eine Dahlbusch-Bombe. Eine Rettungskapsel für einen Menschen, schmal wie ein Ofenrohr. Lengede, 1963.")
				if Abc.kowalke_in_hall():
					await Game.say("kowalke", "Die Bombe ist fertig. Fehlt nur das Loch.")
		"cutter":
			await say("Das Schneidrad einer Tunnelbohrmaschine, neun Meter. Damit bohren die hier ihre Tunnel für die Sekte.")
		"cores":
			await say("Bohrkerne aus der Rettungsbohrung, Meter für Meter. Bei 41 Metern endet der Kern in grauem Bruch.")
		"rig":
			match Abc.rig():
				"stuck":
					await say("Die Rettungsbohranlage. Steht. Bei 41 Metern sitzt der Meißel fest.")
				_:
					if Abc.rig_through():
						await say("Die Bohrung ist durch. Das Gestänge ist gezogen.")
					else:
						await say("Sie läuft! Die Leuchte ist grün, und das Gestänge dreht sich.")
		"standpipe":
			await say("Das Standrohr. Darunter geht es 58 Meter in die Tiefe.")
		"tank":
			if Abc.rig() == "stuck":
				await say("Der Spültank. Grauer Schlamm, dick wie Pudding.")
			else:
				await say("Der Spültank. Jetzt nur noch dünne braune Brühe.")
		"sacks":
			Game.set_flag("sacks_seen")
			await say("Leere Säcke: „Spülungszusatz KCl – Toninhibitor“. Kaliumchlorid. Alle leer.")
			if Abc.kowalke_in_hall():
				await Game.say("kowalke", "Ist alle. Kommt in KW 47.")
		"supply":
			await say("Die Versorgungsbohrung. Ein Rohr, so dick wie ein Arm, darüber ein Dreibein mit Winde.")
			if Game.flag("supply_down"):
				await say("Die Kapsel ist unten.")
			else:
				await say("Daran hängt eine kleine Kapsel für Wasser und Brote.")
		"phone":
			await say("Das Grubentelefon. Das Kabel läuft ins Rohr, bis hinunter.")
		"kowalke":
			await say("Kowalke. Er lässt die Anlage nicht aus den Augen.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"gate":
			await go("abc_station")
		"kowalke":
			await Abc.talk_kowalke()
		"ring":
			await Abc.use_ring()
		"bomb", "bomb_hanging":
			await use_bomb()
		"cores":
			if Game.has("core_lump"):
				await refuse("Einen Brocken habe ich schon.")
			else:
				await take("core_lump", "Ein Brocken vom Ende des Kerns. Grauer Ton, schwer und speckig.")
		"rig", "standpipe":
			await refuse("Von Bohranlagen lasse ich die Finger. Das ist Kowalkes Sache.")
		"tank":
			await refuse("Da greife ich nicht hinein.")
		"sacks":
			await refuse("Leer.")
		"cutter":
			await refuse("Neun Meter Stahl. Das lasse ich stehen.")
		"supply":
			await use_winch()
		"phone":
			await call_brenner()
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["kowalke", _]:
			if not await Abc.give_kowalke(item, self):
				await Game.say("kowalke", "Was soll ich damit?")
		["supply", "material_slip"], ["supply", "material_slip_signed"]:
			await put_in_capsule(item)
		["supply", _]:
			await refuse("Die Kapsel ist für Wasser und Brote. Und dafür ist sie schon zu klein.")
		["tank", "cup"]:
			await refuse("Den Schlamm will ich nicht im Becher.")
		["tank", _] when item.begins_with("cup"):
			await refuse("Den Becher kippe ich da nicht hinein. Das muss Kowalke machen, mit mehr als einem Becher.")
		["bomb_hanging", "hydraulic_hose"], ["bomb_hanging", "glycol_canister"]:
			await refuse("Erst muss ich selbst hinein. Das nehme ich dann mit.")
		["cores", "core_lump"]:
			await Game.main.flush_gesture()
			Game.remove_item("core_lump")
			await say("Zurück in die Kiste.")
		_:
			await super(hid, item)


func put_in_capsule(item: String) -> void:
	if Game.flag("supply_down"):
		await refuse("Die Kapsel ist unten. Erst muss ich sie heraufholen.")
		return
	await Game.main.flush_gesture()
	Game.remove_item(item)
	Game.set_flag("slip_in_capsule")
	await say("Der Materialschein liegt in der Kapsel.")


func use_winch() -> void:
	await Game.main.flush_gesture()
	if not Game.flag("supply_down"):
		Game.set_flag("supply_down")
		refresh()
		await narrate("[Martin kurbelt. Die kleine Kapsel verschwindet im Rohr, 58 Meter Seil später ruckt es.]")
		return
	Game.set_flag("supply_down", false)
	refresh()
	await narrate("[Martin kurbelt die Kapsel wieder herauf.]")
	if Game.flag("slip_in_capsule"):
		Game.set_flag("slip_in_capsule", false)
		if Game.flag("slip_signed"):
			Game.add_item("material_slip_signed")
			await say("Der Materialschein. Unterschrieben, mit Stempel. Brenner hat da unten sogar einen Stempel.")
		else:
			Game.add_item("material_slip")
			await say("Der Schein ist noch leer. Ich hätte Brenner vorher Bescheid sagen sollen.")


func call_brenner() -> void:
	await Game.main.flush_gesture()
	if Abc.rescued():
		await refuse("Unten ist niemand mehr.")
		return
	if not Game.flag("brenner_called"):
		Game.set_flag("brenner_called")
		await narrate("[Es knackt in der Leitung.]")
		await Game.say("brenner", "Brenner. Wer ist da? Kowalke hat gesagt, oben läuft einer herum, der nicht zu uns gehört.")
		await say("Martin Kessler. Ich will helfen.")
		await Game.say("brenner", "Dann hören Sie zu. Mirkos Bein liegt unter einem Stahlträger. Ich wollte ihn mit dem Bohrwagen anheben.")
		await Game.say("brenner", "Dabei ist der Hydraulikschlauch gerissen. Die ganze Flüssigkeit ist ausgelaufen, und der Arm ist wieder abgesackt.")
		await Game.say("brenner", "Ich habe nur einen Arm. Wir brauchen einen neuen Schlauch, Hydraulikflüssigkeit und jemanden, der hier runterkommt.")
		Game.set_flag("need_hose")
		return
	while true:
		var opts := []
		if Game.flag("slip_in_capsule") and Game.flag("supply_down") and not Game.flag("slip_signed"):
			opts.append("In der Kapsel liegt ein Materialschein.")
		opts.append("Was brauchen Sie?")
		opts.append("Wie geht es Mirko?")
		if Abc.rig() == "running" and not Game.flag("told_brenner_rig"):
			opts.append("Die Bohrung läuft wieder!")
		opts.append_array(["Wofür steht eigentlich ABC?", "Halten Sie durch."])
		var c: String = opts[await Game.choose(opts)]
		await say(c)
		match c:
			"Halten Sie durch.":
				await Game.say("brenner", "Was sollen wir sonst tun.")
				return
			"In der Kapsel liegt ein Materialschein.":
				await Game.say("brenner", "Ein Materialschein. Für meinen eigenen Schlauch, in meinem eigenen Betrieb.")
				await narrate("[Rascheln. Ein Stempel knallt auf Papier.]")
				await Game.say("brenner", "Unterschrieben. Mit links. Ziehen Sie hoch.")
				Game.set_flag("slip_signed")
			"Was brauchen Sie?":
				await Game.say("brenner", "Einen Hydraulikschlauch, Sechzehner, und Hydraulikflüssigkeit. HFC. Kein Öl, Öl brennt.")
				await Game.say("brenner", "Und jemanden, der zwei Hände hat. Durch das Rohr hier passt nur ein Butterbrot.")
			"Wie geht es Mirko?":
				await Game.say("mirko", "Hallo, oben! Mein Bein ist eingeschlafen. Das ist das gute Zeichen, sagt der Chef.")
				await Game.say("brenner", "Er flucht noch. Solange er flucht, ist alles in Ordnung.")
			"Die Bohrung läuft wieder!":
				Game.set_flag("told_brenner_rig")
				await Game.say("brenner", "Ich höre es. Der ganze Stoß zittert. Das schönste Geräusch seit elf Tagen.")
			"Wofür steht eigentlich ABC?":
				await Game.say("brenner", "Ich habe 58 Meter Fels über mir, und Sie fragen das? Fragen Sie Siebert.")


func use_bomb() -> void:
	if Abc.rescued():
		await refuse("Unten ist niemand mehr. Und zum Spaß fahre ich da nicht hinunter.")
		return
	if not Abc.rig_through():
		await refuse("Erst braucht die Bombe ein Loch.")
		return
	if not Game.flag("ring_passed"):
		await Game.main.flush_gesture()
		await Game.say("kowalke", "Halt! Erst durch den Lehrring. Wenn Sie in 30 Metern stecken bleiben, holt Sie keiner mehr raus.")
		return
	if not (Game.has("hydraulic_hose") and Game.has("glycol_canister")):
		await Game.main.flush_gesture()
		await Game.say("kowalke", "Ohne Schlauch und Hydraulikflüssigkeit fahren Sie mir nicht runter. Mit leeren Händen nützen Sie da unten keinem.")
		if Game.has("hydraulic_hose") and Game.flag("hfc_explained"):
			await Game.say("kowalke", "HFC ist Wasser mit Glykol. Ohne Glykol brauchen Sie es gar nicht erst zu versuchen.")
		return
	await Game.main.flush_gesture()
	await Game.say("kowalke", "Schlauch, Glykol, Helm. Arme nach oben. Und nicht an den Wänden festhalten.")
	await narrate("[Martin zwängt sich in die Bombe. Kowalke schließt die Klappe und geht an die Anlage.]")
	Game.set_flag("descended")
	await Game.main.descent()


## Kowalke holt den Schlauch aus dem Materiallager
func fetch_hose() -> void:
	await Game.main.ui.fade_out(0.6)
	Game.set_flag("hose_fetched")
	await Game.wait(0.6)
	await Game.main.ui.fade_in(0.6)
