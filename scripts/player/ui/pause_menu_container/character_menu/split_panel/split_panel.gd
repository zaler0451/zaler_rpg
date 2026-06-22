extends Panel

@onready var amount_slider : HSlider = $amount_slider
@onready var amount_field : LineEdit = $amount_field
@onready var cancel : Button = $cancel
@onready var confirm : Button = $confirm

var dragging : bool = false
var cur_field_text : String = ""

var inv_slot : ItemSlot
var carrier : ItemSlot

signal closed

func _ready() -> void:
	close()
	cancel.pressed.connect(close)
	confirm.pressed.connect(split_stack)
	amount_slider.value_changed.connect(sync_amount_field)
	amount_field.text_changed.connect(sanitize_amount_field)
	amount_field.text_submitted.connect(update_amount)

func sync_amount_field(value : float):
	amount_field.text = str(int(value))

func sanitize_amount_field(new_text : String):
	for character in new_text:
		if character not in str(range(10)):
			amount_field.text = cur_field_text
			return
	cur_field_text = new_text

func update_amount(new_text : String):
	var amount : int = int(new_text)
	var max_amount : int = int(amount_slider.max_value)
	if amount > max_amount:
		amount_slider.value = max_amount
		amount_field.text = str(max_amount)
	elif amount < 1:
		amount_slider.value = 1
		amount_field.text = "1"
	else:
		amount_slider.value = amount

func open(stack_slot : ItemSlot, item_carrier : ItemSlot) -> void:
	inv_slot = stack_slot
	carrier = item_carrier
	var stack = stack_slot.item
	amount_slider.max_value = stack.amount
	amount_slider.tick_count = stack.amount
	amount_slider.value = 1
	amount_field.text = "1"
	self.visible = true

func close() -> void:
	self.visible = false
	closed.emit()

func split_stack() -> void:
	var new_stack_size : int = int(amount_slider.value)
	if new_stack_size != int(amount_field.text):
		update_amount(amount_field.text)
		return
	carrier.update(inv_slot.take(new_stack_size))
	close()
	
