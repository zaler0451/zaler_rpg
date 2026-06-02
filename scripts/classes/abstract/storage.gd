@abstract
class_name Storage extends Resource

enum {NONE = -1, ITEM_NOT_STORED = 0, ITEM_STORED = 1}

@export var items : Array[StoredItem]

func _init(size : int = 0) -> void:
	items.assign(generate_array(size))
	print(items.size())

func generate_array(size : int) -> Array[StoredItem]:
	var null_array : Array[StoredItem] = []
	null_array.resize(size)
	return null_array

func get_size() -> int:
	return items.size()

func resize(new_size : int) -> bool:
	if new_size < items.size():
		var item_count : int = items.filter(func(item): return !!item).size()
		items = items.slice(0, item_count)
		return false
	else:
		var new_array : Array[StoredItem] = generate_array(new_size)
		var index : int = 0
		for item in items:
			new_array[index] = item
			index += 1
		return true

func update_index(item : StoredItem, index : int) -> void:
	print("updating items in storage")
	items[index] = item
	refresh_displays(items)

func add_item(new_item : StoredItem) -> bool:
	if !new_item.amount: return ITEM_NOT_STORED
	
	var first_empty_space : int = NONE
	var type_matching_space : int = NONE
	
	for index : int in range(items.size()):
		var item : StoredItem = items[index]
		if !item && first_empty_space == NONE:
			first_empty_space = index
		if item && item.display_name == new_item.display_name:
			type_matching_space = index
		index += 1
	
	if type_matching_space != NONE:
		items[type_matching_space].amount += new_item.amount
	elif first_empty_space != NONE:
		items[first_empty_space] = new_item
	else:
		return ITEM_NOT_STORED
	
	refresh_displays(items)
	return ITEM_STORED

func peek_item(index : int) -> StoredItem: 
	return items[index]

@abstract func refresh_displays(new_items : Array[StoredItem]) -> void



'''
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
'''
