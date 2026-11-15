extends Room
## ABC GmbH: Werkstor (concept/abc_gmbh.md, „Werkstor (Bahnhof)“). Zwei Bildschirme, Martin klein. Links der Zug in
## der Vakuumröhre, dann das Sprengstofflager (Stahltür, Ausgabeluke, Sprengstoffbuch an der Kette), rechts die
## Klinkerfassade mit Stechuhr, Kartenregalen, Sprengplan, den Türen zu Werkstatt und Lohnbüro, der Tafel
## „Unfallfrei“ und dem Werkstor zur Maschinenhalle. Nahansichten: Tafel, Sprengplan, Sprengstoffbuch.


func _init() -> void:
	asset_dir = "abc_station"


func build() -> void:
	tint = Color(0.95, 0.92, 0.86)
	hotspot("tube", "Vakuumröhre")
	hotspot("train_door", "Offene Zugtür", "none")
	hotspot("bunker_door", "Stahltür mit Warnraute")
	hotspot("hatch", "Ausgabeluke")
	hotspot("ledger", "Sprengstoffbuch")
	hotspot("time_clock", "Stechuhr")
	hotspot("card_racks", "Kartenregale")
	hotspot("blast_plan", "Aushang „Sprengplan Stollen 7“")
	hotspot("workshop_door", "Tür zur Werkstatt", "none")
	hotspot("payroll_door", "Tür zum Lohnbüro", "none")
	hotspot("board", "Tafel „Unfallfrei“")
	hotspot("gate", "Werkstor", "none")
	set_verbs({"train_door": "go", "workshop_door": "go", "payroll_door": "go", "gate": "go"})


func refresh() -> void:
	layers["board_zero"].visible = Game.flag("board_zero")


func on_enter(from: String) -> void:
	if from == "train_cabin":
		Game.set_flag("abc_visits", int(Game.value("abc_visits", 0)) + 1)
	if not Game.flag("abc_seen"):
		Game.set_flag("abc_seen")
		await say("„ABC GmbH“. Eine Firma, mitten im Berg. Mit Stechuhr.")


func look(hid: String) -> void:
	match hid:
		"tube":
			await say("Die Vakuumröhre. Auch hier dieselbe Bauart.")
		"train_door":
			await say("Der Zug wartet.")
		"bunker_door":
			await say("Ein Sprengstofflager. Stahltür, Warnraute, zwei Schlösser.")
		"hatch":
			await say("Die Ausgabeluke. Zu. Hier wird Sprengstoff gegen Unterschrift ausgegeben.")
		"ledger":
			await say("Das Sprengstoffbuch, an einer Kette. Damit es niemand mitnimmt. Oder umschreibt.")
		"time_clock":
			await say("Eine Stechuhr. Die Karten von Brenner und Mirko sind bis heute gestempelt.")
			if not Abc.rescued():
				await say("Jemand stempelt für die beiden. Seit elf Tagen.")
		"card_racks":
			await say("Stempelkarten, säuberlich nach Nummern.")
		"blast_plan":
			await go("abc_blast_plan")
		"workshop_door":
			await say("„Werkstatt“.")
		"payroll_door":
			await say("„Lohnbüro“.")
		"board":
			await go("abc_safety_board")
		"gate":
			await say("Das Werkstor. Doppelt so hoch wie eine Tür, mit einer Schlupftür. Dahinter dröhnt es.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"train_door":
			Game.set_flag("station", "abc")
			await Game.main.flush_gesture()
			await go("train_cabin")
		"tube":
			await refuse("Einsteigen geht nur durch die Tür.")
		"bunker_door":
			await refuse("Abgeschlossen. Zum Glück.")
		"hatch":
			await refuse("Die Luke ist zu. Da sitzt heute niemand.")
		"ledger":
			await go("abc_ledger")
		"blast_plan":
			await go("abc_blast_plan")
		"board":
			await go("abc_safety_board")
		"time_clock":
			await refuse("Ich arbeite hier nicht. Noch nicht.")
		"card_racks":
			await refuse("Fremde Stempelkarten fasse ich nicht an.")
		"workshop_door":
			await go("abc_workshop")
		"payroll_door":
			await go("abc_payroll_office")
		"gate":
			await go("abc_machine_hall")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["ledger", "detonator_wire"]:
			await go("abc_ledger")
			await Game.main.room.check_wire()
		["time_clock", _]:
			await refuse("Die Stechuhr nimmt nur Stempelkarten.")
		_:
			await super(hid, item)
