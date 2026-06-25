class_name ItemContainer extends Interactable

@export var size : int = 4
@export var display_name : String
@export var storage : Storage

func _ready() -> void:
	super()
	if !storage:
		storage = Storage.new(size)
	Signals.storage_slot_updated.connect(storage.update_index)

func activate() -> void:
	Signals.container_opened.emit(storage)

func usage_message() -> String:
	return "(E): Open " + display_name

func serialize() -> Dictionary:
	var data : Dictionary = super()
	data.merge({
		"size" : size,
		"display_name" : display_name,
		"storage" : storage.serialize()
	})
	return data

func deserialize(data : Dictionary) -> void:
	super(data)
	size = data["size"]
	storage = Storage.new(size)
	storage.deserialize(data["storage"])
	display_name = data["display_name"]
