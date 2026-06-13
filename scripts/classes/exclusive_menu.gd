@abstract
class_name ExclusiveMenu extends GenericMenu

var player_body : CharacterBody3D

func open() -> void:
	if !cur_menu:
		Signals.player_move_enabled.emit(false)
		super()

func close() -> void:
	Signals.player_move_enabled.emit(true)
	super()
