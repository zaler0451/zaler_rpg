class_name ContainerStorage extends Storage

func refresh_displays(new_items : Array[StoredItem]) -> void:
	Signals.container_updated.emit(new_items)

static func deserialize(data : Dictionary) -> ContainerStorage:
	var storage : ContainerStorage = ContainerStorage.new(data["size"])
	for dict in data:
		if dict:
			storage.items.append(StoredItem.deserialize(dict))
		else:
			storage.items.append(null)
	return storage
