class_name Storage extends Resource

enum {NONE = -1, ITEM_NOT_STORED = 0, ITEM_STORED = 1}

@export var storage_id : String
@export var items : Array[StoredItem]

func _init(size : int = 0) -> void:
	items.assign(generate_array(size))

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

func update_index(item : StoredItem, index : int, target_storage_id : String) -> void:
	if storage_id != target_storage_id: return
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

func take_item(target_item : StoredItem) -> bool:
	if !has_item(target_item): return false
	var amount_taken : int = 0
	for i in range(items.size()):
		var storage_item : StoredItem = items[i]
		if !storage_item.is_same_type_as(target_item): continue
		
		var amount_to_take : int = target_item.amount - amount_taken
		if amount_to_take >= storage_item.amount:
			amount_taken += storage_item.amount
			items[i] = null
		else:
			storage_item.amount -= amount_to_take
			break
	
	refresh_displays(items)
	return true

func has_item(target_item : StoredItem) -> bool:
	var item_count : int = how_many(target_item)
	if item_count >= target_item.amount: return true
	else: return false

func how_many(target_item : StoredItem) -> int:
	var item_count : int = 0
	for storage_item in items:
		if !storage_item.is_same_type_as(target_item): continue
		item_count += storage_item.amount
	return item_count

func peek_item(index : int) -> StoredItem: 
	return items[index]

func serialize() -> Dictionary:
	var items_serialized : Array[Dictionary]
	for item in items:
		if item:
			items_serialized.append(item.serialize())
		else:
			items_serialized.append({})
	return {
		"storage_id" : storage_id,
		"items": items_serialized
	}

func deserialize(data : Dictionary) -> void:
	storage_id = data["storage_id"]
	var new_items : Array[StoredItem]
	for dict in data["items"]:
		if dict:
			new_items.append(StoredItem.deserialize(dict))
		else:
			new_items.append(null)
	items = new_items
	refresh_displays(new_items)

func refresh_displays(new_items : Array[StoredItem]) -> void:
	Signals.storage_updated.emit(new_items, storage_id)
