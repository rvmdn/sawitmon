extends Node

signal game_started
signal training_completed(results: Dictionary)
signal tick

var current_time: int = 0
var ticks_per_hour: int = 60

func _ready() -> void:
	pass # Wait for explicit start from HomeScene

func start_game() -> void:
	if SaveSystem.load_game():
		print("Loaded saved game")
	else:
		print("Starting new game")
		# Give initial energy
		StatSystem.add_stat("energy", 100)
		# Mood starts neutral
		MoodSystem.current_mood = MoodSystem.MoodState.NEUTRAL
		MoodSystem.hunger_level = 50
		MoodSystem.tiredness = 0
	
	game_started.emit()

const ENERGY_REGEN_PER_HOUR: int = 10
const SLEEP_ENERGY_RESTORE: int = 50

func advance_time(minutes: int) -> void:
	current_time += minutes
	# Energi pulih seiring waktu agar training tidak soft-lock permanen.
	if minutes > 0:
		StatSystem.add_stat("energy", int(round(float(minutes) / 60.0 * ENERGY_REGEN_PER_HOUR)))
	
	# Passive drain over time
	if current_time % 120 == 0: # Every 2 hours
		MoodSystem.feed(-5) # Hunger increases
		
	if current_time % 60 == 0:
		EvolutionSystem.check_evolution()
		
	tick.emit()

func train(training_id: String) -> bool:
	var training_data = DatabaseSystem.get_training(training_id)
	if training_data.is_empty():
		print("Training ID not found: ", training_id)
		return false
		
	# Validasi dulu, konsumsi belakangan: gagal validasi tidak boleh
	# menghanguskan energi pemain.
	if MoodSystem.current_mood == MoodSystem.MoodState.TIRED or MoodSystem.tiredness >= 90:
		print("Too tired to train! Rest (Sleep) first.")
		return false

	var energy_cost = training_data.get("energy_cost", 10)
	if not StatSystem.consume_energy(energy_cost):
		print("Not enough energy to train! Rest (Sleep) to recover.")
		return false
		
	var mood_cost = training_data.get("mood_cost", 5)
	
	MoodSystem.add_tiredness(energy_cost) # energy maps to tiredness
	MoodSystem.feed(-mood_cost) # costs hunger/mood
	
	var eff = MoodSystem.get_training_efficiency_modifier() * TraitSystem.get_training_efficiency()
	
	var primary_stat = training_data.get("primary_stat", "")
	var secondary_stat = training_data.get("secondary_stat", "")
	var tertiary_stat = training_data.get("tertiary_stat", "")
	
	var primary_gain = int(randi_range(training_data.get("min_primary_gain", 1), training_data.get("max_primary_gain", 3)) * eff * TraitSystem.get_stat_multiplier(primary_stat))
	var secondary_gain = int(randi_range(training_data.get("min_secondary_gain", 1), training_data.get("max_secondary_gain", 3)) * eff * TraitSystem.get_stat_multiplier(secondary_stat))
	
	if primary_stat != "": StatSystem.add_stat(primary_stat, primary_gain)
	if secondary_stat != "": StatSystem.add_stat(secondary_stat, secondary_gain)
	
	var tertiary_gain: int = 0
	if tertiary_stat != "":
		tertiary_gain = int(randi_range(training_data.get("min_secondary_gain", 1), training_data.get("max_secondary_gain", 3)) * eff * TraitSystem.get_stat_multiplier(tertiary_stat))
		StatSystem.add_stat(tertiary_stat, tertiary_gain)
		
	advance_time(60) # Training takes 1 hour
	
	var results = {
		"training_id": training_id,
		primary_stat: primary_gain,
		secondary_stat: secondary_gain
	}
	if tertiary_stat != "" and tertiary_stat != primary_stat and tertiary_stat != secondary_stat:
		results[tertiary_stat] = tertiary_gain
	training_completed.emit(results)
	return true

func get_save_data() -> Dictionary:
	return {
		"current_time": current_time
	}
	
func load_game_state(data: Dictionary) -> void:
	if data.has("current_time"):
		current_time = data["current_time"]
