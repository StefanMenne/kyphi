extends Node
## TEMP: Screenshots Kantine.
func _ready() -> void:
	Game.fast = true
	var main = load("res://game/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await main.new_game()
	var out := OS.get_environment("SHOT_DIR")
	var i := 0
	for spec in [["", "", Vector2(430, 560)], ["ordered", "", Vector2(430, 600)], ["eating", "better", Vector2(900, 650)]]:
		Game.set_flag("guest_state", spec[0])
		Game.set_flag("canteen_tray", spec[1])
		main._load_room("inner_earth_canteen", "", spec[2])
		main.room.refresh()
		main.player.update_scale()
		for f in 10:
			await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("%s/c_%d.png" % [out, i])
		i += 1
	get_tree().quit()
