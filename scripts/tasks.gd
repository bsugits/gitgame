extends PanelContainer
## task list for the notes screen in the figma, one checkbox per task.
## rows are built from TASKS, so edit the list to change what shows.

const TASKS := [
	"Move to 'basket-button' branch",
	"Modify the button",
	"Stage your changes",
	"Create a clear commit message",
	"Submit a pull request for review"
]

const TEXT_COLOUR := Color(0.11, 0.16, 0.23)
const FONT_SIZE := 16

@onready var grid: GridContainer = $Margin/Scroll/Grid

func _ready() -> void:
	var bold := SystemFont.new()
	bold.font_weight = 700
	# each row is a checkbox then the task text
	grid.columns = 2
	for task in TASKS:
		var label := make_label(task, bold, true)
		var box := CheckBox.new()
		# fade the task out once it's ticked
		box.toggled.connect(func(on: bool): label.modulate.a = 0.4 if on else 1.0)
		grid.add_child(box)
		grid.add_child(label)

## makes one text cell, font is null for normal weight
func make_label(text: String, font: Font, wrapping: bool) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_color_override("font_color", TEXT_COLOUR)
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	if font:
		label.add_theme_font_override("font", font)
	if wrapping:
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label
