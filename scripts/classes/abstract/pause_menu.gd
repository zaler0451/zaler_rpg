@abstract
class_name PauseMenu extends Menu

func open() -> void:
	super()
	get_tree().paused = true

func close() -> void:
	super()
	get_tree().paused = false
