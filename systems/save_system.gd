extends Node

const SAVE_PATH: String = "user://savegame.json"

signal game_saved
signal game_loaded

func save_game() -> void:
	var save_data = {
		"stats": StatSystem.get_save_data(),
		"mood": MoodSystem.get_save_data(),
		"traits": TraitSystem.get_save_data(),
		"evolution": EvolutionSystem.get_save_data(),
		"game_state": GameManager.get_save_data()
	}
	
	var json_string = JSON.stringify(save_data, "\t")
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(json_string)
		file.close()
		game_saved.emit()
		print("Game saved successfully.")
	else:
		printerr("Failed to save game.")

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
		
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var json_string = file.get_as_text()
		file.close()
		
		var json = JSON.new()
		var error = json.parse(json_string)
		if error == OK:
			var save_data = json.data
			if save_data.has("stats"):
				StatSystem.load_stats(save_data["stats"])
			if save_data.has("mood"):
				MoodSystem.load_mood(save_data["mood"])
			if save_data.has("traits"):
				TraitSystem.load_traits(save_data["traits"])
			if save_data.has("evolution"):
				EvolutionSystem.load_evolution(save_data["evolution"])
			if save_data.has("game_state"):
				GameManager.load_game_state(save_data["game_state"])
				
			game_loaded.emit()
			print("Game loaded successfully.")
			return true
		else:
			printerr("JSON Parse Error: ", json.get_error_message())
			return false
	return false

func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var dir = DirAccess.open("user://")
		dir.remove("savegame.json")
