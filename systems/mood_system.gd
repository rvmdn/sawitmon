extends Node

enum MoodState {
	HAPPY,
	NEUTRAL,
	TIRED,
	HUNGRY
}

signal mood_changed(new_mood: MoodState)

var current_mood: MoodState = MoodState.NEUTRAL
var hunger_level: int = 50 # 0 = starving, 100 = full
var tiredness: int = 0 # 0 = energetic, 100 = exhausted

func get_mood_string() -> String:
	match current_mood:
		MoodState.HAPPY: return "happy"
		MoodState.NEUTRAL: return "neutral"
		MoodState.TIRED: return "tired"
		MoodState.HUNGRY: return "hungry"
	return "neutral"

func update_mood() -> void:
	var old_mood = current_mood
	
	if hunger_level <= 20:
		current_mood = MoodState.HUNGRY
	elif tiredness >= 80:
		current_mood = MoodState.TIRED
	elif hunger_level > 70 and tiredness < 30:
		current_mood = MoodState.HAPPY
	else:
		current_mood = MoodState.NEUTRAL
		
	if old_mood != current_mood:
		mood_changed.emit(current_mood)

func feed(amount: int) -> void:
	hunger_level = clamp(hunger_level + amount, 0, 100)
	update_mood()

func rest(amount: int) -> void:
	tiredness = clamp(tiredness - amount, 0, 100)
	update_mood()

func add_tiredness(amount: int) -> void:
	tiredness = clamp(tiredness + amount, 0, 100)
	update_mood()
	
func get_training_efficiency_modifier() -> float:
	match current_mood:
		MoodState.HAPPY: return 1.2
		MoodState.TIRED: return 0.5
		MoodState.HUNGRY: return 0.7
		_: return 1.0

func get_save_data() -> Dictionary:
	return {
		"current_mood": current_mood,
		"hunger_level": hunger_level,
		"tiredness": tiredness
	}

func load_mood(data: Dictionary) -> void:
	if data.has("current_mood"): current_mood = data["current_mood"]
	if data.has("hunger_level"): hunger_level = data["hunger_level"]
	if data.has("tiredness"): tiredness = data["tiredness"]
	mood_changed.emit(current_mood)
