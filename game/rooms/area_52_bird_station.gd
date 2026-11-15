extends Room
## Area 52: Vogelwarte (concept/area_52.md, „Vogelwarte“). Anderthalb Bildschirme, Martin normal groß; die Hütte
## bleibt zu. Pfad vom Klippenweg (linker Rand), Eimer, Hütte, Bank mit dem Beobachtungsbuch (Vollbild
## area_52_logbook) und Feddersen, die Wäscheleine in der Sonne (Leinenstreifen: Ebene strip_hanging, Vollbild
## area_52_linen_strip), rechts das Spektiv.

var feddersen: Npc


func _init() -> void:
	asset_dir = "area_52_bird_station"


func build() -> void:
	tint = Color(1.0, 0.98, 0.95)
	shadow_alpha = 0.7
	feddersen = add_npc("feddersen")
	hotspot("path", "Pfad zum Klippenweg", "none")
	hotspot("bucket", "Eimer")
	hotspot("door", "Grüne Tür")
	hotspot("bench", "Bank")
	hotspot("logbook", "Beobachtungsbuch")
	hotspot("line", "Wäscheleine")
	hotspot("scope", "Spektiv")
	hotspot("feddersen", "Vogelwart", "none")
	set_verbs({"path": "go", "feddersen": "talk"})


func refresh() -> void:
	layers["strip_hanging"].visible = false
	var hs = find_hotspot("feddersen")
	hs["area"] = Rect2(feddersen.position, feddersen.texture.get_size())


func display_name(hs: Dictionary) -> String:
	if hs["id"] == "feddersen" and Game.flag("feddersen_met"):
		return "Feddersen"
	return hs["name"]


func on_enter(_from: String) -> void:
	if not Game.flag("bird_station_seen"):
		Game.set_flag("bird_station_seen")
		await say("Eine Hütte, eine Bank, Wäsche in der Sonne. Und ein Mann, der aussieht, als wäre er mit der Insel geliefert worden.")


func look(hid: String) -> void:
	match hid:
		"path":
			await say("Der Pfad zurück zum Klippenweg.")
		"bucket":
			await say("Ein Eimer. Leer. Stinkt nach Knoblauch.")
		"door":
			await say("Die Tür der Hütte. Zu.")
		"bench":
			await say("Feddersens Bank. Daneben liegt sein Buch.")
		"logbook":
			await go("area_52_logbook")
		"line":
			await say("Jedes Stück hat ein F. Auf dem nassen Hemd ist es grün, daneben blau, auf den trockenen purpurn.")
			if not Game.flag("line_hint"):
				Game.set_flag("line_hint")
				await Game.say("feddersen", "Morgens hänge ich nichts raus. Vor zehn färbt die Sonne nicht.")
		"scope":
			await say("Ein Spektiv aus Messing, auf die Kolonie gerichtet.")
		"feddersen":
			await say("Ein alter Mann mit weißem Bart. Seine Fingerspitzen sind purpurn.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"path":
			await go("area_52_cliff_path")
		"feddersen":
			await A52.talk_feddersen()
		"logbook":
			await go("area_52_logbook")
		"scope":
			await Game.main.flush_gesture()
			await narrate("[Im Spektiv: Hunderte Seeschwalben, jede mit einem schwarzen Käppchen. Sie sitzen und warten.]")
		"bucket":
			await refuse("Der riecht mir zu sehr.")
		"door":
			await refuse("Abgeschlossen.")
			await Game.say("feddersen", "Da drin ist nichts für Sie. Nur Vögel. Ausgestopfte.")
		"bench":
			await refuse("Das ist Feddersens Platz.")
		"line":
			await refuse("Fremde Wäsche lasse ich hängen.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["feddersen", _]:
			if not await A52.give_feddersen(item):
				await Game.say("feddersen", "Damit kann ich nichts anfangen.")
		["line", "linen_strip"]:
			await develop_strip()
		["line", "linen_strip_written"]:
			await refuse("Die Schrift ist schon da. Purpurn, und sie bleibt.")
		["bucket", "sea_snail"]:
			await refuse("Den Eimer hat Feddersen schon genug parfümiert.")
		_:
			await super(hid, item)


## Leinenstreifen in die Sonne: die Schrift erscheint (Vollbild area_52_linen_strip)
func develop_strip() -> void:
	await Game.main.flush_gesture()
	layers["strip_hanging"].visible = true
	await say("Eine Klammer dazu. Jetzt arbeitet die Sonne.")
	await go("area_52_linen_strip")
