class_name InventoryStorage extends Storage

func refresh_displays(new_items : Array[StoredItem]) -> void:
	Signals.inventory_updated.emit(new_items)

static func deserialize(data : Dictionary) -> InventoryStorage:
	var storage : InventoryStorage = InventoryStorage.new(data["size"])
	for dict in data:
		if dict:
			storage.items.append(StoredItem.deserialize(dict))
		else:
			storage.items.append(null)
	return storage
