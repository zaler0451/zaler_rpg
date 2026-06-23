@abstract class_name Pickup extends Usable

@export var stored_item : StoredItem

func delete() -> void:
	queue_free()

func serialize() -> Dictionary:
	var data : Dictionary = super()
	data["item"] = stored_item.serialize()
	return data

func deserialize(data : Dictionary) -> void:
	super(data)
	stored_item = StoredItem.deserialize(data["item"])
