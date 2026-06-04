extends ItemSlot

func _ready() -> void:
	Signals.menu_closed.connect(clear_contents)

func clear_contents() -> void:
	if item && Globals.player(self).item_get(item):
		update(null)
	else:
		Signals.item_dropped.emit()
