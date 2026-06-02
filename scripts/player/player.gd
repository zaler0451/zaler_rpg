extends Node3D

const INVENTORY_SIZE : int = 8

@onready var body : CharacterBody3D = $body
@onready var inventory : InventoryStorage = InventoryStorage.new(INVENTORY_SIZE)

var usable : Usable = null

func _ready() -> void:
	Signals.inventory_slot_updated.connect(inventory.update_index)

func _physics_process(_delta: float) -> void:
	usable = body.camera.look_and_get_usable(body)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("use"): 
		body.camera.use(usable, inventory)
