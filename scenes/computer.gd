extends Control

var win: PackedScene = preload("res://scenes/base_window.tscn");

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Icon.app_requested.connect(_open_app);

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _open_app(app: String):
	var window = win.instantiate() as BaseWindow;
	match app:
		"terminal":
			window.title = "Terminal"
			$".".add_child(window);
			print("hello")
