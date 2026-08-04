@abstract
class_name ExclusiveMenu extends GenericMenu

var player : Player

func _ready() -> void:
	super()
	player = await Globals.player()

func open() -> void:
	if !cur_menu:
		player.body.process_mode = Node.PROCESS_MODE_DISABLED
		super()

func close() -> void:
	player.body.process_mode = Node.PROCESS_MODE_PAUSABLE
	super()
