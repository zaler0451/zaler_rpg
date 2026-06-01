class_name ItemSlot extends ColorRect

var item : StoredItem = null

@onready var icon : TextureRect = $"icon_bounds/icon"
@onready var amount_label : Label  = $amount_label
@onready var name_label : Label = $name_label

@export var whitelist : Array[String]

signal updated

func _on_gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("move_inv_item"):
		if event is InputEventMouseButton and event.double_click:
			Signals.inv_slot_double_clicked.emit(self)
		else:
			Signals.inv_slot_clicked.emit(self)

func update(new_item : StoredItem) -> void:
	update_slot(new_item)
	updated.emit(item)
	print("Slot " + name + " has item " + str(new_item))

func update_slot(new_item : StoredItem) -> void:
	item = new_item
	display_item()

func display_item() -> void:
	icon.texture = item.icon if item else null
	amount_label.text = str(item.amount) if item else ""
	name_label.text = item.display_name if item else ""

func has_item() -> bool: return item != null

func take(take_amount : int = item.amount) -> StoredItem:
	var new_stack : StoredItem = item.copy()
	new_stack.amount = take_amount
	if take_amount == item.amount:
		item = null
	else:
		item.amount -= take_amount
	updated.emit(item)
	display_item()
	return new_stack
