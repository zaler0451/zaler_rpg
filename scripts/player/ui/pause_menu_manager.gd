extends Control

# inspired by this: https://www.youtube.com/watch?v=fAVetlIROXM

var char_open : bool = false
var meta_open : bool = false
var dialogue_open : bool = false

@onready var char_menu : Control = $char_menu
@onready var meta_menu : VBoxContainer = $meta_menu
@onready var dialogue_panel : Panel = $dialogue_panel

@onready var item_carrier : ItemSlot = $char_menu.item_carrier

var last_mouse_pos : Vector2 

func _ready() -> void:
	char_menu.visible = false
	meta_menu.visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	meta_menu.get_node("resume_button").pressed.connect(handle_meta_menu)
	Signals.dialogue_mouse_lock.connect(handle_dialogue_panel)
	
	await get_tree().process_frame
	last_mouse_pos = get_viewport().get_visible_rect().size / 2

func _process(_delta: float) -> void:
	follow_mouse(item_carrier)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("open_char_menu"): handle_char_menu()
	elif event.is_action_pressed("open_meta_menu"): handle_meta_menu()
	else: return

func handle_char_menu() -> void:
	if !meta_open: char_open = menu_toggle(char_menu, char_open)
	update_cursor()

func handle_meta_menu() -> void:
	if char_open: char_open = menu_toggle(char_menu, char_open)
	else: meta_open = menu_toggle(meta_menu, meta_open)
	update_cursor()

func handle_dialogue_panel(open : bool) -> void:
	dialogue_open = open
	update_cursor()

func menu_toggle(menu : Control, menu_state : bool) -> bool:
	menu.visible = !menu_state
	get_tree().paused = !menu_state
	return !menu_state

func follow_mouse(follower : Control) -> void:
	follower.position = get_global_mouse_position() 
	follower.position -= (follower.size * follower.scale) / 2

func update_cursor() -> void:
	if char_open && item_carrier.item: Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	elif char_open || meta_open || dialogue_open: 
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		get_viewport().warp_mouse(last_mouse_pos)
	else: 
		last_mouse_pos = get_viewport().get_mouse_position()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
