class_name InventorySlotArray extends ItemSlotArray

func _ready() -> void:
	super()
	Signals.inventory_updated.connect(update)
	for index in range(item_slots.size()):
		var slot : ItemSlot = item_slots[index]
		slot.updated.connect(update_inventory.bind(index))

func update_inventory(item : StoredItem, index : int) -> void:
	print("notifying inventory of slot update")
	Signals.inventory_slot_updated.emit(item, index)
