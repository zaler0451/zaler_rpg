class_name Response extends Button

var response_data : Dictionary

func init(rd : Dictionary) -> Response:
	response_data = rd
	return self

func _ready() -> void:
	pressed.connect(selected)
	update()

func selected() -> void:
	Signals.response_data.emit(response_data)

func update() -> void:
	var response_text : String = response_data.get("text", "")
	var challenge_text : String = get_challenge_text()
	text = challenge_text + response_text

#TODO
func get_challenge_text() -> String:
	var challenges : Dictionary = response_data.get("challenges", {})
	return ""
