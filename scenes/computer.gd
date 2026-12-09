extends Control	

var win: PackedScene = preload("res://scenes/base_window.tscn");

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for app: Node in get_children():
		if is_instance_of(app, Icon):
			app.app_requested.connect(_open_app);

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _open_app(title: String, content: PackedScene):
	var window = win.instantiate() as BaseWindow;
	window.title = title;
	window.content_scene = content;
	$".".add_child(window);
