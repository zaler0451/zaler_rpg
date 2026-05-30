extends Interactable

@onready var parent = get_parent()

func activate() -> void:
	parent.apply_impulse(Vector3(0, 0.05, 0))

func usage_message() -> String:
	return "(E): Interact with " + parent.name
