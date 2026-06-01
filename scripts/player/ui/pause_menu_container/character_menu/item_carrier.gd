extends ItemSlot

func _process(_delta : float) -> void:
	position = get_global_mouse_position() 
	position -= (size * scale) / 2
