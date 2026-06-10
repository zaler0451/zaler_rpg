extends Button

var screenshot_texture : TextureRect
var name_label : RichTextLabel
var date_label : RichTextLabel
var delete_button : Button

func _ready() -> void:
	screenshot_texture = $screenshot_container/screenshot_texture
	name_label = $metadata/name_container/name
	date_label = $metadata/date_container/date
	delete_button = $delete
	
	pressed.connect(func(): 
		Signals.save_listing_clicked.emit(self)
	)
	delete_button.pressed.connect(func():
		Signals.save_listing_deleted.emit(name_label.text)
	)
