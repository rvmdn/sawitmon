extends Node

# Data ensiklopedia ikut di dalam proyek agar tersedia di semua platform.
const ENCYCLOPEDIA_PATH: String = "res://data/"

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
		
	var failures: Array[String] = []
	if traits_db.is_empty(): failures.append("traits.json")
	if training_db.is_empty(): failures.append("training.json")
	if monsters_db.is_empty(): failures.append("monsters.json")
	if evolutions_db.is_empty(): failures.append("evolutions.json")
	if failures.is_empty():
		print("Encyclopedia Database Loaded: %d monsters, %d trainings, %d traits, %d evolutions" % [monsters_db.size(), training_db.size(), traits_db.size(), evolutions_db.size()])
	else:
		printerr("Encyclopedia Database INCOMPLETE, failed/empty: ", ", ".join(failures))
	database_loaded.emit()

func _load_json_dict(filename: String) -> Dictionary:
	var full_path = ENCYCLOPEDIA_PATH + filename
	if not FileAccess.file_exists(full_path):
		printerr("Database file not found: ", full_path)
		return {}
		
	var file = FileAccess.open(full_path, FileAccess.READ)
	if file == null:
		printerr("Cannot open database file: ", full_path, " error=", FileAccess.get_open_error())
		return {}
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
	if file == null:
		printerr("Cannot open database file: ", full_path, " error=", FileAccess.get_open_error())
		return []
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
