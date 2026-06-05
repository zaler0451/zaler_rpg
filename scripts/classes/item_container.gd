class_name ItemContainer extends Interactable

@export var size : int = 4
@export var display_name : String
@export var items : ContainerStorage

func _ready() -> void:
	super()
	if !items:
		items = ContainerStorage.new(size)

func activate() -> void:
	Signals.container_opened.emit(items)

func usage_message() -> String:
	return "(E): Open " + display_name
