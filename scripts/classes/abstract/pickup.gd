@abstract class_name Pickup extends Usable

@export var display_name : String
@export var scene : String
@export var amount : int
@export var max_amount : int
@export var icon : Texture2D

func delete() -> void:
	get_parent().queue_free()
