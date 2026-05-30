class_name Inventory extends Node

enum {NONE = -1, ITEM_NOT_STORED = 0, ITEM_STORED = 1}

var item_slots : Array[ItemSlot]

func _ready() -> void:
	item_slots.assign(get_children())#.filter(func(node): node is ItemSlot))

func print_items() -> void:
	print("----------------")
	print("Inventory:")
	for slot in item_slots:
		if slot.has_item():
			var item = slot.item
			var attributes = [item.display_name, item.scene, item.amount, item.max_amount, item.icon]
			print(" ".join(attributes))
		else: print("empty")
	print("----------------")

func add_items(pickup : Pickup) -> bool:
	if !pickup.amount: return ITEM_NOT_STORED
	
	var first_empty_slot : int = NONE
	var type_matching_slot : int = NONE
	
	var index : int = 0
	for slot in item_slots:
		if !slot.has_item() && first_empty_slot == NONE:
			first_empty_slot = index
		if slot.has_item() && slot.item.display_name == pickup.display_name:
			type_matching_slot = index
		index += 1
	
	if type_matching_slot != NONE:
		var slot : ItemSlot = item_slots[type_matching_slot]
		slot.item.amount += pickup.amount
		slot.display_item()
		return ITEM_STORED
	if first_empty_slot != NONE:
		var new_item : StoredItem = StoredItem.new().construct(pickup.display_name, pickup.scene, pickup.amount, pickup.max_amount, pickup.icon)
		item_slots[first_empty_slot].update(new_item)
		return ITEM_STORED
	
	return ITEM_NOT_STORED

func take_item_stack(name_or_index) -> StoredItem:
	var index = name_or_index
	
	if type_string(name_or_index) == "String":
		index = 0
		for slot in item_slots:
			if slot.has_item() && slot.item.display_name == name_or_index:
				break
			index += 1
		if index == item_slots.size():
			return null
	
	var slot = item_slots[index]
	var old_item = slot.item
	slot.update(null)
	return old_item

func take_items(name_or_index, amount : int) -> StoredItem:
	var index : int = name_or_index
	
	if type_string(name_or_index) == "String":
		index = 0
		for slot in item_slots:
			if slot.has_item() && slot.item.display_name == name_or_index:
				break
			index += 1
		if index == item_slots.size():
			return null
	
	var slot = item_slots[index]
	var stack = slot.item
	if stack.amount < amount:
		return null
	elif stack.amount == amount:
		return take_item_stack(index)
	else: #stack.amount > amount
		var new_stack = stack.duplicate(true)
		stack.amount = stack.amount - amount
		slot.display_item()
		new_stack.amount = amount
		return new_stack

func peek_item(index : int) -> StoredItem: 
	return item_slots[index].item
