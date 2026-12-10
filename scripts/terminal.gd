extends PanelContainer
## simulated Git terminal for the git game prototype.
## nothing here runs real git. the "repo" is plain data we control,
## so NPC mistakes and merge conflicts can be scripted later.

const HELP_TEXT := """[b]Commands[/b]
  help                      show this list
  clear                     clear the screen
  edit <file>               work on a file 
  git status                show staged and unstaged files
  git add <file> | .        stage one file, or everything
  git commit -m "message"   commit the staged files
  git branch [name]         list branches, or create one
  git checkout <branch>     switch to a branch
  git checkout -b <branch>  create a branch and switch to it
  git push -u origin <branch>  push a branch for the first time
  git push                  push new commits on this branch
  git log                   show commits on this branch
  git diff                  show changes that aren't staged yet
  git diff --staged         show changes that are staged
"""

@onready var output: RichTextLabel = $Margin/VBox/Output
@onready var input: LineEdit = $Margin/VBox/Input

# fake repository state, based on the high-fidelity wireframe.
# the player has already edited the basket button and needs to commit it.
var current_branch := "main"
var branches := {"main": []}  
var changed: Array[String] = ["basketButton.js"]  # edited but not staged
var staged: Array[String] = []
# file contents for git diff, each file is an array of lines.
# base is the last committed version, working is what the file looks like now
var base := {
	"basketButton.js": [
		"function basketButton() {",
		"  return <button className=\"primary\">add to basket</button>",
		"}",
	],
}
var working := {
	"basketButton.js": [
		"function basketButton() {",
		"  return <button className=\"primary\">add to basket but cool</button>",
		"}",
	],
}
# what "origin" has seen. branch name -> how many of that branch's commits 
# have been pushed.
var remote := {}
# branches that have been pushed with -u, so plain `git push` knows where to go.
var upstream: Array[String] = []

# command history for the up/down arrow keys
var history: Array[String] = []
var history_index := 0

func _ready() -> void:
	input.text_submitted.connect(_on_submit)
	input.gui_input.connect(_on_input_key)
	input.set("keep_editing_on_text_submit", true)
	input.grab_focus()
	print_header()

## the banner is it's own function so it doesn't get cleared
func print_header() -> void:
	out("[color=#8fbcbb]MEGACORP Terminal v0.1[/color]")
	out("Type [b]help[/b] to see available commands.\n")

func out(text: String) -> void:
	output.append_text(text + "\n")

## escape "[" so text the player types can't be read as BBCode tags.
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
	# echo the command in green with a "> " prompt, for style purposes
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

# command catches 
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

# second level of catches, args[0] is now the word after "git"
func run_git(args: PackedStringArray) -> void:
	if args.is_empty():
		out("usage: git <command>. Type [b]help[/b] for the list.")
		return
	match args[0]:
		"status": git_status()
		"add": git_add(args.slice(1))
		"commit": git_commit(args.slice(1))
		"branch": git_branch(args.slice(1))
		"checkout", "switch": git_checkout(args.slice(1))  # two patterns, one branch
		"push": git_push(args.slice(1))
		"log": git_log()
		"diff": git_diff(args.slice(1))
		_: out("git: '%s' is not a git command. Type [b]help[/b]." % esc(args[0]))

# git commands
func fake_edit(args: PackedStringArray) -> void:
	if args.is_empty():
		out("usage: edit <file>")
		return
	var file: String = args[0]
	# adds a line so the file actually changes. new files start empty
	var lines: Array = working.get(file, [])
	lines.append("// edited")
	working[file] = lines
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
		for file in staged:
			out("  [color=green]%s[/color]" % esc(file))
	if not changed.is_empty():
		out("Changes not staged for commit:")
		for file in changed:
			out("  [color=red]%s[/color]" % esc(file))

func git_add(paths: PackedStringArray) -> void:
	if paths.is_empty():
		out("Nothing specified, nothing added. Try 'git add .'")
		return
	# build the list of files to stage. For "." it's a copy of `changed`,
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
	# committed files become the new base, so diff starts from here next time
	for file in staged:
		base[file] = working.get(file, []).duplicate()
	staged.clear()
	# [lb] prints a literal "[", so the line reads like real git: [main a1b2c3d] message
	out("[lb]%s %s] %s" % [current_branch, commit.id, esc(message)])

func git_branch(args: PackedStringArray) -> void:
	if args.is_empty():
		for b in branches:  # looping over a dictionary gives its keys
			if b == current_branch:
				out("* [color=green]%s[/color]" % esc(b))
			else:
				out("  %s" % esc(b))
		return
	create_branch(args[0])

## returns true if the branch was created, so callers can stop on failure.
func create_branch(branch_name: String) -> bool:
	if branches.has(branch_name):
		out("fatal: a branch named '%s' already exists" % esc(branch_name))
		return false
	# a new branch starts with the same history as the one you're on.
	# duplicate() copies the array, so new commits on one branch don't
	# appear on the other. The commit Dictionaries inside are shared,
	# which is fine because a commit never changes once it's made.
	branches[branch_name] = branches[current_branch].duplicate()
	return true

func git_checkout(args: PackedStringArray) -> void:
	if args.is_empty():
		out("usage: git checkout <branch>, or git checkout -b <new-branch>")
		return
	var target: String = args[0]
	if target == "-b" or target == "-c":  # checkout -b and switch -c both create
		if args.size() < 2:
			out("usage: git checkout -b <new-branch>")
			return
		target = args[1]
		if not create_branch(target):
			return
		out("Switched to a new branch '%s'" % esc(target))
	elif not branches.has(target):
		out("error: branch '%s' not found" % esc(target))
		return
	elif target == current_branch:
		out("Already on '%s'" % esc(target))
		return
	else:
		out("Switched to branch '%s'" % esc(target))
	# uncommitted changes stay in `changed`/`staged` and stay with you,
	# which is also what real git does.
	current_branch = target

func git_push(args: PackedStringArray) -> void:
	var target := current_branch
	var set_upstream := false
	if not args.is_empty():
		# accepts "-u origin <branch>", "--set-upstream origin <branch>" and "origin <branch>".
		var rest := Array(args)
		if rest[0] == "-u" or rest[0] == "--set-upstream":
			set_upstream = true
			rest.pop_front()
		if rest.size() != 2 or rest[0] != "origin":
			out("usage: git push -u origin <branch>")
			return
		target = rest[1]
		if not branches.has(target):
			out("error: src refspec '%s' does not match any" % esc(target))
			return
	elif not upstream.has(current_branch):
		# git error, which also teaches the upstream flag.
		out("fatal: The current branch [b]%s[/b] has no upstream branch." % esc(current_branch))
		out("To push it for the first time, use:\n    git push -u origin %s" % esc(current_branch))
		return

	var total: int = branches[target].size()
	var already: int = remote.get(target, 0)  # get() returns 0 if never pushed
	if total == already:
		out("Everything up-to-date")
		return
	remote[target] = total
	if set_upstream and not upstream.has(target):
		upstream.append(target)
	out("changes successfully pushed")
	if target == "main":
		# shows a warning for commiting straight to main from game mechanics doc
		out("[color=yellow]warning: you pushed straight to main. Work should go on a feature branch and reach main through a pull request.[/color]")
	else:
		out("create a pull request here: [color=#6cb6ff][u]pull request[/u][/color]")

func git_log() -> void:
	var commits: Array = branches[current_branch]
	if commits.is_empty():
		out("your current branch '%s' does not have any commits yet" % esc(current_branch))
		return
	var pushed: int = remote.get(current_branch, 0)
	# index backwards so the newest commit prints first, like real git.
	for idx in range(commits.size() - 1, -1, -1):
		var c: Dictionary = commits[idx]
		# commits beyond the pushed count only exist on this computer.
		var tag := "" if idx < pushed else " [color=gray](not pushed)[/color]"
		out("[color=yellow]%s[/color] %s%s" % [c.id, esc(c.message), tag])

func git_diff(args: PackedStringArray) -> void:
	# plain diff shows unstaged files, --staged (or --cached) shows staged ones
	var show_staged := args.has("--staged") or args.has("--cached")
	var files: Array[String] = staged if show_staged else changed
	if files.is_empty():
		if not show_staged and not staged.is_empty():
			out("[color=gray]no unstaged changes, try git diff --staged[/color]")
		return
	for file in files:
		diff_file(file)

## prints one file's changes, red for removed lines and green for added
func diff_file(file: String) -> void:
	var before: Array = base.get(file, [])
	var after: Array = working.get(file, [])
	out("[b]diff --git a/%s b/%s[/b]" % [esc(file), esc(file)])
	# compares line by line
	for i in range(maxi(before.size(), after.size())):
		var has_old := i < before.size()
		var has_new := i < after.size()
		if has_old and has_new and before[i] == after[i]:
			out("[color=gray]  %s[/color]" % esc(before[i]))
		else:
			if has_old:
				out("[color=red]- %s[/color]" % esc(before[i]))
			if has_new:
				out("[color=green]+ %s[/color]" % esc(after[i]))
