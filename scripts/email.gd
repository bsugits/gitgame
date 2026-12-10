extends PanelContainer
## email app, default email is boss example email.

@export var sender := "The Boss"
@export var subject := "URGENT(ish) crap styling"
@export_multiline var body := """Good morning team.

I HATE the styling for the 'add to basket' button! Whoever made this needs to read a book on CSS... JEEZ LOUISE!

Can you create a new button for our site. You need to follow our git workflow to make this change:
  • create or switch to a feature branch
  • make the required changes
  • stage your changes
  • write a clear commit message
  • submit a pull request for review

Remember you can only communicate through git commits, pull requests and reviews.

Kind regards, The Boss."""
# leave empty to hide the deadline badge
@export var deadline := "17:00"

@onready var from_label: Label = $Margin/VBox/From
@onready var subject_label: Label = $Margin/VBox/Subject
@onready var body_label: RichTextLabel = $Margin/VBox/Body
@onready var deadline_label: Label = $Margin/VBox/Footer/Deadline

func _ready() -> void:
	from_label.text = "From: %s" % sender
	subject_label.text = "Subject: %s" % subject
	body_label.text = body
	deadline_label.text = "Deadline: %s" % deadline
	deadline_label.visible = deadline != ""
