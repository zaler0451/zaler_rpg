class_name Player extends Node3D

const INVENTORY_SIZE : int = 8
const EQUIPMENT_SLOT_COUNT : int = 7

@onready var body : CharacterBody3D = $body
@onready var inventory : Storage = Storage.new(INVENTORY_SIZE)
@onready var equipment : Storage = Storage.new(EQUIPMENT_SLOT_COUNT)
@onready var stats : Statistics = Statistics.new(equipment, {
	"suave" : 1,
	"savvy" : 2,
	"sharp" : 3
})

func _ready() -> void:
	inventory.storage_id = "player_inventory"
	Signals.storage_slot_updated.connect(inventory.update_index)
	equipment.storage_id = "player_equipment"
	Signals.storage_slot_updated.connect(equipment.update_index)

func item_get(item : StoredItem) -> bool:
	return inventory.add_item(item)

func serialize() -> Dictionary:
	return {
		"body" : body.serialize(),
		"inventory" : inventory.serialize(),
		"equipment" : equipment.serialize(),
		"stats" : stats.serialize()
	}

func deserialize(data : Dictionary) -> void:
	body.deserialize(data["body"])
	inventory.deserialize(data["inventory"])
	equipment.deserialize(data["equipment"])
	stats.deserialize(equipment, data["stats"])
