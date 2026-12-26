extends Node2D

# Sprite final per monster belum ada di repo (data menunjuk
# res://assets/sprites/*.png yang belum dibuat). Selama belum ada,
# tampilkan dummy yang memang ada sebagai fallback jujur, bukan aset final.
const FALLBACK_SPRITE_PATH: String = "res://assets/characters/monster_dummy_sawitmon_20260518.png"

@onready var sprite: Sprite2D = $Sprite2D
@onready var mood_icon: Sprite2D = $MoodIcon
@onready var anim_player: AnimationPlayer = $AnimationPlayer

var monster_data: Dictionary = {}

func _ready() -> void:
	MoodSystem.mood_changed.connect(_on_mood_changed)
	EvolutionSystem.monster_evolved.connect(_on_evolved)
	# Tampilkan monster aktif saat ini (default egg_fauna untuk pemain baru).
	setup_by_id(EvolutionSystem.current_monster_id)

func setup_by_id(monster_id: String) -> void:
	var data: Dictionary = DatabaseSystem.get_monster(monster_id)
	if data.is_empty():
		push_warning("Monster id not in database, showing fallback sprite: " + monster_id)
		monster_data = {"name": monster_id}
		_apply_sprite_path("")
		return
	setup(data)

func setup(data: Dictionary) -> void:
	monster_data = data
	_apply_sprite_path(str(data.get("sprite_path", "")))

func _apply_sprite_path(sprite_path: String) -> void:
	var path_to_load: String = sprite_path
	if path_to_load == "" or not ResourceLoader.exists(path_to_load):
		if sprite_path != "":
			push_warning("Monster sprite missing, using dummy fallback: " + sprite_path)
		path_to_load = FALLBACK_SPRITE_PATH
	var texture: Texture2D = ResourceLoader.load(path_to_load) as Texture2D
	if texture != null:
		sprite.texture = texture
	else:
		printerr("Could not load monster sprite or fallback: ", path_to_load)

func _on_mood_changed(_new_mood: MoodSystem.MoodState) -> void:
	print("Monster mood changed to: ", MoodSystem.get_mood_string())
	# Ikon mood per state belum ada asetnya; mood_icon tetap netral.

func _on_evolved(new_monster_id: String) -> void:
	print("Monster evolved to: ", new_monster_id)
	setup_by_id(new_monster_id)
