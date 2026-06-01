class_name ItemContainer extends Interactable

@export var size : int
@export var display_name : String

var items : Storage

func _ready() -> void:
	items = Storage.new(size)

func activate() -> void:
	Signals.container_opened.emit(items)

func usage_message() -> String:
	return "(E): Open " + display_name
