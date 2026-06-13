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
		"position" : [body.position.x, body.position.y, body.position.z],
		"rotation" : [body.rotation.x, body.rotation.y, body.rotation.z],
		"storage" : inventory.serialize()
	}

func deserialize(data : Dictionary) -> void:
	var data_position : Array[float]
	data_position.assign(data["position"])
	body.position = Vector3(data_position[0], data_position[1], data_position[2])
	var data_rotation : Array[float]
	data_rotation.assign(data["rotation"])
	body.rotation = Vector3(data_rotation[0], data_rotation[1], data_rotation[2])
	inventory.deserialize(data["storage"])
