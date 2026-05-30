extends Node

func use_usable(inventory : Node, usable : Usable):
	if usable is Interactable: usable.activate()
	if usable is Pickup: pick_up(inventory, usable)

func pick_up(inventory : Node, usable : Usable) -> void:
	if inventory.add_items(usable):
		usable.delete()
		inventory.print_items()
	else:
		Signals.inv_full.emit(usable.display_name)
