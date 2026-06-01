extends Control

func _on_gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("move_inv_item"):
		print("drop field clicked")
		Signals.drop_field_clicked.emit()
