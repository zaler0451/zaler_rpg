extends Node

func _ready():
	Signals.tooltip_display.connect(display_tooltip)

func display_tooltip(usage_message : String) -> void:
	self.text = usage_message
