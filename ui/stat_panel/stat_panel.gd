extends PanelContainer

@onready var lbl_vit: Label = $VBoxContainer/LabelVit
@onready var lbl_str: Label = $VBoxContainer/LabelStr
@onready var lbl_dex: Label = $VBoxContainer/LabelDex
@onready var lbl_int: Label = $VBoxContainer/LabelInt
@onready var lbl_wis: Label = $VBoxContainer/LabelWis
@onready var lbl_energy: Label = $VBoxContainer/LabelEnergy

func _ready() -> void:
	StatSystem.stats_updated.connect(_on_stats_updated)
	# Initial update
	_on_stats_updated(StatSystem.current_stats)

func _on_stats_updated(stats: Dictionary) -> void:
	lbl_vit.text = "Vitality: %d" % stats.get("vitality", 0)
	lbl_str.text = "Strength: %d" % stats.get("strength", 0)
	lbl_dex.text = "Dexterity: %d" % stats.get("dexterity", 0)
	lbl_int.text = "Intelligence: %d" % stats.get("intelligence", 0)
	lbl_wis.text = "Wisdom: %d" % stats.get("wisdom", 0)
	
	var en = stats.get("energy", 0)
	var max_en = stats.get("max_energy", 100)
	lbl_energy.text = "Energy: %d/%d" % [en, max_en]
