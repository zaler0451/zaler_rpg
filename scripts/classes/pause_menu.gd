@abstract
class_name PauseMenu extends GenericMenu

func open() -> void:
	if !cur_menu:
		Signals.pause_menu_opened.emit()
		super()
		get_tree().paused = true
	elif cur_menu is PauseMenu:
		cur_menu.swap(self)

func close() -> void:
	super()
	get_tree().paused = false

func swap(new_menu : GenericMenu) -> void:
	visible = false
	new_menu.visible = true
	cur_menu = new_menu
