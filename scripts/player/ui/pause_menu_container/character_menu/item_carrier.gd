extends ItemSlot

var player : Player

func _ready() -> void:
	Signals.menu_closed.connect(clear_contents)
	player = await Globals.player()

func clear_contents() -> void:
	if item && player.inventory.add_item(item):
		update(null)
	else:
		Signals.item_dropped.emit()
