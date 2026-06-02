class_name ContainerSlotArray extends ItemSlotArray

var container_storage : ContainerStorage

func _ready() -> void:
	super()
	Signals.container_updated.connect(update)
	for index in range(item_slots.size()):
		var slot : ItemSlot = item_slots[index]
		slot.updated.connect(update_container.bind(index))

func open(storage : ContainerStorage) -> void:
	var items : Array[StoredItem] = storage.items
	container_storage = storage
	for index in range(item_slots.size()):
		item_slots[index].update(items[index])

func update_container(item : StoredItem, index : int) -> void:
	container_storage.update_index(item, index)
