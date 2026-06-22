class_name StoredItem extends Resource

@export var display_name : String
@export var scene : String
@export var amount : int
@export var max_amount : int
@export var icon : Texture2D
@export var tags : Array[String]

func _init(d: String = "", s: String = "", a: int = 0, m : int = 0, i : Texture2D = null, t : Array[String] = []) -> void:
	display_name = d
	scene = s
	amount = a
	max_amount = m
	icon = i
	tags = t

func copy() -> StoredItem:
	return StoredItem.new(display_name, scene, amount, max_amount, icon, tags)

func is_same_type_as(item : StoredItem) -> bool:
	return  (
			 display_name == item.display_name and 
			 scene == item.scene and
			 max_amount == item.max_amount and
			 icon == item.icon and 
			 tags == item.tags
			)

func serialize() -> Dictionary:
	return {
		"display_name" : display_name,
		"scene" : scene,
		"amount" : amount,
		"max_amount" : max_amount,
		"icon" : icon.resource_path,
		"tags" : tags
	}

static func deserialize(data : Dictionary) -> StoredItem:
	return StoredItem.new(
		data["display_name"],
		data["scene"],
		data["amount"],
		data["max_amount"],
		load(data["icon"]),
		data["tags"]
	)
