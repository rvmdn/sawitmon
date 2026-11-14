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
	# Instantiate monster scene here

func _on_status_pressed() -> void:
	stat_panel.visible = not stat_panel.visible

func _on_feed_pressed() -> void:
	print("Fed monster!")
	MoodSystem.feed(10)

func _on_sleep_pressed() -> void:
	print("Monster rests")
	MoodSystem.rest(30)
	GameManager.advance_time(60)

func _on_train_pressed() -> void:
	print("Open training menu")
	# In full game, this opens training menu UI
	# For MVP test, we'll just simulate a training
	GameManager.train("boxing")

func _on_clean_pressed() -> void:
	print("Clean action selected")
	MoodSystem.rest(10)

func _on_placeholder_pressed(action_name: String) -> void:
	print(action_name + " action is a placeholder.")

func _on_options_pressed() -> void:
	print("Open options menu")
	options_menu.show()
