class_name ContainerStorage extends Storage

func refresh_displays(new_items : Array[StoredItem]) -> void:
	Signals.container_updated.emit(new_items)
