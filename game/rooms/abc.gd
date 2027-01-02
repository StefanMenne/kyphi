class_name Abc
extends RefCounted
## ABC GmbH (concept/abc_gmbh.md): Zustand, den mehrere Räume brauchen, und Kowalke, der erst in der Werkstatt
## und, sobald die Bohrung läuft, am Bohrplatz der Maschinenhalle steht. Alles in Game-Flags:
##
## abc_visits: wie oft Martin mit dem Zug angekommen ist (der Akku lädt, solange er weg ist)
## battery_at: abc_visits beim Einstecken des Akkus (-1: nicht im Ladegerät)
## rig: "stuck" (Meißel sitzt bei 41 m fest), "running"; durch ist sie, sobald Martin die Halle bei laufender
##   Bohrung einmal verlassen hat (rig_seen_at: rooms_entered beim Betreten der Halle mit laufender Bohrung)
## clay_seen: Martin hat den Bohrkern in klarem Wasser quellen sehen (erst dann versteht Kowalke den Becher)
## accident_known: Kowalke hat vom Einsturz erzählt (siehe knows_accident)
## need_hose: Brenner hat am Grubentelefon gesagt, was unten fehlt
## supply_down, slip_in_capsule, slip_signed: Versorgungskapsel und Materialschein
## tape_wanted: Martin wollte das Gewebeband, als Kowalke nicht in der Werkstatt war (dann kann er ihn am Bohrplatz fragen)
## tape_rule, tape_allowed: Kowalke hat „Eine volle Rolle gibt es nur gegen eine leere“ gesagt; er hat die leere, Martin darf die volle nehmen
## pencils_in_cup: Siebert hat den Becher, Martin die leere Rolle
## ring_passed: Martin hat sich durch den Lehrring gezwängt
## lift_level, cribbed: Stufen gehoben und unterbaut (Kammer), mirko_free, rescued
## brenner_thanked, report_ordered, board_zero: nach der Rettung in Brenners Büro

const DEPTH_TOTAL := 58


static func rig() -> String:
	return Game.value("rig", "stuck")


static func rig_through() -> bool:
	var seen = Game.value("rig_seen_at", -1)
	return rig() == "running" and int(seen) >= 0 and int(Game.value("rooms_entered", 0)) > int(seen)


static func kowalke_in_hall() -> bool:
	return rig() != "stuck"


static func battery_state() -> String:
	var at := int(Game.value("battery_at", -1))
	if at < 0:
		return ""
	return "ready" if int(Game.value("abc_visits", 0)) > at else "charging"


static func rescued() -> bool:
	return Game.flag("rescued")


## Martin weiß vom Einsturz und den beiden Verschütteten: von Kowalke, von Brenner am Grubentelefon oder weil er sie gerettet hat
static func knows_accident() -> bool:
	return Game.flag("accident_known") or Game.flag("need_hose") or rescued()


static func kowalke(text: String) -> void:
	await Game.say("kowalke", text)


static func martin(text: String) -> void:
	await Game.say("martin", text)


## Gespräch mit Kowalke (Werkstatt oder Bohrplatz)
static func talk_kowalke() -> void:
	if not Game.flag("kowalke_met"):
		Game.set_flag("kowalke_met")
		await martin("Guten Tag. Martin Kessler.")
		await kowalke("Ich bin Kowalke, der Werkmeister. Falls Sie von der Zentrale kommen: Wir tun hier, was wir können.")
		await martin("Ich bin nicht von der Zentrale.")
		await kowalke("Dann sind Sie mir doppelt willkommen.")
	while true:
		var opts := ["Was ist hier passiert?"]
		if not rescued() and rig() == "stuck":
			opts.append("Warum steht die Bohrung?")
		if Game.flag("sacks_seen") and rig() == "stuck":
			opts.append("Was ist mit dem Spülungszusatz?")
		if Game.flag("need_hose") and not Game.has("hydraulic_hose") and not Game.flag("hose_fetched"):
			opts.append("Ich brauche einen Hydraulikschlauch.")
		if Game.flag("need_hose") and not Game.flag("hfc_explained"):
			opts.append("Haben Sie Hydraulikflüssigkeit?")
		if Game.flag("bomb_known") and not rig_through():
			opts.append("Was ist das für eine Kapsel in der Halle?")
		if rig_through() and not rescued():
			opts.append("Wie komme ich da runter?")
		if not Game.flag("battery_hint") and Game.has("drill_battery"):
			opts.append("Kann ich hier einen Akku laden?")
		if Game.flag("tape_wanted") and not Game.flag("tape_rule") and not Game.flag("tape_allowed"):
			opts.append("Kann ich das Gewebeband von der Werkbank haben?")
		opts.append_array(["Wofür steht eigentlich ABC?", "Bis später."])
		var c: String = opts[await Game.choose(opts)]
		await martin(c)
		if c == "Bis später.":
			return
		match c:
			"Was ist hier passiert?":
				if rescued():
					await kowalke("Sie haben die beiden rausgeholt. Das ist passiert. Den Rest schreibt Siebert auf.")
				else:
					Game.set_flag("accident_known")
					await kowalke("Vor elf Tagen ist Stollen 7 eingebrochen. Brenner, unser Betriebsleiter, ist hineingegangen, um Mirko herauszuholen.")
					await kowalke("Dann kam der zweite Bruch. Jetzt sitzen beide unten, 58 Meter unter der Halle.")
					await kowalke("Wir versorgen sie durch ein Rohr, so dick wie ein Arm. Offiziell ist das übrigens kein Unfall, sondern ein Ereignis.")
			"Warum steht die Bohrung?":
				await kowalke("Bei 41 Metern sitzt der Meißel fest. Je mehr wir spülen, desto fester sitzt er. Es ist, als ob der Berg zuwächst.")
			"Was ist mit dem Spülungszusatz?":
				await kowalke("Der ist uns ausgegangen. Die nächste Lieferung kommt in KW 47.")
				await martin("Und welche Woche haben wir?")
				await kowalke("Fragen Sie nicht.")
			"Ich brauche einen Hydraulikschlauch.":
				await kowalke("Der liegt im Lager hinter dem Gitter, aber ich gebe ihn nur gegen einen Materialschein heraus. Den stellt Siebert aus, und der Betriebsleiter muss ihn unterschreiben.")
				await martin("Der Betriebsleiter sitzt 58 Meter tiefer.")
				await kowalke("Vorschrift ist Vorschrift. Ich habe die nicht gemacht.")
			"Haben Sie Hydraulikflüssigkeit?":
				Game.set_flag("hfc_explained")
				await kowalke("Unten fährt alles mit HFC. Das Fass im Lager ist leer, und die nächste Lieferung kommt in KW 47.")
				await kowalke("HFC ist Wasser mit Glykol. Öl darf nicht runter, das brennt.")
			"Was ist das für eine Kapsel in der Halle?":
				await kowalke("Das ist eine Dahlbusch-Bombe. Damit haben sie 1963 in Lengede die Kumpel herausgeholt. Unsere ist schon fertig.")
				await kowalke("Jetzt fehlt uns nur noch das Loch.")
			"Wie komme ich da runter?":
				await kowalke("Sie fahren mit der Bombe hinunter. Das geht aber nur, wenn Sie durch den Lehrring passen. Der misst 38,5 Zentimeter.")
				await kowalke("Ich passe da nicht durch. Ich habe es zweimal probiert.")
			"Kann ich hier einen Akku laden?":
				await charger_hint()
				await martin("Und wenn jemand den Akku mitnimmt?")
				await kowalke("Hier kommt nichts weg. Dafür müsste man ja einen Schein ausfüllen.")
			"Kann ich das Gewebeband von der Werkbank haben?":
				await tape_rule()
			"Wofür steht eigentlich ABC?":
				var n := int(Game.value("abc_asked_kowalke", 0))
				Game.set_flag("abc_asked_kowalke", n + 1)
				var answers := ["Arbeit, Bau und … irgendwas mit C. Da müssen Sie Siebert fragen, der hat die Urkunde.",
					"Ausbau, Bohren, Ce… Cement? Nein. Das hieß schon so, als ich anfing.",
					"Wenn Sie es rauskriegen, sagen Sie es mir."]
				await kowalke(answers[mini(n, answers.size() - 1)])


## Der Akku ist erst voll, wenn Martin die ABC GmbH einmal verlassen hat (battery_state): Kowalke schickt ihn weg
static func charger_hint() -> void:
	Game.set_flag("battery_hint")
	await kowalke("Klar, nehmen Sie ruhig das Ladegerät in der Werkstatt, es steht im Regal.")
	await kowalke("Das Ding ist aber so alt wie ich und braucht ewig. Erledigen Sie in der Zwischenzeit lieber etwas anderes, am besten woanders.")


static func tape_rule() -> void:
	Game.set_flag("tape_rule")
	await kowalke("Moment! Eine volle Rolle gibt es nur gegen eine leere. Sonst stimmt der Bestand nicht.")


## Gegenstand an Kowalke geben; true, wenn er etwas damit anfängt. Der Raum zeigt, wie er den Schlauch holt
## (room.fetch_hose) und mit dem Salz zur Bohrung geht (room.start_rig, nur Werkstatt: in der Halle läuft sie schon).
static func give_kowalke(item: String, room: Room) -> bool:
	match item:
		"runner_broken":
			await Game.main.flush_gesture()
			await kowalke("Das ist ja ein Steigschutzläufer. Zeigen Sie mal her.")
			await kowalke("Die Feder ist angesägt. Den habe ich vor sechs Wochen geprüft, da war sie heil.")
			await martin("Angesägt? Der Mann, der damit gestürzt ist, war ein Novize.")
			await kowalke("Dann hat ihn jemand nicht leiden können. Hier haben Sie einen neuen. Den alten behalte ich, sonst stimmt der Bestand nicht.")
			Game.main.sounds.take()
			Game.swap_item("runner_broken", "runner")
			Game.set_flag("runner_sawn")
			return true
		"tape_core":
			await Game.main.flush_gesture()
			Game.remove_item("tape_core")
			Game.set_flag("tape_allowed")
			await martin("Eine leere Rolle. Ich hätte gern eine volle.")
			await kowalke("Na also. Nehmen Sie sich die volle.")
			return true
		"material_slip":
			await kowalke("Da fehlt die Unterschrift vom Betriebsleiter. Ohne die rühre ich das Gitter nicht an.")
			return true
		"material_slip_signed":
			await Game.main.flush_gesture()
			await kowalke("Er hat tatsächlich unterschrieben, wenn auch mit links. Warten Sie, ich hole den Schlauch.")
			Game.remove_item("material_slip_signed")
			await room.call("fetch_hose")
			Game.main.sounds.take()
			Game.add_item("hydraulic_hose")
			await kowalke("Das ist ein Sechzehner, zwei Meter lang, mit Steckkupplungen. Den können Sie ohne Werkzeug einbauen. Für Brenner nehmen wir das Beste, was wir haben.")
			return true
		"cup_lump":
			if rig() != "stuck":
				await kowalke("Die Bohrung läuft doch schon.")
				return true
			if not Game.flag("clay_seen"):
				await kowalke("Das ist ein Stein in Salzwasser. Was soll ich damit?")
				await martin("Ich weiß selbst noch nicht genau, worauf ich hinauswill.")
				return true
			await Game.main.flush_gesture()
			Game.remove_item("cup_lump")
			await martin("Ihr Bohrkern. In klarem Wasser quillt er zu Brei. In Salzwasser bleibt er hart.")
			await martin("Sie spülen Ihre Bohrung mit Wasser. Da unten quillt der Ton und hält den Meißel fest.")
			await kowalke("Deshalb gehört das Kaliumchlorid in die Spülung. Und ausgerechnet das ist uns ausgegangen …")
			await kowalke("Aber Salz ist Salz. Streusalz haben wir palettenweise!")
			await kowalke("Ich gehe an die Anlage. Wenn Sie mich brauchen, finden Sie mich am Bohrplatz.")
			await room.call("start_rig")
			await Game.say("", "[Kowalke kippt zwei Sack Streusalz in den Spültank. In der Halle springt die Bohranlage an.]")
			return true
		"cup_clay":
			if rig() != "stuck":
				await kowalke("Das ist Tonbrei. Genau das Zeug hatten wir unten im Loch.")
				return true
			await kowalke("Genau das Zeug haben wir unten im Loch. Mit dem Spülungszusatz ist das nie passiert.")
			await martin("Was ist da drin?")
			await kowalke("Da ist Kaliumchlorid drin, irgendein Salz. Das ist uns aber leider ausgegangen.")
			return true
		"cup_water", "cup_salt_water", "cup":
			await kowalke("Danke, ich habe Kaffee.")
			return true
		"core_lump":
			await kowalke("Das ist das Zeug, das am Meißel hängt. Es klebt wie Kleister, sobald es nass wird.")
			return true
		"glycol_canister":
			Game.set_flag("hfc_explained")
			await kowalke("Glykol! Das ist schon die halbe HFC. Die andere Hälfte ist Wasser.")
			return true
		"drill_battery":
			await charger_hint()
			return true
		"hydraulic_hose":
			await kowalke("Den brauchen die beiden unten, nicht ich.")
			return true
		"detonator_wire":
			await kowalke("Das ist ein Zünderdraht. Aber Stufe 0? Die verwenden wir hier gar nicht. Sehen Sie im Sprengstoffbuch nach, da steht jeder Zünder drin.")
			return true
	return false


## Lehrring benutzen: Martin passt hindurch (nur, wenn die Bohrung durch ist)
static func use_ring() -> void:
	if not rig_through():
		await Game.main.room.say("Der Lehrring. Erst wenn das Loch fertig ist, muss ich wissen, ob ich hindurchpasse.")
		return
	await Game.main.flush_gesture()
	Game.set_flag("ring_passed")
	await Game.main.room.call("through_ring", "[Martin zwängt sich durch den Ring. Schultern schräg, Arme voraus.]")
	await martin("Passt. Knapp, aber es passt.")
	await kowalke("Dann sind Sie unser Mann. Ich komme da nicht mal mit einem Arm durch.")
