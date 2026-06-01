@abstract
class_name ExclusiveMenu extends GenericMenu

static var is_open : bool = false

var player_body : CharacterBody3D

func _ready() -> void:
	super()
	await get_tree().process_frame
	player_body = Globals.player(self).body

func open() -> void:
	if !is_open:
		is_open = true
		player_body.process_mode = Node.PROCESS_MODE_DISABLED
		super()

func close() -> void:
	is_open = false
	player_body.process_mode = Node.PROCESS_MODE_PAUSABLE
	super()
