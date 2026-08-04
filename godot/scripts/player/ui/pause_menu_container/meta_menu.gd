extends PauseMenu

@onready var resume_button : Button = $resume_button
@onready var save_button : Button = $save_button

func _ready() -> void:
	super()
	Signals.meta_menu_open.connect(toggle)
	resume_button.pressed.connect(toggle)
	save_button.pressed.connect(func():
		Signals.save_menu_open.emit()
	)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("open_meta_menu"): 
		toggle()
