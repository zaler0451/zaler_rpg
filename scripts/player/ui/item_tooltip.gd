extends PanelContainer

@onready var text_box : RichTextLabel = $item_tooltip_margin/item_tooltip_text

var open : bool = false
var hover_time : float = 0

const HOVER_DELAY : float = 0.75

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	text_box.text = ""
	visible = false
	Signals.menu_closed.connect(clear)

func _process(delta: float) -> void:
	position = get_global_mouse_position() 
	hover_time += delta
	if hover_time >= HOVER_DELAY:
		display()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion || event.is_action_pressed("gui_interact"):
		if open: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		hover_time = 0
		clear()

func display() -> void:
	if open: return
	var hovered : Control = get_viewport().gui_get_hovered_control()
	if hovered is ItemSlot:
		if !hovered.item: return
		var item : StoredItem = hovered.item
		text_box.text = item.display_name + get_modifier_text(item)
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		visible = true
		open = true

func clear() -> void:
	if !open: return
	text_box.text = ""
	text_box.reset_size()
	reset_size()
	visible = false
	open = false

func get_modifier_text(item : StoredItem) -> String:
	var modifier_component : StatModifierComponent = item.get_component("StatModifierComponent")
	var modifier_text : String = ""
	if !modifier_component: return modifier_text
	for modifier : StatModifier in modifier_component.modifiers:
		modifier_text += "\n"
		if modifier.set_or_mod == modifier.set_mod.MOD:
			modifier_text += "+" if modifier.modifier >= 0 else ""
			modifier_text += str(modifier.modifier) + " " + modifier.statistic
		else:
			modifier_text += modifier.statistic + " = " + str(modifier.modifier)
	return modifier_text
