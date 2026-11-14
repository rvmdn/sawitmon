extends Node

var active_traits: Array[String] = []
var trait_database: Dictionary = {}

func _ready() -> void:
	# In a full game, we would load all TraitData resources from a folder
	pass

func add_trait(trait_id: String) -> void:
	if not active_traits.has(trait_id):
		active_traits.append(trait_id)

func remove_trait(trait_id: String) -> void:
	if active_traits.has(trait_id):
		active_traits.erase(trait_id)

func has_trait(trait_id: String) -> bool:
	return active_traits.has(trait_id)

func get_stat_multiplier(stat_name: String) -> float:
	var mult: float = 1.0
	for trait_id in active_traits:
		var trait_data = DatabaseSystem.get_trait(trait_id)
		if not trait_data.is_empty():
			var multipliers = trait_data.get("multipliers", {})
			mult *= multipliers.get(stat_name, 1.0)
			mult *= multipliers.get("all", 1.0)
	return mult

func get_training_efficiency() -> float:
	var eff: float = 1.0
	for trait_id in active_traits:
		var trait_data = DatabaseSystem.get_trait(trait_id)
		if not trait_data.is_empty():
			eff *= trait_data.get("training_efficiency", 1.0)
	return eff

func get_save_data() -> Dictionary:
	return {
		"active_traits": active_traits
	}

func load_traits(data: Dictionary) -> void:
	if data.has("active_traits"):
		# Ensure array type casting
		var traits: Array[String] = []
		for t in data["active_traits"]:
			traits.append(t)
		active_traits = traits
