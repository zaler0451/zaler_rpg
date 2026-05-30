@abstract
class_name PauseMenu extends GenericMenu

static var cur_menu : GenericMenu = null

func open() -> void:
	if !cur_menu:
		super()
		get_tree().paused = true
		cur_menu = self
	else:
		cur_menu.swap(self)

func close() -> void:
	super()
	get_tree().paused = false
	cur_menu = null

func swap(new_menu : GenericMenu) -> void:
	visible = false
	new_menu.visible = true
	cur_menu = new_menu
