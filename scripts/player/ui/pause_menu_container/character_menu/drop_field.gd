extends Control

func _on_gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("gui_interact"):
		Signals.item_dropped.emit()
