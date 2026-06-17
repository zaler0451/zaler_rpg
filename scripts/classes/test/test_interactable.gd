extends Interactable

@export var display_name : String = "test_interactable"

func activate() -> void:
	apply_impulse(Vector3(0, 0.05, 0))

func usage_message() -> String:
	return "(E): Interact with " + display_name
