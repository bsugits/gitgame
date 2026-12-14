extends PanelContainer
## notes app, a cheat sheet of git commands based on the notes screen in the figma.
## rows are built from NOTES, so edit the list to change what shows.

# [command, meaning].
const NOTES := [
	["git status", "To check the repository status."],
	["git branch", "To list existing branches."],
	["git branch <name>", "To create a new branch."],
	["git switch <branch>", "To switch to an existing branch."],
	["git switch -c <branch>", "To create and switch to a new branch."],
	["git checkout <branch>", "An older way to switch branches, same as git switch."],
	["edit <file>", "To open a file to make changes."],
	["git diff", "To view changes made to files."],
	["git add .", "To stage all changes in the current directory."],
	["git diff --staged", "To view staged changes before committing."],
	["git commit -m \"message\"", "To commit changes with a message."],
	["git log", "To view the commit history of the current branch."],
	["git push", "To upload commits to the remote repository."],
	["git push -u origin <branch>", "To push a new branch and set its upstream."],
	["clear", "To clear the terminal screen."],
]

const TEXT_COLOUR := Color(0.11, 0.16, 0.23)
const FONT_SIZE := 16

@onready var grid: GridContainer = $Margin/Scroll/Grid

func _ready() -> void:
	# bold version of the system font for the command column
	var bold := SystemFont.new()
	bold.font_weight = 700
	# grid has 2 columns so command then meaning makes one row
	for entry in NOTES:
		grid.add_child(make_label(entry[0], bold, false))
		grid.add_child(make_label(entry[1], null, true))

## makes one cell, font is null for the normal column
func make_label(text: String, font: Font, wrapping: bool) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_color_override("font_color", TEXT_COLOUR)
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	if font:
		label.add_theme_font_override("font", font)
	if wrapping:
		# meaning column takes the spare space and wraps if the window is narrow
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label
