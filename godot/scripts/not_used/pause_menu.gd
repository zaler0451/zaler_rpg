class_name _PauseMenu extends Control

# inspired by this: https://www.youtube.com/watch?v=fAVetlIROXM

var paused : bool = false

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func open_or_close_if(action : String) -> bool:
	if Input.is_action_just_pressed(action):
		if paused: 
			resume()
			paused = false
		else: 
			pause()
			paused = true
		return true
	return false

func pause() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().paused = true
	visible = true

func resume() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	get_tree().paused = false
	visible = false
