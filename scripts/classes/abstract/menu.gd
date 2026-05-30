@abstract
class_name Menu extends Control

static var last_mouse_pos : Vector2 

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	last_mouse_pos = get_viewport().get_mouse_position()

func toggle() -> void:
	if visible:
		open()
	else:
		close()

func open() -> void:
	visible = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_viewport().warp_mouse(last_mouse_pos)

func swap(new_menu : Menu) -> void:
	visible = false
	new_menu.visible = true

func close() -> void:
	visible = false
	last_mouse_pos = get_viewport().get_mouse_position()
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
