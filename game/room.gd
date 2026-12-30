class_name Room
extends Node2D
## Spiellogik eines Schauplatzes: Hotspots, Ansehen, Benutzen, Sprechen. Alles Räumliche (Modell, Kamera, Laufen, Nehmen,
## Türen) steht in Room3D; die Räume in game/rooms/ erweitern Room3D.

const LOOK_FAIL := ["Nichts Besonderes.", "Sieht aus wie immer."]
const USE_FAIL := ["Das bringt mir nichts.", "Lieber nicht.", "Nein."]
const ITEM_FAIL := ["Das passt nicht zusammen.", "Damit komme ich nicht weiter.", "Nein."]

var id := ""
var hotspots: Array = []
## Figuren dieses Raums (Room3D.add_npc3d): Sprecher -> Npc3D
var npcs := {}


## Hotspots, Laufbereich und Eingänge festlegen.
func build() -> void:
	pass


## Dinge nach dem Spielzustand zeigen oder verbergen.
func refresh() -> void:
	pass


func on_enter(_from: String) -> void:
	pass


## gesture: Geste beim Benutzen; "auto" (nach der Höhe der Hotspot-Mitte über den Füßen: "low" am Boden, "hip" bis
## Brusthöhe, "high" darüber), fest "low"/"hip"/"high", "heavy" (Last mit beiden Händen vom Boden) oder "none" (ohne Gegenstand keine Geste, z. B. Personen und
## offene Durchgänge)
func hotspot(hid: String, name: String, gesture := "auto") -> void:
	hotspots.append({"id": hid, "name": name, "walk": Vector3.ZERO, "gesture": gesture, "verb": "use"})


## Verb im Aktionsmenü statt "use": hid -> "talk" oder "take" (nur Icon und Text, die Aktion bleibt use());
## "go" (Türen, Durchgänge) öffnet kein Menü, ein Klick geht direkt.
func set_verbs(verbs: Dictionary) -> void:
	for hid in verbs:
		find_hotspot(hid)["verb"] = verbs[hid]


func is_active(_hid: String) -> bool:
	return true


func display_name(hs: Dictionary) -> String:
	return hs["name"]


func find_hotspot(hid: String) -> Variant:
	for hs in hotspots:
		if hs["id"] == hid:
			return hs
	return null


## Bildschirmpunkt für Untertitel einer Figur dieses Raums, sonst null.
func speaker_anchor(speaker: String):
	return npcs[speaker].speech_anchor() if npcs.has(speaker) else null


func set_talking(speaker: String, on: bool) -> void:
	if npcs.has(speaker):
		npcs[speaker].talking = on


# Interaktionen; die Räume überschreiben sie mit match und rufen für den Rest super() auf.

func look(_hid: String) -> void:
	await say(LOOK_FAIL.pick_random())


func use(_hid: String) -> void:
	await say(USE_FAIL.pick_random())


func use_item(_hid: String, _item: String) -> void:
	await say(ITEM_FAIL.pick_random())


func say(text: String, voice := "") -> void:
	await Game.say("martin", text, voice)


func narrate(text: String) -> void:
	await Game.say("", text)
