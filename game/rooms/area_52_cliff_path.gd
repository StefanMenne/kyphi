extends Room
## Area 52: Klippenweg (concept/area_52.md, „Klippenweg“), die Drehscheibe der Insel. Zwei Bildschirme, Martin
## mittelgroß, er läuft nur auf dem Weg. Links Stollenmund (Bahnhof) und Hangartor mit Kartenleser (Teil 3), in der
## Mitte die Mauer mit den Nistkästen (Kasten 12, Nahansicht area_52_nest_box), dahinter die Vogelwarte und die
## Kolonie, rechts die Lichtöffnung des Saals mit Treppe, Gästehaus und Leuchtturm, ganz rechts die Treppe zur Bucht.


func _init() -> void:
	asset_dir = "area_52_cliff_path"


func build() -> void:
	tint = Color(1.0, 0.98, 0.95)
	shadow_alpha = 0.7
	hotspot("tunnel", "Stollenmund", "none")
	hotspot("gate", "Tor im Fels")
	hotspot("reader", "Kartenleser")
	hotspot("wall", "Mauer mit Nistkästen")
	hotspot("box12", "Kasten 12")
	hotspot("colony", "Seeschwalben")
	hotspot("hut", "Vogelwarte", "none")
	hotspot("opening", "Runde Brüstung")
	hotspot("hall_steps", "Treppe hinab", "none")
	hotspot("guest_house", "Gästehaus", "none")
	hotspot("lighthouse", "Leuchtturm", "none")
	hotspot("bay_stairs", "Holztreppe", "none")
	set_verbs({"tunnel": "go", "hut": "go", "hall_steps": "go", "guest_house": "go", "lighthouse": "go",
		"bay_stairs": "go"})


func refresh() -> void:
	layers["beacon_placed"].visible = Game.flag("beacon_placed")
	layers["reader_green"].visible = Game.flag("reader_green")
	layers["lid_purple"].visible = Game.flag("lid_purple")


func display_name(hs: Dictionary) -> String:
	if hs["id"] == "opening" and Game.flag("opening_known"):
		return "Lichtöffnung des Saals"
	return hs["name"]


func on_enter(_from: String) -> void:
	if not Game.flag("cliff_path_seen"):
		Game.set_flag("cliff_path_seen")
		await say("Eine Felseninsel. Vogelschutzgebiet, Betreten verboten. Und ein Leuchtturm, der nicht mehr leuchtet.")


func look(hid: String) -> void:
	match hid:
		"tunnel":
			await say("Der Stollenmund. Die Treppe hinunter zum Bahnhof.")
		"gate":
			if Game.flag("reader_green"):
				await say("Das Tor im Fels. Der Kartenleser leuchtet grün.")
			else:
				await say("Ein Stahltor, so grau gestrichen wie der Fels. Man sieht es erst auf den zweiten Blick.")
		"reader":
			await say("Ein Kartenleser. Das rote Licht wartet auf eine Karte, die ich nicht habe.")
		"wall":
			await say("Eine Trockenmauer mit zwanzig und ein paar Nistkästen. Sturmschwalben, sagt das Schild.")
		"box12":
			if Game.flag("a52_night_done"):
				await say("Kasten 12. Die Sturmschwalbe ist nicht zurückgekommen.")
			elif Game.flag("lid_purple"):
				await say("Kasten 12. Der Deckel ist purpurn. Jetzt weiß jeder, dass hier jemand war.")
			else:
				await say("Kasten 12. Eine kleine Emailleplakette mit der 12.")
		"colony":
			await say("Hunderte Seeschwalben am Hang. Alle sehen in dieselbe Richtung, als warteten sie auf etwas.")
		"hut":
			await say("Eine Holzhütte mit grüner Tür. Die Vogelwarte.")
		"opening":
			Game.set_flag("opening_known")
			await say("Eine runde, gemauerte Brüstung um ein Loch im Boden. Unten steht ein Stein im Halbdunkel.")
			if Game.flag("beacon_placed"):
				await say("Daneben steht Malins Bake.")
		"hall_steps":
			await say("Eine Treppe hinab, neben der Brüstung.")
		"guest_house":
			await say("Ein weiß gekalktes Haus mit Schieferdach. Das Gästehaus.")
		"lighthouse":
			await say("Der Leuchtturm. Weiß, ein rotes Band, schwarze Laterne. Oben sitzt kein Licht mehr, sondern ein Leitstand.")
		"bay_stairs":
			await say("Eine Holztreppe die Klippe hinab.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"tunnel":
			await go("area_52_station")
		"hut":
			await go("area_52_bird_station")
		"hall_steps":
			await go("area_52_hall")
		"guest_house":
			await go("area_52_guest_house")
		"lighthouse":
			await go("area_52_control_room")
		"bay_stairs":
			await go("area_52_bay")
		"box12":
			await use_box12()
		"gate", "reader":
			if Game.flag("reader_green"):
				await Game.main.flush_gesture()
				await narrate("[Hinter diesem Tor beginnt Teil 3. Er ist noch nicht gebaut.]")
			else:
				await refuse("Hier besteht meine Karte nicht einmal die Sichtprüfung.")
		"wall":
			await refuse("Zwanzig Kästen auf Verdacht öffnen? Die Vögel würden sich bedanken.")
		"colony":
			await refuse("Die lasse ich in Ruhe.")
		"opening":
			if Game.flag("beacon_placed"):
				await Game.main.flush_gesture()
				Game.set_flag("beacon_placed", false)
				Game.add_item("target_beacon")
				refresh()
				await say("Die Bake nehme ich wieder mit.")
			else:
				await refuse("Hinunterspringen? Ich nehme lieber die Treppe.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["opening", "target_beacon"]:
			await Game.main.flush_gesture()
			Game.remove_item("target_beacon")
			Game.set_flag("beacon_placed")
			refresh()
			await say("Direkt an die Öffnung. Zweihundert Spiegel. Hell wie ein Vormittag, sagt Malin. Hoffentlich hat sie richtig gezählt.")
		["reader", "purple_card"], ["gate", "purple_card"]:
			await Game.main.flush_gesture()
			Game.set_flag("reader_green")
			refresh()
			await narrate("[Der Kartenleser piept. Das Licht springt auf Grün, zum ersten Mal seit der Tür im Museum.]")
		["reader", "id_card_black"], ["reader", "id_card"], ["gate", "id_card_black"], ["gate", "id_card"]:
			await refuse("Der Leser blinkt rot. Hier zählt nur Purpur.")
		["box12", "sea_snail"]:
			await snail_on_lid()
		["box12", _]:
			await refuse("Das gehört nicht in einen Nistkasten.")
		_:
			await super(hid, item)


func use_box12() -> void:
	if not Game.flag("box12_open"):
		await refuse("Darin brütet etwas. Ohne den Vogelwart fasse ich den Kasten nicht an.")
		return
	await go("area_52_nest_box")


## Fehlversuch: Saft außen auf den Deckel; im Sonnenlicht sofort purpurn
func snail_on_lid() -> void:
	if Game.flag("lid_purple"):
		await refuse("Der Deckel ist schon purpurn genug.")
		return
	await Game.main.flush_gesture()
	Game.set_flag("lid_purple")
	await say("Ein paar Tropfen auf den Deckel …")
	refresh()
	await narrate("[Nach ein paar Minuten in der Sonne ist der Deckel tiefpurpurn.]")
	await say("In der Sonne ist der Saft schneller als jeder Dieb. Jetzt sieht ihn jeder, und abfärben tut er auch nicht mehr.")
	await Game.say("feddersen", "Jetzt ist mein Kasten gezeichnet. Passt zum Besitzer.")
