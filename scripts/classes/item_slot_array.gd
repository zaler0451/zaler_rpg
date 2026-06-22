class_name ItemSlotArray extends Control

@export var target_storage_id : String

var item_slots : Array[ItemSlot]

func _ready() -> void:
	item_slots.assign(get_children())
	Signals.storage_updated.connect(update)
	for index in range(item_slots.size()):
		var slot : ItemSlot = item_slots[index]
		slot.updated.connect(update_storage.bind(index))

func update_storage(item : StoredItem, index : int) -> void:
	Signals.storage_slot_updated.emit(item, index, target_storage_id)

func update(items : Array[StoredItem], storage_id : String) -> void:
	if storage_id != target_storage_id: return
	for i in range(items.size()):
		item_slots[i].update_slot(items[i])

func open(storage : Storage) -> void:
	#if storage.storage_id != target_storage_id: return
	target_storage_id = storage.storage_id
	var items : Array[StoredItem] = storage.items
	for index in range(item_slots.size()):
		item_slots[index].update(items[index])
