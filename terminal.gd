extends PanelContainer
## Simulated Git terminal for the git game prototype.
## Nothing here runs real git. The "repo" is plain data we control,
## so NPC mistakes and merge conflicts can be scripted later.

const HELP_TEXT := """[b]Commands[/b]
  help                      show this list
  clear                     clear the screen
"""

@onready var output: RichTextLabel = $Margin/VBox/Output
@onready var input: LineEdit = $Margin/VBox/Input

# Command history for the up/down arrow keys
var history: Array[String] = []
var history_index := 0

func _ready() -> void:
	input.text_submitted.connect(_on_submit)
	input.gui_input.connect(_on_input_key)
	input.set("keep_editing_on_text_submit", true)
	input.grab_focus()
	print_header()

## The banner is it's own function so it doesn't get cleared
func print_header() -> void:
	out("[color=#8fbcbb]MEGACORP Terminal v0.1[/color]")
	out("Type [b]help[/b] to see available commands.\n")

func out(text: String) -> void:
	output.append_text(text + "\n")

## Escape "[" so text the player types can't be read as BBCode tags.
## [lb] is Godot's built-in tag for a literal left bracket.
func esc(text: String) -> String:
	return text.replace("[", "[lb]")

func _on_submit(line: String) -> void:
	input.clear()
	line = line.strip_edges()
	if line.is_empty():
		return
	history.append(line)
	history_index = history.size()  # one past the newest entry means "empty line"
	# Echo the command in green with a "> " prompt, for style purposes
	out("[color=#8fd18f]> %s[/color]" % esc(line))
	# using false, so "git  status" (two spaces) will work
	run(line.split(" ", false))
	input.grab_focus()

func _on_input_key(event: InputEvent) -> void:
	var key := event as InputEventKey  # null if this isn't a keyboard event
	if key == null or not key.pressed:
		return
	if key.keycode == KEY_UP and history_index > 0:
		history_index -= 1
	elif key.keycode == KEY_DOWN and history_index < history.size():
		history_index += 1
	else:
		return
	input.text = history[history_index] if history_index < history.size() else ""
	input.caret_column = input.text.length()
	input.accept_event()  # stop LineEdit also reacting to the arrow key

# Command catches 
func run(args: PackedStringArray) -> void:
	match args[0]:
		"help":
			out(HELP_TEXT)
		"clear":
			output.clear()
			print_header()
		_:
			out("command not found: %s" % esc(args[0]))
