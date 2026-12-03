extends PanelContainer
## Simulated Git terminal for the git game prototype.
## Nothing here runs real git. The "repo" is plain data we control,
## so NPC mistakes and merge conflicts can be scripted later.

const HELP_TEXT := """[b]Commands[/b]
  help                      show this list
  clear                     clear the screen
  edit <file>               work on a file (stand-in for the coding task)
  git status                show staged and unstaged files
  git add <file> | .        stage one file, or everything
  git commit -m "message"   commit the staged files
"""

@onready var output: RichTextLabel = $Margin/VBox/Output
@onready var input: LineEdit = $Margin/VBox/Input

# Fake repository state. Starts with the hi-fi wireframe's task:
# the player has already edited the basket button and needs to commit it.
var current_branch := "main"
var branches := {"main": []}  # branch name -> Array of commit Dictionaries
var changed: Array[String] = ["basketButton.js"]  # edited but not staged
var staged: Array[String] = []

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
		"edit":
			fake_edit(args.slice(1))
		"git":
			run_git(args.slice(1))  # slice(1) = everything after "git"
		_:
			out("command not found: %s" % esc(args[0]))


# Second level of matching: args[0] is now the word after "git"
func run_git(args: PackedStringArray) -> void:
	if args.is_empty():
		out("usage: git <command>. Type [b]help[/b] for the list.")
		return
	match args[0]:
		"status": git_status()
		"add": git_add(args.slice(1))
		"commit": git_commit(args.slice(1))
		_: out("git: '%s' is not a git command. Type [b]help[/b]." % esc(args[0]))


# Git commands

func fake_edit(args: PackedStringArray) -> void:
	if args.is_empty():
		out("usage: edit <file>")
		return
	var file: String = args[0]
	if not changed.has(file) and not staged.has(file):
		changed.append(file)
	out("You worked on %s." % esc(file))


func git_status() -> void:
	out("On branch [b]%s[/b]" % current_branch)
	if staged.is_empty() and changed.is_empty():
		out("nothing to commit, working tree clean")
		return
	if not staged.is_empty():
		out("Changes to be committed:")
		for f in staged:
			out("  [color=green]%s[/color]" % esc(f))
	if not changed.is_empty():
		out("Changes not staged for commit:")
		for f in changed:
			out("  [color=red]%s[/color]" % esc(f))


func git_add(paths: PackedStringArray) -> void:
	if paths.is_empty():
		out("Nothing specified, nothing added. Try 'git add .'")
		return
	# Build the list of files to stage. For "." it's a copy of `changed`,
	# because the loop below removes items from `changed`, and removing
	# from an array while looping over that same array skips elements.
	var targets: Array = []
	if paths[0] == ".":
		targets = changed.duplicate()
	else:
		targets = Array(paths)
	var added := 0
	for path in targets:
		if changed.has(path):
			changed.erase(path)
			staged.append(path)
			added += 1
		else:
			out("fatal: '%s' has no changes to add" % esc(path))
	if added > 0:
		out("changes staged")


func git_commit(args: PackedStringArray) -> void:
	var i := args.find("-m")
	if i == -1 or i == args.size() - 1:
		out("error: add a message with git commit -m \"message\"")
		return
	if staged.is_empty():
		out("nothing added to commit (use \"git add\")")
		return
	# split() cut the message at every space, so glue everything after -m
	# back together, then remove the surrounding quotes.
	var message := " ".join(args.slice(i + 1)).trim_prefix("\"").trim_suffix("\"")
	var commit := {
		"id": "%07x" % randi_range(0, 0xFFFFFFF),  # fake 7-character short hash
		"message": message,
		"files": staged.duplicate(),
	}
	branches[current_branch].append(commit)
	staged.clear()
	# [lb] prints a literal "[", so the line reads like real git: [main a1b2c3d] message
	out("[lb]%s %s] %s" % [current_branch, commit.id, esc(message)])
