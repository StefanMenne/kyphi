extends Room
## Area 52: Purpurbucht (concept/area_52.md, „Purpurbucht“). Anderthalb Bildschirme, Martin mittelgroß. Holztreppe
## vom Klippenweg, Scherbenhügel (Schalenscherbe), drei Färbebecken, das Übungsfeld aus verglastem Fels mit der
## Zielbake (Ebene beacon_taken), rechts der Gezeitentümpel (Nahansicht area_52_tide_pool).


func _init() -> void:
	asset_dir = "area_52_bay"


func build() -> void:
	tint = Color(1.0, 0.98, 0.95)
	shadow_alpha = 0.7
	hotspot("stairs", "Holztreppe", "none")
	hotspot("mound", "Scherbenhügel")
	hotspot("basins", "Becken im Fels")
	hotspot("circle", "Kreis aus schwarzem Glas")
	hotspot("beacon", "Kasten auf Dreibein")
	hotspot("tide_pool", "Gezeitentümpel", "none")
	set_verbs({"stairs": "go", "tide_pool": "go"})


func refresh() -> void:
	layers["beacon_taken"].visible = beacon_gone()


func beacon_gone() -> bool:
	return Game.flag("took_target_beacon")


func is_active(hid: String) -> bool:
	if hid == "beacon":
		return not beacon_gone()
	return true


func display_name(hs: Dictionary) -> String:
	if hs["id"] == "beacon" and Game.flag("beacon_known"):
		return "Zielbake"
	return hs["name"]


func on_enter(_from: String) -> void:
	if not Game.flag("bay_seen"):
		Game.set_flag("bay_seen")
		await say("Eine Bucht wie aus dem Reiseführer. Bis auf den schwarzen Kreis.")


func look(hid: String) -> void:
	match hid:
		"stairs":
			await say("Die Treppe hinauf zum Klippenweg.")
		"mound":
			await say("Tausende Schalen. Alle von einer Sorte, alle an derselben Stelle aufgeschlagen.")
			await say("Hier hat jemand vor sehr langer Zeit Purpur gemacht.")
		"basins":
			await say("Flache, in den Stein gehauene Wannen. Am Rand dunkel verfärbt.")
		"circle":
			await say("Ein Kreis aus glasigem Fels, zehn Meter breit. Verglast. Dafür braucht man weit über tausend Grad.")
		"beacon":
			Game.set_flag("beacon_known")
			await say("Ein Kasten mit Tragegriff und Antenne auf einem Dreibein. Ein Schild: „Ziel Probe“.")
		"tide_pool":
			await say("Ein Gezeitentümpel. Darin wimmelt es.")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"stairs":
			await go("area_52_cliff_path")
		"tide_pool":
			await go("area_52_tide_pool")
		"mound":
			if Game.has("shell_shard"):
				await say("Eine Scherbe reicht mir.")
			else:
				await take("shell_shard", "Eine Scherbe. Dick, mit Knotenreihen, innen orangerot.")
		"basins":
			await say("Leer. Seit zweitausend Jahren.")
		"circle":
			await say("Glatt und kalt. Ich möchte nicht wissen, wie heiß es hier war.")
		"beacon":
			Game.set_flag("beacon_known")
			if not Game.flag("plan_read"):
				await take("target_beacon", "Sie hat einen Tragegriff. Jemand hat damit gerechnet, dass man sie umstellt. Wozu, weiß ich noch nicht.")
			else:
				await take("target_beacon", "Sie hat einen Tragegriff. Jemand hat damit gerechnet, dass man sie umstellt.")
		_:
			await super(hid)


func use_item(hid: String, item: String) -> void:
	match [hid, item]:
		["circle", "target_beacon"]:
			await Game.main.flush_gesture()
			Game.remove_item("target_beacon")
			Game.set_flag("took_target_beacon", false)
			Game.set_flag("beacon_placed", false)
			refresh()
			await say("Zurück an ihren Platz.")
		["tide_pool", _]:
			await Game.main.change_room("area_52_tide_pool", id)      # ohne go(): ob er etwas tut, entscheidet der Tümpel
			await Game.main.room.use_item("pool", item)
		["basins", "sea_snail"]:
			await say("Für eine Wanne voll Purpur bräuchte ich zehntausend davon.")
		_:
			await super(hid, item)
