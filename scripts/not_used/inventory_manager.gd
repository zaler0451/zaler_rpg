extends Node

const SIZE : int = 1

enum {NONE = -1, ITEM_NOT_STORED = 0, ITEM_STORED = 1}

var items : Array[StoredItem]

func _ready(): 
	items.resize(SIZE)

func print_items():
	print("----------------")
	print("Inventory:")
	for item in items:
		if item:
			var attributes = [item.display_name, item.scene, item.amount, item.icon]
			print(" ".join(attributes))
		else: print("empty")
	print("----------------")

func add_items(pickup : Pickup) -> bool:
	if !pickup.amount: return ITEM_NOT_STORED
	
	var first_empty_slot : int = NONE
	var type_matching_slot : int = NONE
	
	var index : int = 0
	for item in items:
		if !item && first_empty_slot == NONE:
			first_empty_slot = index
			continue
		if item && item.display_name == pickup.display_name:
			print("Current item in slot: ", item.display_name)
			print("New item: ", pickup.display_name)
			type_matching_slot = index
		index += 1
	
	if type_matching_slot != NONE:
		items[type_matching_slot].amount += pickup.amount
		Signals.inv_slot_modified.emit(type_matching_slot, items[type_matching_slot])
		return ITEM_STORED
	if first_empty_slot != NONE:
		var new_item : StoredItem = StoredItem.new().construct(pickup.display_name, pickup.scene, pickup.amount, pickup.icon)
		items[first_empty_slot] = new_item
		Signals.inv_slot_modified.emit(first_empty_slot, items[first_empty_slot])
		return ITEM_STORED
	
	return ITEM_NOT_STORED


func take_item_stack(name_or_index) -> StoredItem:
	var index = name_or_index
	
	if type_string(name_or_index) == "String":
		index = 0
		for item in items:
			if item && item.display_name == name_or_index:
				break
			index += 1
		if index == SIZE:
			return null
			
	var item = items[index]
	items[index] = null
	Signals.inv_slot_modified.emit(index, null)
	return item


func take_items(name_or_index, amount : int) -> StoredItem:
	var index : int = name_or_index
	
	if type_string(name_or_index) == "String":
		index = 0
		for item in items:
			if item && item.display_name == name_or_index:
				break
			index += 1
		if index == SIZE:
			return null
	
	var stack = items[index]
	if stack.amount < amount:
		return null
	elif stack.amount == amount:
		return take_item_stack(index)
	else: #stack.amount > amount
		var new_stack = stack.duplicate(true)
		stack.amount = stack.amount - amount
		new_stack.amount = amount
		Signals.inv_slot_modified.emit(index, stack)
		return new_stack


func peek_item(index : int) -> StoredItem: 
	return items[index]
