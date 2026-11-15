extends Room
## ABC GmbH: Kammer in Stollen 7 (concept/abc_gmbh.md, „Kammer in Stollen 7“), 58 m unter der Halle. Links der
## erste Bruch und die Dahlbusch-Bombe am Seil, Tropfstelle mit Eimer, Brenner auf seiner Kiste, Versorgungsrohr
## mit Grubentelefon, Kanthölzer, Zünderdrähte in der Firste, der gelbe Bohrwagen mit Wartungsklappe (Nahansicht
## abc_rig_panel) und Handpumpe, rechts der zweite Bruch mit dem Stahlträger auf dem Bohrarm, darunter Mirko.
##
## Heben: Jeder Hub der Handpumpe dreht Bohrarm (boom) und Träger (beam) eine Stufe weiter um ihre Gelenke
## (lift_level); unterbaut wird mit je einem Kantholz (cribbed). Zweimal heben ohne zu unterbauen lässt Martin
## nicht zu. Nach der dritten Stufe und dem dritten Kantholz zieht Brenner Mirko heraus (mirko_free).

## Gelenke im Bild und Drehung je Stufe (Grad; negativ = gegen den Uhrzeigersinn, Spitze nach oben)
const BOOM_PIVOT := Vector2(1452, 512)
const BEAM_PIVOT := Vector2(1890, 600)
const BOOM_STEP := -1.5
const BEAM_STEP := 5.4
const STEPS := 3
## Mirko nach der Befreiung: vor der Decke beim Lager
const MIRKO_FREE_POS := Vector2(960, 590)

var brenner: Npc
var mirko: Npc
var _rest := {}


func _init() -> void:
	asset_dir = "abc_chamber"


func build() -> void:
	tint = Color(0.88, 0.86, 0.8)
	shadow_alpha = 0.45
	brenner = add_npc("brenner")
	mirko = add_npc("mirko")
	# Reihenfolge: Platte, Mirko, Träger, Bohrarm (Mirkos Bein liegt unter dem Träger)
	for lid in ["plate", "beam", "boom"]:
		layers[lid].visible = true
		_rest[lid] = layers[lid].position
	move_child(mirko, layers["plate"].get_index())
	hotspot("rubble_left", "Bruch")
	hotspot("bomb", "Dahlbusch-Bombe")
	hotspot("drip", "Tropfstelle")
	hotspot("bucket", "Eimer")
	hotspot("pipe", "Versorgungsrohr")
	hotspot("phone", "Grubentelefon")
	hotspot("brenner", "Brenner", "none")
	hotspot("timbers", "Kanthölzer")
	hotspot("wires", "Drähte in der Firste")
	hotspot("rig_panel", "Wartungsklappe")
	hotspot("pump", "Handpumpe")
	hotspot("mirko", "Mirko", "none")
	hotspot("boom", "Bohrarm")
	hotspot("beam", "Stahlträger")
	hotspot("rubble_right", "Bruch")
	set_verbs({"brenner": "talk", "mirko": "talk", "bucket": "take", "timbers": "take", "bomb": "go",
		"rig_panel": "go"})


func level() -> int:
	return int(Game.value("lift_level", 0))


func cribbed() -> int:
	return int(Game.value("cribbed", 0))


func refresh() -> void:
	var n := int(Game.value("timbers_taken", 0))
	layers["timbers_2"].visible = n == 1
	layers["timbers_1"].visible = n == 2
	layers["timbers_0"].visible = n >= 3
	layers["bucket_taken"].visible = Game.flag("took_bucket_water")
	layers["wire_taken"].visible = Game.flag("took_detonator_wire")
	_pose(level())
	var present := not Abc.rescued()
	brenner.visible = present
	mirko.visible = present
	if Game.flag("mirko_free"):
		mirko.position = MIRKO_FREE_POS
	for who in ["brenner", "mirko"]:
		var hs = find_hotspot(who)
		hs["area"] = Rect2(npcs[who].position, npcs[who].texture.get_size())


## Bohrarm und Träger in Stufe k (auch Zwischenwerte beim Anheben)
func _pose(k: float) -> void:
	_rotate("boom", BOOM_PIVOT, deg_to_rad(BOOM_STEP * k))
	_rotate("beam", BEAM_PIVOT, deg_to_rad(BEAM_STEP * k))


func _rotate(lid: String, pivot: Vector2, a: float) -> void:
	var s: Sprite2D = layers[lid]
	s.rotation = a
	s.position = pivot + (_rest[lid] - pivot).rotated(a)


func is_active(hid: String) -> bool:
	match hid:
		"brenner":
			return brenner.visible
		"mirko":
			return mirko.visible
		"bucket":
			return not Game.flag("took_bucket_water")
	return true


func on_enter(from: String) -> void:
	if from == "abc_machine_hall" and not Game.flag("chamber_seen"):
		Game.set_flag("chamber_seen")
		await narrate("[Nach endlosen Minuten öffnet sich der Fels. Martin hängt in einer Kammer, die nach Staub und Diesel riecht.]")
		await Game.say("brenner", "Mensch. Da ist einer. Mirko, da ist wirklich einer!")
		await Game.say("mirko", "Hat er Bier dabei?")
		await say("Einen Schlauch. Und Glykol.")
		await Game.say("brenner", "Das ist besser als Bier. Fast.")


func look(hid: String) -> void:
	match hid:
		"rubble_left", "rubble_right":
			await say("Der Bruch. Tonnen von Gestein. Dahinter geht Stollen 7 weiter, irgendwohin.")
		"bomb":
			await say("Die Dahlbusch-Bombe. Mein Rückweg.")
		"drip":
			await say("Von der Firste tropft Wasser. Seit elf Tagen, schätze ich.")
		"bucket":
			await say("Ein Eimer unter der Tropfstelle, halb voll mit klarem Wasser.")
		"pipe":
			await say("Das Rohr der Versorgungsbohrung. Darüber kommen Wasser und Brote. Und Materialscheine.")
		"phone":
			await say("Das Grubentelefon. Am anderen Ende sitzt Kowalke.")
		"timbers":
			match 3 - int(Game.value("timbers_taken", 0)):
				3:
					await say("Kanthölzer, drei Stück. Zum Unterbauen.")
				2:
					await say("Noch zwei Kanthölzer.")
				1:
					await say("Das letzte Kantholz.")
				_:
					await say("Alle Kanthölzer sind verbaut.")
		"wires":
			Game.set_flag("wires_seen")
			await say("Dünne Drähte, gelb und rot, aus kurzen Bohrlöchern in der Firste. Jeder mit einem kleinen Stufenschild.")
			await say("Zünderdrähte. Über dem Bruch.")
		"rig_panel":
			await say("Die Wartungsklappe des Bohrwagens. Sie steht offen.")
		"pump":
			await say("Die Handpumpe der Hydraulik. Für den Notbetrieb, mit langem Hebel.")
		"boom":
			await say("Der Bohrarm. Darauf liegt der Stahlträger.")
		"beam":
			if Game.flag("mirko_free"):
				await say("Der Träger liegt jetzt auf drei Kanthölzern. Darunter ist niemand mehr.")
			else:
				await say("Ein Stahlträger aus dem Ausbau. Ein Ende im Bruch, das andere auf dem Bohrarm. Darunter Mirkos Bein.")
				if level() > cribbed():
					await say("Ein Stück gehoben. Jetzt muss Holz drunter.")
				elif level() > 0:
					await say("Gehoben und unterbaut. Es geht voran.")
		"brenner":
			await say("Brenner, der Betriebsleiter. Den rechten Arm in der Schlinge. Er sieht aus, als hätte er elf Tage nicht geschlafen.")
		"mirko":
			if Game.flag("mirko_free"):
				await say("Mirko. Frei, aber das Bein ist hin.")
			else:
				await say("Mirko, der Hauer. Sein Unterschenkel steckt unter dem Träger.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"bomb":
			await ride_up()
		"bucket":
			await take("bucket_water", "Tropfwasser. Klar und kalt.")
		"timbers":
			await take_timber()
		"rig_panel":
			await go("abc_rig_panel")
		"pump":
			await pump()
		"wires":
			await take_wire()
		"brenner":
			await talk_brenner()
		"mirko":
			await talk_mirko()
		"phone":
			await Game.main.flush_gesture()
			await say("Kowalke? Ich bin unten. Beide leben.")
			await Game.say("kowalke", "Gott sei Dank. Rufen Sie, wenn ich ziehen soll.")
		"beam", "boom":
			await refuse("Mit bloßen Händen? Der wiegt eine halbe Tonne.")
		"drip", "pipe", "rubble_left", "rubble_right":
			await refuse("Das bringt mir nichts.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["beam", "timber"]:
			await crib()
		["rig_panel", _]:
			await go("abc_rig_panel")
			await Game.main.room.use_item("panel", item)
		["drip", "bucket_water"]:
			await refuse("Der ist voll genug.")
		["brenner", "hydraulic_hose"]:
			await Game.say("brenner", "Mit einem Arm kriege ich die Kupplungen nicht zusammen. Die Klappe ist am Bohrwagen. Machen Sie das.")
		["brenner", "glycol_canister"]:
			await Game.say("brenner", "Glykol. Gut. HFC ist zur Hälfte Wasser, das wissen Sie?")
		["brenner", "detonator_wire"]:
			await Game.say("brenner", "Stufe 0. Momentzünder. Bei uns benutzt die keiner.")
		["brenner", "timber"], ["mirko", "timber"]:
			await refuse("Das Holz gehört unter den Träger.")
		["mirko", "bucket_water"]:
			await Game.say("mirko", "Danke. Aber Wasser hatten wir elf Tage lang. Mach lieber den Bohrwagen damit satt.")
		_:
			await super(hid, item)


func take_timber() -> void:
	var n := int(Game.value("timbers_taken", 0))
	if n >= 3:
		await refuse("Es sind keine mehr da.")
		return
	if Game.has("timber"):
		await refuse("Eins nach dem anderen. Erst baue ich das hier ein.")
		return
	Game.set_flag("timbers_taken", n + 1)
	await take("timber", "Ein Kantholz.")


func take_wire() -> void:
	if Game.flag("took_detonator_wire"):
		await refuse("Einen habe ich. Die anderen lasse ich hängen.")
		return
	Game.set_flag("wires_seen")
	await take("detonator_wire")
	await say("Ein Zünderdraht mit Stufenschild. „0“.")
	await Game.say("brenner", "In der Firste hat keiner was zu bohren. Wer hat da gebohrt?")
	await say("Das wüsste ich auch gern.")


func pump() -> void:
	if not Game.flag("hose_replaced"):
		await refuse("Mit dem gerissenen Schlauch? Dann pumpe ich alles auf die Sohle.")
		return
	if not Game.flag("tank_full"):
		await refuse("Die Pumpe zieht Luft. Der Tank ist nicht voll.")
		return
	if Game.flag("mirko_free"):
		await refuse("Mirko ist frei. Das Heben ist vorbei.")
		return
	if level() > cribbed():
		await refuse("Wenn der Schlauch noch einmal reißt, liegt alles wieder auf seinem Bein. Erst unterbauen.")
		return
	if level() >= STEPS:
		await refuse("Höher geht der Arm nicht.")
		return
	await Game.main.flush_gesture()
	await narrate("[Martin pumpt. Der Bohrarm ächzt und hebt sich, und mit ihm der Träger.]")
	var from := level()
	Game.set_flag("lift_level", from + 1)
	if Game.fast:
		_pose(from + 1)
	else:
		var t := create_tween()
		t.tween_method(_pose, float(from), float(from + 1), 1.2).set_trans(Tween.TRANS_SINE)
		await t.finished
	if from == 0:
		await Game.say("mirko", "Aah! Er bewegt sich!")
		await Game.say("brenner", "Einen Zoll heben, einen Zoll unterbauen. Holz drunter, schnell!")
	else:
		await say("Noch ein Stück. Jetzt wieder Holz drunter.")


func crib() -> void:
	if Game.flag("mirko_free"):
		await refuse("Der liegt sicher.")
		return
	if level() <= cribbed():
		await refuse("Da ist kein Platz. Erst muss der Träger ein Stück hoch.")
		return
	await Game.main.flush_gesture()
	Game.remove_item("timber")
	Game.set_flag("cribbed", cribbed() + 1)
	if cribbed() < STEPS:
		await narrate("[Martin schiebt das Kantholz neben Mirkos Bein unter den Träger.]")
		await say("Unterbaut. Hält.")
		return
	await narrate("[Das dritte Kantholz. Zwischen Träger und Sohle ist jetzt eine Handbreit Luft.]")
	await Game.say("brenner", "Jetzt! Mirko, auf drei. Eins, zwei …")
	await Game.say("mirko", "Drei! Aaah!")
	await narrate("[Brenner packt Mirko mit dem gesunden Arm unter der Schulter und zieht ihn unter dem Träger hervor.]")
	Game.set_flag("mirko_free")
	refresh()
	await Game.say("mirko", "Draußen. Ich bin draußen! Chef, ich bin draußen!")
	await Game.say("brenner", "Ja. Ja, das bist du.")
	await Game.say("brenner", "Kessler. Ich weiß nicht, wer Sie sind. Aber jetzt fahren wir hier raus. Mirko zuerst.")


func ride_up() -> void:
	if not Game.flag("mirko_free"):
		await refuse("Ohne Mirko fahre ich nicht.")
		return
	if Abc.rescued():
		await go("abc_machine_hall")
		return
	if not Game.flag("took_detonator_wire") and not Game.flag("wire_reminder"):
		Game.set_flag("wire_reminder")
		await say("Moment. Die Drähte in der Firste. Einen nehme ich mit, bevor hier wieder jemand aufräumt.")
		return
	await Game.main.flush_gesture()
	await narrate("[Erst fährt Mirko aus, dann Martin. Brenner kommt zuletzt, wie es sich für den Betriebsleiter gehört.]")
	Game.set_flag("rescued")
	await go("abc_machine_hall")


func talk_brenner() -> void:
	while true:
		var opts := ["Was ist passiert?", "Können Sie den Schlauch tauschen?"]
		if Game.flag("wires_seen"):
			opts.append("Was sind das für Drähte in der Firste?")
		opts.append_array(["Wofür steht eigentlich ABC?", "Gleich geht es weiter."])
		var c: String = opts[await Game.choose(opts)]
		await say(c)
		match c:
			"Gleich geht es weiter.":
				return
			"Was ist passiert?":
				await Game.say("brenner", "Erster Bruch, Mirko dahinter. Ich bin rein, ihn holen. Dann kam der zweite Bruch, genau über uns.")
				await Game.say("brenner", "Der Träger hat Mirko erwischt. Ich wollte ihn mit dem Bohrarm anheben, da ist der Schlauch geplatzt.")
				await Game.say("brenner", "Zwei Brüche in einer Woche. In dreißig Jahren habe ich so etwas nicht gesehen.")
			"Können Sie den Schlauch tauschen?":
				await Game.say("brenner", "Mit einem Arm? Die Kupplungen gehen schwer. Machen Sie das, Sie haben zwei.")
			"Was sind das für Drähte in der Firste?":
				await Game.say("brenner", "Zünderdrähte. Die gehören da nicht hin. Gesprengt wird an der Ortsbrust, nicht in der Firste.")
				await Game.say("brenner", "Das war kein Bruch, Kessler. Das hat jemand gemacht.")
			"Wofür steht eigentlich ABC?":
				await Game.say("brenner", "Das weiß nicht mal Siebert. Und Siebert weiß alles.")


func talk_mirko() -> void:
	if Game.flag("mirko_free"):
		await Game.say("mirko", "Ich geb dir ein Bier aus. Wenn es hier unten je wieder Bier gibt.")
		return
	var c := await Game.choose(["Wie geht es dem Bein?", "Halten Sie durch.", "Wofür steht eigentlich ABC?"])
	match c:
		0:
			await say("Wie geht es dem Bein?")
			await Game.say("mirko", "Spüre ich nicht mehr. Ist das gut?")
			await Game.say("brenner", "Ja, Mirko. Das ist gut.")
		1:
			await say("Halten Sie durch.")
			await Game.say("mirko", "Wohin sollte ich auch gehen?")
		2:
			await say("Wofür steht eigentlich ABC?")
			await Game.say("mirko", "Ausbau, Bohren, Chaos. Sagt Kowalke immer.")
