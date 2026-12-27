extends Room
## Area 52: Saal des Lichts (concept/area_52.md, „Saal des Lichts“, „Die Anhörung“). Ein Bildschirm, symmetrisch,
## Martin mittelgroß. Torbogen mit Treppe links, Bänke, der Lichtstein in der Mitte, das Sprechgitter (die Stimme des
## Kollegiums, Sprecher elder), die Steintafel mit der Saalordnung (Vollbild area_52_hall_rules).
##
## Anhörung (Flag hearing = Schritt 1–9, 0 = keine): Der Saal ist fast dunkel (Zustand dark), ab Schritt 6 fällt
## das Licht der Spiegel herein (Zustand light). Martin legt vor, was verlangt wird, mit Gegenstand auf den Stein;
## ein falscher Gegenstand: „Das gehört nicht hierher.“ Schritt 9 ist die richtige Frage statt einer Anklage.

## Gegenstand, den jeder Schritt verlangt
const NEEDS := {1: "guarantee", 3: "accident_report", 4: "detonator_wire", 7: "linen_strip_written", 8: "logbook_copy"}

var dark: Sprite2D
var light: Sprite2D


func _init() -> void:
	asset_dir = "area_52_hall"


func build() -> void:
	tint = Color(0.82, 0.86, 0.92)
	var states: Dictionary = Game.catalog["scenes"][asset_dir]["states"]
	dark = add_sprite(load("res://assets/" + states["dark"]), Vector2.ZERO)
	light = add_sprite(load("res://assets/" + states["light"]), Vector2.ZERO)
	move_child(dark, 1)
	move_child(light, 2)
	hotspot("arch", "Torbogen", "none")
	hotspot("benches", "Steinbänke")
	hotspot("grille", "Sprechgitter")
	hotspot("tablet", "Steintafel", "none")
	hotspot("stone", "Lichtstein")
	set_verbs({"arch": "go"})


static func step() -> int:
	return int(Game.value("hearing", 0))


func refresh() -> void:
	var s := step()
	dark.visible = s > 0 and s < 6
	light.visible = s >= 6
	tint = Color(0.5, 0.52, 0.6) if dark.visible else (Color(1.0, 1.0, 1.0) if light.visible else Color(0.82, 0.86, 0.92))
	if Game.main.player.room == self:
		Game.main.player.update_scale()


func on_enter(_from: String) -> void:
	if step() == 1 and not Game.flag("hearing_opened"):
		Game.set_flag("hearing_opened")
		Game.main.player.position = find_hotspot("stone")["walk"]
		Game.main.player.face("left", true)
		await narrate("[Der Saal ist voll und fast dunkel. Auf den Bänken: Feddersen, Malin, der Posten, die beiden Anwärter.]")
		await narrate("[Dr. Voss und Martin stehen am Lichtstein, jeder mit der Hand in seiner Mulde.]")
		await ask()
		return
	if not Game.flag("hall_seen"):
		Game.set_flag("hall_seen")
		await say("Eine antike Zisterne. Und in der Mitte ein Stein mit zwei Handabdrücken.")


func look(hid: String) -> void:
	match hid:
		"arch":
			await say("Der Torbogen. Die Treppe führt hinauf zum Klippenweg.")
		"benches":
			if step() > 0:
				await say("Alle Plätze besetzt. Niemand sagt ein Wort.")
			else:
				await say("Steinbänke, zwei Reihen. Leer.")
		"grille":
			await say("Ein rundes Gitter aus Bronze. Dahinter Dunkelheit.")
		"tablet":
			await go("area_52_hall_rules")
		"stone":
			await say("Der Lichtstein. Zwei Mulden für die Hand: eine für den Ankläger, eine für den Angeklagten.")
			if Game.flag("summons_read") and not Game.flag("light_worry") and step() == 0:
				Game.set_flag("light_worry")
				await say("Bei erstem Licht kommt durch das Loch gerade genug, um die eigene Hand zu sehen. Purpur wird da nichts.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"arch":
			if step() > 0:
				await say("Jetzt gehe ich nirgendwohin.")
			else:
				await go("area_52_cliff_path")
		"tablet":
			await go("area_52_hall_rules")
		"stone":
			if step() > 0:
				await ask()
			else:
				await say("Die Hand lege ich erst morgen auf den Stein." if Game.flag("summons_read") else "Lieber nicht.")
		"grille":
			if step() > 0:
				await ask()
			else:
				await say("Hallo? … Niemand.")
		"benches":
			await say("Ich bleibe lieber stehen.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	if step() > 0 and hid in ["stone", "grille"]:
		await present(item)
		return
	if hid == "stone":
		await say("Erst zur Anhörung." if Game.flag("summons_read") else "Lieber nicht.")
		return
	await super(hid, item)


func voice(text: String) -> void:
	await Game.say("elder", text)


func voss(text: String) -> void:
	await Game.say("voss", text)


## Die Frage des aktuellen Schritts (Schritt 9: Martins Wahl)
func ask() -> void:
	match step():
		1:
			await voice("Hat der Novize eine Stimme?")
		3:
			await voss("666 war sechsundzwanzig Monate verschwunden. Und taucht genau dort auf, wo ein Novize stirbt und ein Stollen einstürzt.")
		4:
			await voice("Die Revision spricht von Sprengung. Aus Stollen 7 liegt uns nur ein Ereignis vor.")
		7:
			await voice("Hat 412 selbst etwas dazu gesagt?")
		8:
			await voss("In beiden Nächten ist kein Zug gefahren. Sehen Sie auf die Anzeige.")
		9:
			await final_choice()


## Gegenstand auf den Stein legen
func present(item: String) -> void:
	var s := step()
	if s == 9:
		await voice("Die Beweise liegen auf dem Stein. Jetzt reden Sie, Novize.")
		await final_choice()
		return
	if not NEEDS.has(s) or NEEDS[s] != item:
		await voice("Das gehört nicht hierher.")
		return
	await Game.main.flush_gesture()
	match s:
		1:
			await say("Eine Bürgschaft von Brenner, Betriebsleiter der ABC GmbH. Purpur.")
			await voice("Purpur leiht dem Novizen seine Stimme. Nennen Sie Ihre Nummer.")
			await say("Auf meiner Karte steht 666.")
			await voice("Das ist wahr.")
			Game.set_flag("hearing", 3)
		3:
			await say("Die Unfallanzeige der ABC GmbH. Ich bin als Retter gekommen. Meine Karte ist zum ersten Mal nach dem 21. gefahren.")
			await voss("Wer sagt, dass er gebucht gefahren ist?")
			await voice("Ungebucht fährt nur die Revision.")
			Game.set_flag("hearing", 4)
		4:
			await say("Ein Zünderdraht aus der Firste von Stollen 7. Stufe 0, Los 2291. Gebohrt wird an der Ortsbrust, nicht in der Firste.")
			await voss("Danke, Novize. Das bestätigt die Revision.")
			await narrate("[Voss legt einen Zünder auf den Stein.]")
			await voss("Stufe 0, Los 2291. Heute Nacht in Zimmer 6 sichergestellt.")
			await voss("Und ein Auszug aus dem Sprengstoffbuch: Geholt hat ihn 412. Sein Handlanger.")
			await the_light()
			Game.set_flag("hearing", 7)
		7:
			Game.remove_item("linen_strip_written")
			await say("Ein Streifen Leinen aus der Medaille von 412. Geschrieben mit Schneckensaft.")
			await Game.note(A52.NEST_LINE)
			await voss("V. wie Vogelwart. Bei dem er einen Sommer gewohnt hat.")
			await narrate("[Auf den Bänken dreht man sich nach Feddersen um.]")
			Game.set_flag("hearing", 8)
		8:
			Game.remove_item("logbook_copy")
			await say("Eine Abschrift aus dem Beobachtungsbuch der Vogelwarte. Jeder Zug scheucht die Kolonie auf.")
			await say("Und in beiden Nächten ist sie aufgeflogen. Zweimal in der Nacht zum 9., zweimal um den 21.")
			await Game.say("feddersen", "Ich bestätige das. Vierzig Jahre, jeden Tag mit Uhrzeit.")
			await Game.say("feddersen", "Und Kasten 12 ist heute Nacht verlassen worden. Eine Sturmschwalbe lässt ihr Ei nicht ohne Grund allein.")
			await voss("Vögel als Zeugen.")
			Game.set_flag("hearing", 9)
			await narrate("[Voss' Hand auf dem Stein ist grünlich geworden.]")
			await final_choice()


## Schritt 6: das Licht der Spiegel fällt durch die Öffnung
func the_light() -> void:
	Game.set_flag("hearing", 6)
	# erstes und letztes Bild sind der Saal dunkel und hell mit Martin am Stein: harter Schnitt hin und zurück
	await Game.main.ui.play_video("res://assets/videos/area_52_light.ogv")
	refresh()
	Game.main.ui.fade.color.a = 0.0
	await voice("Wer hat Licht bestellt?")
	await Game.say("malin", "… Das ist meine Bake.")
	await voice("Dann sprechen wir heute bei vollem Licht.")


func final_choice() -> void:
	while true:
		var opts := ["Sie haben 412 getötet.", "V. sind Sie.", "Wo genau wurde der Zünder gefunden?"]
		var c: String = opts[await Game.choose(opts)]
		await say(c)
		if c.begins_with("Wo genau"):
			await win()
			return
		await voice("Das ist eine Anklage, Novize. Regel vier. Wollen Sie sie erheben?")
		await say("… Noch nicht.")


func win() -> void:
	await voss("In Ihrem Zimmer.")
	await say("Nicht in Kasten 12 der Vogelwarte?")
	await voss("Ich bin nie an diesen Kästen gewesen.")
	await narrate("[Ihre Hand auf dem Stein ist blau geworden. Die Bänke werden unruhig.]")
	await say("Der Zünder lag bis heute Nacht in Kasten 12, in einer Dose. Die Dose habe ich eingestrichen.")
	await say("Halten Sie den Zünder ins Licht. … Nichts. Der war sauber. Und jetzt sehen Sie auf Ihre Hand.")
	await Game.main.ui.play_video("res://assets/videos/area_52_hand.ogv")
	Game.main.ui.fade.color.a = 0.0
	await voss("Dieser Gestank …")
	await say("Knoblauch. Der geht weg. Die Farbe nicht.")
	await voice("Purpur lügt nicht. Die Karte, Revisorin.")
	await narrate("[Voss legt ihre Karte auf den Stein. Regel drei.]")
	Game.add_item("purple_card")
	Game.set_flag("hearing_done")
	await say("Purpur.")
	await narrate("[Zwei Posten führen Voss hinaus. An der Treppe bleibt sie stehen.]")
	await voss("Sie glauben, das war meine Idee, Novize? Fragen Sie unten, wer einen Stollen bestellt, der nie ankommen darf.")
	await narrate("[Der Saal leert sich.]")
	await voice("Sie bringen Dinge in Ordnung. Die Antenne. Stollen 7. Jetzt unsere Revision.")
	await voice("Kommen Sie herunter. Hier unten ist etwas, das in Ordnung gebracht werden muss. … Herr Kessler.")
	await say("Die Stimme kenne ich. Von meinem Band.")
	Game.set_flag("hearing", 0)
	refresh()
	await Game.main.ui.fade_out(1.5)
	await Game.main.ui.big_text("Ende von Teil 2", 3.0)
	await Game.main.ui.fade_in(1.0)
