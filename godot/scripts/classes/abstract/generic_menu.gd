@abstract
class_name GenericMenu extends Control

static var cur_menu : GenericMenu = null

static var last_mouse_pos : Vector2
static var menu_count : int = 0

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
	await get_tree().process_frame
	last_mouse_pos = get_viewport().get_mouse_position()

func toggle() -> void:
	if !visible:
		open()
	else:
		close()

func open() -> void:
	visible = true
	cur_menu = self
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_viewport().warp_mouse(last_mouse_pos)
	menu_count += 1

func close() -> void:
	visible = false
	cur_menu = null
	last_mouse_pos = get_viewport().get_mouse_position()
	menu_count -= 1
	if menu_count <= 0:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	Signals.menu_closed.emit()
