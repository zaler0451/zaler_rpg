extends PauseMenu

func _ready() -> void:
	super()
	$"resume_button".pressed.connect(toggle)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("open_meta_menu"): 
		toggle()
