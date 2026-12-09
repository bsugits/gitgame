extends Control
class_name BaseWindow

# exports
@export var title := "Generic Window";

@export var content_scene: PackedScene;
@onready var content: Control = %Content;

@onready var bar: Control = $Bar;
@onready var title_label := %Title;
@onready var close_button := %Close;

var dragging := false;
var drag_offset := Vector2.ZERO;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	title_label.text = title;
	bar.gui_input.connect(_on_bar_gui_input);
	close_button.gui_input.connect(_on_close_gui_input);
	if content_scene:
		set_content(content_scene.instantiate())

func set_content(node: Control) -> void:
	for c in content.get_children():
		c.queue_free()
	content.add_child(node)

func _on_bar_gui_input(event: InputEvent):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		dragging = event.pressed;
		if dragging:
			drag_offset = get_global_mouse_position() - global_position
			move_to_front()
	elif event is InputEventMouseMotion and dragging:
		global_position = get_global_mouse_position() - drag_offset;

func _on_close_gui_input(event: InputEvent):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		queue_free();

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton \
			and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT:
		var hovered := get_viewport().gui_get_hovered_control()
		if hovered and (hovered == self or is_ancestor_of(hovered)):
			move_to_front()
		
