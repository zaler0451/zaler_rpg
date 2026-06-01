extends _PauseMenu

func _ready() -> void:
	super()
	Signals.meta_menu_open.connect(pause_when_meta_menu)

func _process(_delta: float) -> void:
	open_or_close_if("open_char_menu")

func pause_when_meta_menu(meta_menu_open : bool):
	if meta_menu_open:
		process_mode = Node.PROCESS_MODE_INHERIT
	else:
		process_mode = Node.PROCESS_MODE_ALWAYS
