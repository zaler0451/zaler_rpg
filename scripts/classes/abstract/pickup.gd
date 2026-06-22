@abstract class_name Pickup extends Usable

@export var display_name : String
@export var scene : String
@export var amount : int
@export var max_amount : int
@export var icon : Texture2D
@export var tags : Array[String]

func delete() -> void:
	queue_free()

func stored_item() -> StoredItem:
	return StoredItem.new(display_name, scene, amount, max_amount, icon, tags)

func serialize() -> Dictionary:
	var data : Dictionary = super()
	data.merge({
		"display_name" : display_name,
		"scene" : scene,
		"amount" : amount,
		"max_amount" : max_amount,
		"icon" : icon.resource_path,
		"tags" : tags
	})
	return data

func deserialize(data : Dictionary) -> void:
	super(data)
	display_name = data["display_name"]
	scene = data["scene"]
	amount = data["amount"]
	max_amount = data["max_amount"]
	icon = load(data["icon"])
	tags = data["tags"]
