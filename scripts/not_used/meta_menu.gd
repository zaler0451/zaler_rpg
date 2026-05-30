extends PauseMenu

func _ready() -> void:
	super()
	get_node("resume_button").pressed.connect(resume)

func _process(_delta: float) -> void:
	open_or_close_if("open_meta_menu")

func pause() -> void:
	Signals.meta_menu_open.emit(true)
	super()

func resume() -> void:
	Signals.meta_menu_open.emit(false)
	super()
