extends Button

func _ready() -> void:
	pressed.connect(func() -> void: Signals.end_dialogue.emit())
