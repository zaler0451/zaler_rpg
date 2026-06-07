class_name StoredItem extends Resource

@export var display_name : String
@export var scene : String
@export var amount : int
@export var max_amount : int
@export var icon : Texture2D

func _init(d: String = "", s: String = "", a: int = 0, m : int = 0, i : Texture2D = null) -> void:
	display_name = d
	scene = s
	amount = a
	max_amount = m
	icon = i

func copy() -> StoredItem:
	return StoredItem.new(display_name, scene, amount, max_amount, icon)

func is_same_type_as(item : StoredItem) -> bool:
	return  (
			 display_name == item.display_name and 
			 scene == item.scene and
			 max_amount == item.max_amount and
			 icon == item.icon
			)

func serialize() -> Dictionary:
	return {
		"display_name" : display_name,
		"scene" : scene,
		"amount" : amount,
		"max_amount" : max_amount,
		"icon" : icon.resource_path
	}

static func deserialize(data : Dictionary) -> StoredItem:
	return StoredItem.new(
		data["display_name"],
		data["scene"],
		data["amount"],
		data["max_amount"],
		load(data["icon"])
	)
