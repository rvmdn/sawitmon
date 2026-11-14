extends Node

signal monster_evolved(new_monster_id: String)

# Current active monster species ID
var current_monster_id: String = ""

func check_evolution() -> void:
	if current_monster_id == "":
		return
		
	var possible_evolutions = DatabaseSystem.get_evolutions_for(current_monster_id)
	if possible_evolutions.size() == 0:
		return
		
	# Gather current state
	var stats = StatSystem.current_stats
	var traits = TraitSystem.active_traits
	var mood = MoodSystem.get_mood_string()
	
	# Find first valid evolution
	for rule in possible_evolutions:
		if _can_evolve(rule, stats, traits, mood):
			evolve(rule.get("target_monster", ""))
			return

func _can_evolve(rule: Dictionary, current_stats: Dictionary, current_traits: Array, current_mood: String) -> bool:
	if current_stats.get("vitality", 0) < rule.get("req_vitality", 0): return false
	if current_stats.get("wisdom", 0) < rule.get("req_wisdom", 0): return false
	if current_stats.get("strength", 0) < rule.get("req_strength", 0): return false
	if current_stats.get("dexterity", 0) < rule.get("req_dexterity", 0): return false
	if current_stats.get("intelligence", 0) < rule.get("req_intelligence", 0): return false
	
	var req_trait_id = rule.get("req_trait_id", "")
	if req_trait_id != "" and not current_traits.has(req_trait_id):
		return false
		
	var req_mood = rule.get("req_mood", "")
	if req_mood != "" and current_mood != req_mood:
		return false
		
	return true

func evolve(target_monster_id: String) -> void:
	print("Evolving to: ", target_monster_id)
	current_monster_id = target_monster_id
	monster_evolved.emit(current_monster_id)

