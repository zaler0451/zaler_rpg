@abstract
class_name ExclusiveMenu extends GenericMenu

var player_body : CharacterBody3D

func _ready() -> void:
	super()
	await get_tree().process_frame
	player_body = Globals.player(self).body

func open() -> void:
	if !cur_menu:
		player_body.process_mode = Node.PROCESS_MODE_DISABLED
		super()

func close() -> void:
	player_body.process_mode = Node.PROCESS_MODE_PAUSABLE
	super()
