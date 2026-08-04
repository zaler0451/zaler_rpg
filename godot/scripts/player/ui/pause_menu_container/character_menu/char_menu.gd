extends PauseMenu

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("open_char_menu"): 
		toggle()
