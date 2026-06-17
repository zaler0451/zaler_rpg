class_name Player extends Node3D

const INVENTORY_SIZE : int = 8

@onready var body : CharacterBody3D = $body
@onready var inventory : InventoryStorage = InventoryStorage.new(INVENTORY_SIZE)

func _ready() -> void:
	Signals.inventory_slot_updated.connect(inventory.update_index)

func item_get(item : StoredItem) -> bool:
	return inventory.add_item(item)

func serialize() -> Dictionary:
	return {
		"body" : body.serialize(),
		"storage" : inventory.serialize()
	}

func deserialize(data : Dictionary) -> void:
	body.deserialize(data["body"])
	inventory.deserialize(data["storage"])
