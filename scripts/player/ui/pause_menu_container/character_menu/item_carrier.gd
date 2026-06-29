extends ItemSlot

var player : Player

func _ready() -> void:
	Signals.menu_closed.connect(clear_contents)
	await get_tree().process_frame
	player = Globals.player(self)

func clear_contents() -> void:
	if item && player.inventory.add_item(item):
		update(null)
	else:
		Signals.item_dropped.emit()
