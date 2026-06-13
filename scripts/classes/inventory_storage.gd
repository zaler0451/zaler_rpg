class_name InventoryStorage extends Storage

func refresh_displays(new_items : Array[StoredItem]) -> void:
	Signals.inventory_updated.emit(new_items)
