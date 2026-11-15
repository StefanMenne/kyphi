extends Room
## ABC GmbH: das gerahmte Foto in Brenners Büro (Nahansicht ohne Martin): Brenner und Hollmann jung, bei den
## Pionieren, am Flussufer mit Schlauchboot und Bohlen. Ein Klick führt zurück ins Büro.


func _init() -> void:
	asset_dir = "abc_photo"
	show_player = false


func build() -> void:
	hotspot("back", "Zurück", "none")
	hotspot("photo", "Foto", "none")
	set_verbs({"back": "go"})


func look(hid: String) -> void:
	match hid:
		"photo":
			await say("Hollmann, zwanzig Jahre alt. Er lacht. So habe ich ihn mir nie vorgestellt.")
		"back":
			await go("abc_manager_office")
		_:
			await super(hid)


func use(hid: String) -> void:
	match hid:
		"photo":
			await refuse("Das Foto bleibt an der Wand. Es gehört Brenner.")
		"back":
			await go("abc_manager_office")
		_:
			await super(hid)
