class_name Talkable extends Interactable

@export var display_name : String
@export var dialogue : Dialogue
@export var portrait : Texture2D

var state : Dictionary[String, int] = {
	"familiarity": 0,
	"opinion" : 0
}

func activate() -> void:
	Signals.start_dialogue.emit(self)

func usage_message() -> String:
	return "(E): Talk to " + display_name
