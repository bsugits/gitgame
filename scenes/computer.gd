extends Control	

var win: PackedScene = preload("res://scenes/base_window.tscn");
var email: PackedScene = preload("res://scenes/apps/email.tscn");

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

# demo key, F2 opens the boss email
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo \
			and event.keycode == KEY_F2:
		_open_app("NEW MAIL!", email);
