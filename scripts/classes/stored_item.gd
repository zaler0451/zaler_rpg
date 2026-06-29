class_name StoredItem extends Resource

@export var display_name : String
@export var scene : String
@export var amount : int
@export var max_amount : int
@export var icon : Texture2D
@export var tags : Array[String]
@export var components : Array[Component]

static func from_path(path : String, instance_amount : int = 0) -> StoredItem:
	var item : PackedScene = load(path)
	if item && item.instantiate() is Pickup:
		var stored_item : StoredItem = item.stored_item.copy()
		item.queue_free()
		stored_item.amount = instance_amount
		return stored_item
	else:
		return null

func _init(d: String = "", s: String = "", a: int = 0, m : int = 0, i : Texture2D = null, t : Array = [], c : Array = []) -> void:
	display_name = d
	scene = s
	amount = a
	max_amount = m
	icon = i
	tags.assign(t)
	components.assign(c)

func copy() -> StoredItem:
	return StoredItem.new(display_name, scene, amount, max_amount, icon, tags, components)

func is_same_type_as(item : StoredItem) -> bool:
	return  (
			 display_name == item.display_name and 
			 scene == item.scene and
			 max_amount == item.max_amount and
			 icon == item.icon and 
			 tags == item.tags and
			 components == item.components
			)

func has_component(component_name : String) -> bool:
	for component in components:
		if component.get_script().get_global_name() == component_name:
			return true
	return false

func get_component(component_name : String) -> Component:
	for component in components:
		if component.get_script().get_global_name() == component_name:
			return component
	return null

func serialize() -> Dictionary:
	var component_data : Array[Dictionary]
	for component : Component in components:
		component_data.append(component.serialize())
	return {
		"display_name" : display_name,
		"scene" : scene,
		"amount" : amount,
		"max_amount" : max_amount,
		"icon" : icon.resource_path,
		"tags" : tags,
		"components" : component_data
	}

static func deserialize(data : Dictionary) -> StoredItem:
	var restored_components : Array[Component]
	for component_data : Dictionary in data["components"]:
		var component : Component = load(component_data["path"]).new()
		component.deserialize(component_data)
		restored_components.append(component)
	return StoredItem.new(
		data["display_name"],
		data["scene"],
		data["amount"],
		data["max_amount"],
		load(data["icon"]),
		data["tags"],
		restored_components as Array[Component]
	)
