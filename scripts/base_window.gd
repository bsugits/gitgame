extends Node
class_name BaseWindow

# exports
@export var title = "Generic Window";
@onready var TitleLabel = $Title;

# Called when the node enters the scene tree for the first time.

func _ready() -> void:
	TitleLabel.text = title;
