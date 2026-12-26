extends Control

const HOME_BACKGROUND_VIDEO_PATH: String = "res://assets/backgrounds/home_bg_sawitmon.ogv"

@onready var background_fallback: TextureRect = $HomeBackgroundFallback
@onready var background_video: VideoStreamPlayer = $HomeBackgroundVideo
@onready var status_button: BaseButton = $UI/BottomDock/ActionGrid/StatusButton
@onready var feed_button: BaseButton = $UI/BottomDock/ActionGrid/FeedButton
@onready var sleep_button: BaseButton = $UI/BottomDock/ActionGrid/SleepButton
@onready var train_button: BaseButton = $UI/BottomDock/ActionGrid/TrainButton
@onready var inventory_button: BaseButton = $UI/BottomDock/ActionGrid/InventoryButton
@onready var shop_button: BaseButton = $UI/BottomDock/ActionGrid/ShopButton
@onready var quest_button: BaseButton = $UI/BottomDock/ActionGrid/QuestButton
@onready var evolution_button: BaseButton = $UI/BottomDock/ActionGrid/EvolutionButton
@onready var clean_button: BaseButton = $UI/BottomDock/ActionGrid/CleanButton
@onready var settings_button: BaseButton = $UI/BottomDock/ActionGrid/SettingsButton
@onready var stat_panel: PanelContainer = $UI/StatPanel
@onready var options_menu: PanelContainer = $UI/OptionsMenu
@onready var monster_anchor: Marker2D = $MonsterAnchor
@onready var monster_scene: Node2D = $MonsterScene
@onready var monster_name_label: Label = $UI/MonsterNameLabel
@onready var status_label: Label = $UI/StatusLabel
@onready var training_menu: PanelContainer = $UI/TrainingMenu

func _ready() -> void:
	_setup_background_video()
	status_button.pressed.connect(_on_status_pressed)
	feed_button.pressed.connect(_on_feed_pressed)
	sleep_button.pressed.connect(_on_sleep_pressed)
	train_button.pressed.connect(_on_train_pressed)
	inventory_button.pressed.connect(_on_placeholder_pressed.bind("Inventory"))
	shop_button.pressed.connect(_on_placeholder_pressed.bind("Shop"))
	quest_button.pressed.connect(_on_placeholder_pressed.bind("Quest"))
	evolution_button.pressed.connect(_on_placeholder_pressed.bind("Evolution"))
	clean_button.pressed.connect(_on_clean_pressed)
	settings_button.pressed.connect(_on_options_pressed)
	
	GameManager.game_started.connect(_on_game_started)
	GameManager.training_completed.connect(_on_training_completed)
	EvolutionSystem.monster_evolved.connect(_on_monster_evolved)
	GameManager.start_game()

func _setup_background_video() -> void:
	if not FileAccess.file_exists(HOME_BACKGROUND_VIDEO_PATH):
		return

	var video_stream = ResourceLoader.load(HOME_BACKGROUND_VIDEO_PATH)
	if video_stream == null:
		push_warning("Home background video could not be loaded. Using PNG fallback.")
		return

	background_video.stream = video_stream
	background_video.play()
	background_fallback.hide()

func _on_game_started() -> void:
	print("HomeScene: Game Started")
	_refresh_monster_display()
	_set_status("Selamat datang. Beri makan, latih, dan istirahatkan monster-mu.")

func _refresh_monster_display() -> void:
	var monster_id: String = EvolutionSystem.current_monster_id
	monster_scene.setup_by_id(monster_id)
	var data: Dictionary = DatabaseSystem.get_monster(monster_id)
	if data.is_empty():
		monster_name_label.text = monster_id + " (data tidak ditemukan)"
	else:
		monster_name_label.text = "%s - %s tahap %d" % [str(data.get("name", monster_id)), str(data.get("kingdom", "")), int(data.get("stage", 1))]

func _set_status(message: String) -> void:
	status_label.text = message

func _on_monster_evolved(new_monster_id: String) -> void:
	_refresh_monster_display()
	var data: Dictionary = DatabaseSystem.get_monster(new_monster_id)
	_set_status("Berevolusi menjadi %s!" % str(data.get("name", new_monster_id)))

func _on_training_completed(results: Dictionary) -> void:
	var parts: Array[String] = []
	for key in results.keys():
		if key == "training_id":
			continue
		parts.append("%s +%d" % [str(key).capitalize(), int(results[key])])
	_set_status("Latihan selesai: " + ", ".join(parts) + ". Energi tersisa %d." % StatSystem.get_stat("energy"))

func _on_status_pressed() -> void:
	stat_panel.visible = not stat_panel.visible

func _on_feed_pressed() -> void:
	MoodSystem.feed(10)
	_set_status("Diberi makan. Kenyang: %d/100." % MoodSystem.hunger_level)

func _on_sleep_pressed() -> void:
	MoodSystem.rest(30)
	StatSystem.add_stat("energy", GameManager.SLEEP_ENERGY_RESTORE)
	GameManager.advance_time(60)
	_set_status("Istirahat 1 jam. Energi pulih ke %d/%d, lelah %d/100." % [StatSystem.get_stat("energy"), StatSystem.get_stat("max_energy"), MoodSystem.tiredness])

func _on_train_pressed() -> void:
	var trainings: Array = []
	var all_trainings: Dictionary = DatabaseSystem.get_all_trainings()
	for training_id in all_trainings.keys():
		var entry: Dictionary = (all_trainings[training_id] as Dictionary).duplicate()
		entry["id"] = training_id
		trainings.append(entry)
	if trainings.is_empty():
		_set_status("Data latihan kosong (database gagal dimuat).")
		return
	training_menu.populate_list(trainings)
	training_menu.show()

func _on_clean_pressed() -> void:
	# Belum ada sistem kebersihan; jangan pura-pura berfungsi.
	_set_status("Clean belum tersedia di MVP ini.")

func _on_placeholder_pressed(action_name: String) -> void:
	_set_status(action_name + " belum tersedia di MVP ini.")

func _on_options_pressed() -> void:
	options_menu.show()
