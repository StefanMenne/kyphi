class_name ItemLogic
extends RefCounted
## Ansehen und Kombinieren im Inventar, unabhängig vom Raum.

const LOOK := {
	"batteries": "Zwei AA-Batterien. Noch fast voll.",
	"ladder": "Die Malerleiter. Zusammengeklappt passt sie durch jede Tür.",
	"tweezers": "Eine Pinzette.",
	"evidence_bag": "Fundtütchen. Für alles, was man besser nicht anfasst.",
	"evidence_bag_hair": "Ein langes graues Haar, sauber gesichert.",
	"brush": "Ein weicher Pinsel.",
	"brush_soot": "Der Pinsel ist voller Ruß.",
	"spatula": "Ein Spatel. Mein Universalwerkzeug.",
	"spatula_soot": "Feiner Ruß von der Decke.",
	"masking_tape": "Kreppband: „VORSICHT – FRISCH RESTAURIERT“.",
	"caliper": "Ein Messschieber, mit Tiefenmaß.",
	"uv_lamp": "Eine UV-Lampe. Alter Schellack leuchtet darunter grünlich.",
	"depot_key": "Der Depotschlüssel. Ordnungsgemäß eingetragen.",
	"id_card": "Eine graue Karte mit Chip. Kein Name, kein Foto. Nur eine rote 666.",
	"lighter": "Frau Ackermanns Feuerzeug. Offiziell besitzt sie keins.",
	"saucer": "Eine Untertasse. Sonst mische ich darauf Retuschierfarben.",
	"cone_saucer": "Der Kegel glimmt. Feiner Rauch steigt auf.",
	"drill": "Ein Akkuschrauber. Für Spezialschrauben habe ich keinen Bit.",
	"drill_bit": "Akkuschrauber mit Dreikant-Bit.",
	"drill_battery": "Ein Akku für Akkuwerkzeug. Leer.",
	"drill_battery_charged": "Der Akku, frisch geladen.",
	"fuse": "Eine Sicherung, 10 mal 38 Millimeter.",
	"glycol_canister": "Frostschutz, Glykol. „Pistenraupe“ steht drauf.",
	"thermos": "Eine Thermoskanne mit heißem Tee.",
	"salt": "Salz aus der Kantine.",
	"runner_broken": "Ein Steigschutzläufer. Die Feder ist gebrochen.",
	"runner": "Ein neuer Steigschutzläufer.",
	"duct_tape": "Gewebeband. Hält alles, was nicht halten will.",
	"tape_core": "Eine leere Rolle. Nur noch Pappe und ein Rest Klebeband.",
	"medal": "Die Medaille von 412. Gesprungen. Und durch den Sprung riecht es nicht nach Kyphi. Eher nach Knoblauch.",
	"spare_brush": "Eine Kohlebürste mit Kupferlitze. Graphit mit Kupfer, schwer für ihre Größe.",
	"emery_cloth": "Ein Streifen Schleifleinen, so lang wie die im Abfalleimer.",
	"evidence_bag_coal": "Feiner schwarzer Staub mit einem Kupferschimmer. Ein echtes Pigment.",
	"walnut_oil": "Walnussöl. Ein trocknendes Öl, wie es Maler seit Jahrhunderten nehmen.",
	"cup": "Ein leerer Becher aus der Werkstatt.",
	"cup_water": "Ein Becher Leitungswasser.",
	"cup_clay": "Grauer Brei. Der Brocken ist im Wasser aufgequollen und läuft über den Rand.",
	"cup_salt_water": "Salzwasser. Ein paar Kristalle hängen noch am Rand.",
	"cup_lump": "Der Brocken liegt im Salzwasser und bleibt hart. Nichts quillt.",
	"core_lump": "Ein Brocken vom Bohrkern. Grauer Ton, fettig. Wie die Tonerde, mit der wir Salze aus Mauern ziehen.",
	"material_slip": "Ein Materialschein: „1 Hydraulikschlauch DN 16“. Unterschrift Betriebsleiter: leer.",
	"material_slip_signed": "Der Materialschein, unterschrieben und gestempelt. Die Unterschrift ist etwas krakelig. Links eben.",
	"hydraulic_hose": "Ein Hydraulikschlauch mit zwei Steckkupplungen aus Messing.",
	"bucket_water": "Ein Eimer klares Tropfwasser.",
	"timber": "Ein Kantholz. Kurz, schwer, eckig.",
	"detonator_wire": "Ein Zünderdraht mit Stufenschild: Stufe 0, Los 2291. Ein Momentzünder.",
	"guarantee": "Brenners Bürgschaft, mit purpurnem Siegel: „Ich war mit ihm unter Tage.“",
	"accident_report": "Die Unfallanzeige der ABC GmbH. Retter: Martin Kessler. Zeuge: Mirko.",
	"shell_shard": "Eine Schalenscherbe. Dick, mit Knotenreihen, innen orangerot.",
	"sea_snail": "Eine Purpurschnecke in der Pinzette. Ihr Saft ist farblos und stinkt nach Knoblauch.",
	"target_beacon": "Die Zielbake. „Ziel Probe“. Wohin sie gestellt wird, dahin zielen zweihundert Spiegel.",
	"linen_strip_written": "Die Nachricht von 412, purpurn: „Sechs geholt für V. Fünf gegeben. Der sechste liegt bei der Sturmschwalbe, Kasten 12. Wenn ich falle, war es nicht der Wind.“",
	"linen_strip": "Ein Streifen Leinen aus der Medaille. Leer, ein paar blasse, gelbgrüne Flecken. Wer versteckt ein leeres Stück Stoff?",
	"logbook_copy": "Feddersens Abschrift: vier Störungen ohne Zug. Nacht zum 9., 00:40 und 05:10. Nacht zum 21., 01:15, und 11:50.",
	"key_room_6": "Der Schlüssel zu Zimmer 6.",
	"purple_card": "Die purpurne Karte der Revision. Ohne Nummer.",
}

## Becher und was hineinkommt: [Becher vorher, Zutat, Becher nachher, Zutat verbraucht, Satz]
const CUP_MIX := [
	["cup_water", "core_lump", "cup_clay", true, "Bentonit. Trinkt Wasser und wird dreimal so dick. Und die spülen ihre Bohrung mit Wasser."],
	["cup_water", "salt", "cup_salt_water", false, "Eine Prise Salz. Der Streuer ist noch fast voll."],
	["cup_salt_water", "core_lump", "cup_lump", true, "Im Salzwasser bleibt der Brocken, wie er ist. Kein Quellen."],
]

const FIRE := ["incense_cone", "saucer", "lighter"]


func say(text: String, voice := "") -> void:
	await Game.say("martin", text, voice)


func look(id: String) -> void:
	match id:
		"dictaphone":
			if not Game.flag("dictaphone_powered"):
				await say("Mein Diktiergerät. Die Batterien sind leer.")
				return
			await Game.note("Restkapazität: 4 Std.\nSprachaktivierung (VOX): %s" % ("an" if Game.flag("vox") else "aus"))
			if not Game.flag("vox"):
				var i := await Game.choose(["Sprachaktivierung (VOX) einschalten", "Lieber nicht"])
				if i == 0:
					Game.set_flag("vox")
					await say("VOX ist an. Jetzt nimmt es nur auf, wenn es etwas hört.")
		"remote":
			await say("Die Fernbedienung. Da stecken zwei AA-Batterien drin.")
			if await Game.choose(["Batterien herausnehmen", "Lieber nicht"]) == 0:
				Game.swap_item("remote", "batteries")
				Game.set_flag("took_batteries")
				await say("Ohne Batterien ist sie nur noch Deko.")
		"index_card":
			await Game.note("Holtz, Gustav – Grafik\n2 Mappen Radierungen, 19. Jh.\nB-0317")
			await say("Belanglos. Aber Hollmanns Karte stand direkt davor.")
		"index_card_revealed":
			await Game.note("Hollmann, Nachlass –\nWerkzeug, persönl. Gegenst. –\nD-0912")
			await say("D-0912. Regal D, Fach 09, Platz 12.")
		"notebook":
			await Game.note("Eine Skizze der Westwand: fünf Paneele,\nvon hinten nach vorn nummeriert.\nEines ist schraffiert – welche Nummer, ist verwischt.")
			await Game.note("Letzte Seite, zittrige Schrift:\n\n„Sie kommen durch die Wand.\nRauch lügt nicht.“")
			await say("Sie kommen durch die Wand. Rauch lügt nicht.", "martin/notebook")
		"incense_cone":
			if Game.flag("kyphi_known"):
				await say("Kyphi. Tempelräucherwerk aus Hollmanns Kiste.")
			else:
				await say("Ein Räucherkegel aus dunklem Harz. Riecht süßlich.")
		"id_card_black":
			await say("Meine Karte, schwarz gestrichen. Die 666 ist frei geblieben.")
		"screw_bit":
			if Game.flag("screws_found"):
				await say("Dreikant. Genau wie die Schrauben am Paneel.")
			else:
				await say("Ein Schrauberbit mit Dreikantkopf. Damit kann ich noch nichts anfangen.")
		_:
			await say(LOOK.get(id, "Hm."))


func combine(a: String, b: String) -> void:
	var pair := [a, b]
	pair.sort()
	match pair:
		["batteries", "dictaphone"]:
			Game.remove_item("batteries")
			Game.set_flag("dictaphone_powered")
			await say("Das Diktiergerät läuft wieder.")
		["dictaphone", "remote"]:
			await say("Die Fernbedienung. Da stecken zwei AA-Batterien drin.")
		["brush", "spatula_soot"]:
			Game.swap_item("brush", "brush_soot")
			Game.swap_item("spatula_soot", "spatula")
			await say("Ruß auf den Pinsel.")
		["brush_soot", "index_card"]:
			Game.swap_item("index_card", "index_card_revealed")
			Game.swap_item("brush_soot", "brush")
			await say("Die eingedrückte Schrift bleibt hell …")
			await Game.note("Hollmann, Nachlass –\nWerkzeug, persönl. Gegenst. –\nD-0912")
			await say("D-0912. Die Inventarnummer.")
		["index_card", "spatula_soot"]:
			await say("Mit dem Spatel verschmiere ich alles. Dafür braucht es einen Pinsel.")
		["drill", "screw_bit"]:
			Game.remove_item("screw_bit")
			Game.swap_item("drill", "drill_bit")
			await say("Passt.")
		["emery_cloth", "spare_brush"], ["spare_brush", "spatula"]:
			await say("Ein paar Krümel. So schleife ich bis morgen.")
		["id_card", "spare_brush"], ["id_card_black", "spare_brush"]:
			# beschwert wird am Pikiertisch (inner_earth_hydroponics.gd, weight_card)
			if Game.flag("card_weighted"):
				await say("Die Karte wiegt schon, was sie soll.")
			elif not Lift.weight_known():
				await say("Schwerer machen, ja. Aber um wie viel?")
			else:
				await say("Gute Idee. Aber nicht in der Hand. Dafür brauche ich einen Tisch und gutes Licht.")
		["cone_saucer", "lighter"]:
			await say("Brennt schon.")
		["medal", "spatula"]:
			if Game.flag("medal_opened"):
				await say("Die Kapsel ist schon offen. Leer.")
			else:
				Game.set_flag("medal_opened")
				Game.add_item("linen_strip")
				await say("Die Medaille ist eine Kapsel. Jeder Novize trägt darin eine Prise Kyphi.")
				await say("Statt Harz liegt ein aufgerollter Streifen Leinen darin. Leer. Ein paar blasse, gelbgrüne Flecken.")
		["lighter", "linen_strip"]:
			await say("Zitronensaft würde jetzt braun. Das hier nicht.")
		["linen_strip", "uv_lamp"]:
			await say("Die Flecken werden grün. Langsam. Und dabei bleibt es. Die Lampe ist zu schwach.")
		["linen_strip_written", "uv_lamp"]:
			await say("Purpur bleibt Purpur.")
		["core_lump", "cup"]:
			await say("Trocken passiert da gar nichts. Erst Wasser in den Becher.")
		["cup_clay", "salt"]:
			await say("Zu spät. Der Brei ist schon gequollen. Ich bräuchte erst Salzwasser und dann den Brocken.")
		["evidence_bag_coal", "walnut_oil"], ["spatula_soot", "walnut_oil"], ["brush_soot", "walnut_oil"]:
			# angerührt wird am Pikiertisch (inner_earth_hydroponics.gd, mix_paint)
			await say("Gute Idee. Aber nicht in der Hand. Dafür brauche ich einen Tisch und gutes Licht.")
		["bucket_water", "glycol_canister"]:
			await say("Mischen kann ich das auch gleich im Tank.")
		_:
			for m in CUP_MIX:
				if pair == [m[0], m[1]] or pair == [m[1], m[0]]:
					await _mix(m)
					return
			if a in FIRE and b in FIRE:
				await _fire(pair)
			else:
				await say(Room.ITEM_FAIL.pick_random())


## Becher mit Zutat: m = [Becher vorher, Zutat, Becher nachher, Zutat verbraucht, Satz]
func _mix(m: Array) -> void:
	if Game.has(m[2]):
		await say("So einen Becher habe ich schon.")
		return
	Game.swap_item(m[0], m[2])
	if m[3]:
		Game.remove_item(m[1])
	if m[2] == "cup_clay":
		Game.set_flag("clay_seen")
	await say(m[4])


## Kegel, Untertasse und Feuerzeug: angezündet wird nur im Altarraum.
func _fire(pair: Array) -> void:
	if pair == ["lighter", "saucer"]:
		await say("Eine Untertasse anzünden? Nein.")
	elif not FIRE.all(func(i): return Game.has(i)):
		if not Game.has("lighter"):
			await say("Kegel auf die Untertasse, gut. Jetzt fehlt nur Feuer.")
		else:
			await say("Ohne feuerfeste Unterlage brennt mir die Glut auf den Boden.")
	elif Game.room_id != "altar_room":
		await say("Nicht hier. Wenn, dann im Altarraum.")
	else:
		await Game.main.room.light_cone()
