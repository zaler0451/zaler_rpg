extends PauseMenu

@onready var save_list : VBoxContainer = $save_container/save_list_margin/save_list
@onready var save_button : Button = $save
@onready var close_button : Button = $close
@onready var load_button : Button = $load

func _ready() -> void:
	super()
	Signals.save_menu_open.connect(toggle)
	close_button.pressed.connect(func():
		Signals.meta_menu_open.emit()
	)
