extends Node3D

@onready var body : CharacterBody3D = $body
@onready var inventory : GridContainer = $ui.pause_menu.char_menu.item_slots.inventory

var usable : Usable = null

func _physics_process(_delta: float) -> void:
	usable = body.camera.look_and_get_usable(body)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("use"): 
		body.camera.use(usable, inventory)
