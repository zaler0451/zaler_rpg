@abstract
class_name ItemSlotArray extends Control

var item_slots : Array[ItemSlot]

func _ready() -> void:
	item_slots.assign(get_children())

func update(items : Array[StoredItem]) -> void:
	for i in range(items.size()):
		item_slots[i].update_slot(items[i])
