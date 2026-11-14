extends Node2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var mood_icon: Sprite2D = $MoodIcon
@onready var anim_player: AnimationPlayer = $AnimationPlayer

var monster_data = null

func _ready() -> void:
	MoodSystem.mood_changed.connect(_on_mood_changed)
	EvolutionSystem.monster_evolved.connect(_on_evolved)

func setup(data) -> void:
	monster_data = data
	if typeof(data) == TYPE_DICTIONARY:
		var dictionary_texture = data.get("idle_texture")
		if dictionary_texture is Texture2D:
			sprite.texture = dictionary_texture
	elif typeof(data) == TYPE_OBJECT:
		var object_texture = data.get("idle_texture")
		if object_texture is Texture2D:
			sprite.texture = object_texture
	# Play idle anim

func _on_mood_changed(new_mood: MoodSystem.MoodState) -> void:
	print("Monster mood changed to: ", MoodSystem.get_mood_string())
	# Change mood_icon texture

func _on_evolved(new_data) -> void:
	# Trigger cocoon effect
	print("Monster playing evolve animation")
	setup(new_data)
