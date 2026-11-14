extends PanelContainer

@onready var save_btn: Button = $VBoxContainer/SaveBtn
@onready var load_btn: Button = $VBoxContainer/LoadBtn
@onready var delete_btn: Button = $VBoxContainer/DeleteSaveBtn
@onready var close_btn: Button = $VBoxContainer/CloseBtn

func _ready() -> void:
	save_btn.pressed.connect(_on_save_pressed)
	load_btn.pressed.connect(_on_load_pressed)
	delete_btn.pressed.connect(_on_delete_pressed)
	close_btn.pressed.connect(hide)
	
	hide()

func _on_save_pressed() -> void:
	SaveSystem.save_game()
	print("Save Game Clicked")

func _on_load_pressed() -> void:
	if SaveSystem.load_game():
		print("Game Loaded Successfully")
	else:
		print("No Save File Found")

func _on_delete_pressed() -> void:
	SaveSystem.delete_save()
	print("Save Deleted - Restart Game to apply")
