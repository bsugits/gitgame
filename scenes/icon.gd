extends Button
class_name Icon

@export var title := "Generic Icon";
@export var content: PackedScene;

@onready var title_label := $Label;

signal app_requested(title: String, content: PackedScene);

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	title_label.text = title;

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton \
		and event.double_click \
		and event.button_index == MOUSE_BUTTON_LEFT:
		app_requested.emit(title, content)
		accept_event()
