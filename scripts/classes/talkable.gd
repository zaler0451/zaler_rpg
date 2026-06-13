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

func serialize() -> Dictionary:
	var data : Dictionary = super()
	data.merge({
		"display_name" : display_name,
		"dialogue" : dialogue.resource_path,
		"portrait" : portrait.resource_path,
		"state" : state
	})
	return data

func deserialize(data : Dictionary) -> void:
	super(data)
	display_name = data["display_name"]
	dialogue = load(data["dialogue"])
	portrait = load(data["portrait"])
	state.assign(data["state"])
