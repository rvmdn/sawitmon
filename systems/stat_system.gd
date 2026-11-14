extends Node

# Stat limits
const MAX_STAT_VALUE: int = 100
const MIN_STAT_VALUE: int = 0

# Signals for UI update
signal stats_updated(current_stats: Dictionary)

# Current volatile stats
var current_stats: Dictionary = {
	"vitality": 10,
	"wisdom": 10,
	"strength": 10,
	"dexterity": 10,
	"intelligence": 10,
	"energy": 100, # used for training
	"max_energy": 100
}

func get_stat(stat_name: String) -> int:
	return current_stats.get(stat_name, 0)

func add_stat(stat_name: String, amount: int) -> void:
	if current_stats.has(stat_name):
		var new_val = current_stats[stat_name] + amount
		# For energy, cap at max_energy
		if stat_name == "energy":
			new_val = clamp(new_val, 0, current_stats["max_energy"])
		else:
			new_val = clamp(new_val, MIN_STAT_VALUE, MAX_STAT_VALUE)
			
		current_stats[stat_name] = new_val
		stats_updated.emit(current_stats)

func consume_energy(amount: int) -> bool:
	if current_stats["energy"] >= amount:
		add_stat("energy", -amount)
		return true
	return false

func load_stats(saved_stats: Dictionary) -> void:
	for key in saved_stats.keys():
		if current_stats.has(key):
			current_stats[key] = saved_stats[key]
	stats_updated.emit(current_stats)

func get_save_data() -> Dictionary:
	return current_stats.duplicate()
