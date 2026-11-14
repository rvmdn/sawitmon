extends PanelContainer

@onready var train_list: VBoxContainer = $VBoxContainer/TrainList
@onready var close_btn: Button = $VBoxContainer/CloseBtn

# Would be populated with training ids, dictionaries, or resources in a real game.
var available_trainings: Array = []

func _ready() -> void:
	close_btn.pressed.connect(hide)
	hide() # Hidden by default
	
func populate_list(trainings: Array) -> void:
	available_trainings = trainings
	
	for child in train_list.get_children():
		child.queue_free()
		
	for t in available_trainings:
		var btn = Button.new()
		btn.text = _get_training_label(t)
		btn.custom_minimum_size = Vector2(0, 64)
		btn.pressed.connect(_on_training_selected.bind(t))
		train_list.add_child(btn)

func _on_training_selected(training) -> void:
	var training_id = _get_training_id(training)
	if training_id == "":
		print("Training data is missing an id.")
		return

	var success = GameManager.train(training_id)
	if success:
		print("Training started: ", _get_training_label(training))
		hide()
	else:
		print("Cannot train right now.")

func _get_training_label(training) -> String:
	if typeof(training) == TYPE_DICTIONARY:
		return str(training.get("training_name", training.get("name", training.get("id", "Training"))))
	if typeof(training) == TYPE_STRING:
		return training.capitalize()
	if typeof(training) == TYPE_OBJECT:
		var training_name = training.get("training_name")
		if training_name != null:
			return str(training_name)
	return "Training"

func _get_training_id(training) -> String:
	if typeof(training) == TYPE_DICTIONARY:
		return str(training.get("id", training.get("training_id", "")))
	if typeof(training) == TYPE_STRING:
		return training
	if typeof(training) == TYPE_OBJECT:
		var id = training.get("id")
		if id != null:
			return str(id)
		var training_id = training.get("training_id")
		if training_id != null:
			return str(training_id)
	return ""
