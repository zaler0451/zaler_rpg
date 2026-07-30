class_name Player extends Node3D

const INVENTORY_SIZE : int = 8
const EQUIPMENT_SLOT_COUNT : int = 7

var state : Dictionary[String, int] = {}

@onready var body : CharacterBody3D = $body
@onready var inventory : Storage = Storage.new(INVENTORY_SIZE)
@onready var equipment : Storage = Storage.new(EQUIPMENT_SLOT_COUNT)
@onready var stats : Statistics = Statistics.new(equipment, {
	"Suave" : 1,
	"Savvy" : 2,
	"Sharp" : 3
})

func _ready() -> void:
	inventory.storage_id = "player_inventory"
	Signals.storage_slot_updated.connect(inventory.update_index)
	equipment.storage_id = "player_equipment"
	Signals.storage_slot_updated.connect(equipment.update_index)

func get_item_amount(target_item : StoredItem) -> int:
	return inventory.how_many(target_item) + equipment.how_many(target_item)

func serialize() -> Dictionary:
	return {
		"state" : state,
		"body" : body.serialize(),
		"inventory" : inventory.serialize(),
		"equipment" : equipment.serialize(),
		"stats" : stats.serialize()
	}

func deserialize(data : Dictionary) -> void:
	state.assign(data["state"])
	body.deserialize(data["body"])
	inventory.deserialize(data["inventory"])
	equipment.deserialize(data["equipment"])
	stats.deserialize(equipment, data["stats"])
