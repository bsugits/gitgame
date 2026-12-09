extends Button
class_name Icon

@export var title = "Generic Icon";
@export var app = "generic_app";

@onready var TitleLabel = $Label;

signal app_requested(name: String);

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	TitleLabel.text = title;

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.double_click and event.button_index == MOUSE_BUTTON_LEFT:
		app_requested.emit(app)
		print("emitted %s" % app)
		accept_event()
