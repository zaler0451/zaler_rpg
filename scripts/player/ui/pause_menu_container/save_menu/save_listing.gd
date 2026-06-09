extends Button

@onready var screenshot_texture : TextureRect = $screenshot_container/screenshot_texture
@onready var name_label : RichTextLabel = $metadata/name_container/name
@onready var date_label : RichTextLabel = $metadata/date_container/date
@onready var delete_button : Button = $delete

func _ready() -> void:
	pressed.connect(func(): 
		Signals.save_listing_clicked.emit(self)
	)
	delete_button.pressed.connect(func():
		Signals.save_listing_deleted.emit(name_label.text)
	)
