class_name StoredItem extends RefCounted

var display_name : String
var scene : String
var amount : int
var max_amount : int
var icon : Texture2D

func construct (d: String, s: String, a: int, m : int, i : Texture2D) -> StoredItem:
	display_name = d
	scene = s
	amount = a
	max_amount = m
	icon = i
	return self

func copy() -> StoredItem:
	return StoredItem.new().construct(display_name, scene, amount, max_amount, icon)

func is_same_type_as(item : StoredItem) -> bool:
	return  (
			 display_name == item.display_name and 
			 scene == item.scene and
			 max_amount == item.max_amount and
			 icon == item.icon
			)
