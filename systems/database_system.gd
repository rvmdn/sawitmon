extends Node

const ENCYCLOPEDIA_PATH: String = "F:/Project/Android/Sawitmon Encyclopedia/"

var traits_db: Dictionary = {}
var training_db: Dictionary = {}
var monsters_db: Dictionary = {}
var evolutions_db: Array = []

signal database_loaded

func _ready() -> void:
	load_all_databases()

func load_all_databases() -> void:
	traits_db = _load_json_dict("traits.json")
	training_db = _load_json_dict("training.json")
	monsters_db = _load_json_dict("monsters.json")
	
	var evos = _load_json_array("evolutions.json")
	if evos != null:
		evolutions_db = evos
		
	database_loaded.emit()
	print("Encyclopedia Database Loaded Successfully")

func _load_json_dict(filename: String) -> Dictionary:
	var full_path = ENCYCLOPEDIA_PATH + filename
	if not FileAccess.file_exists(full_path):
		printerr("Database file not found: ", full_path)
		return {}
		
	var file = FileAccess.open(full_path, FileAccess.READ)
	var content = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var err = json.parse(content)
	if err == OK:
		if typeof(json.data) == TYPE_DICTIONARY:
			return json.data
		else:
			printerr("Expected JSON dictionary in ", filename)
	else:
		printerr("JSON Parse Error in ", filename, " at line ", json.get_error_line(), ": ", json.get_error_message())
	return {}

func _load_json_array(filename: String) -> Array:
	var full_path = ENCYCLOPEDIA_PATH + filename
	if not FileAccess.file_exists(full_path):
		printerr("Database file not found: ", full_path)
		return []
		
	var file = FileAccess.open(full_path, FileAccess.READ)
	var content = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var err = json.parse(content)
	if err == OK:
		if typeof(json.data) == TYPE_ARRAY:
			return json.data
		else:
			printerr("Expected JSON array in ", filename)
	else:
		printerr("JSON Parse Error in ", filename, " at line ", json.get_error_line(), ": ", json.get_error_message())
	return []

# --- Accessor Methods ---

func get_monster(id: String) -> Dictionary:
	return monsters_db.get(id, {})

func get_trait(id: String) -> Dictionary:
	return traits_db.get(id, {})

func get_training(id: String) -> Dictionary:
	return training_db.get(id, {})

func get_all_trainings() -> Dictionary:
	return training_db

func get_evolutions_for(source_monster_id: String) -> Array:
	var possible = []
	for evo in evolutions_db:
		if typeof(evo) == TYPE_DICTIONARY and evo.get("source_monster", "") == source_monster_id:
			possible.append(evo)
	return possible
