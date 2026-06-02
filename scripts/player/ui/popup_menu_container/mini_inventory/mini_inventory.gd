extends ExclusiveMenu

@onready var inventory : InventorySlotArray = $item_slots/inventory
@onready var container : ContainerSlotArray = $item_slots/container

func _ready() -> void:
	super()
	Signals.container_opened.connect(open_container_menu)
	container.visible = false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("open_mini_inventory"): 
		toggle()

func close() -> void:
	super()
	container.visible = false

func open_container_menu(container_storage : ContainerStorage):
	container.visible = true
	container.open(container_storage)
	open()
