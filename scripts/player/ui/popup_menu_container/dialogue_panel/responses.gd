extends VBoxContainer

var current_responses : Array[Dictionary]

func generate_responses(responses : Array[Dictionary]) -> void:
	current_responses = responses
	for response_data in responses:
		var response = Button.new()
		response.text = response_data["text"]
		var effects : Dictionary = response_data.get("effects", {})
		var next : int = response_data.get("next")
		response.pressed.connect(response_selected.bind(effects, next))
		add_child(response)

func conversation_transition() -> void:
	var next = Button.new()
	next.text = "Next"
	next.pressed.connect(response_selected.bind({}, -1))
	add_child(next)

func remove_responses() -> void:
	for response in get_children():
		response.queue_free()

func response_selected(effects : Dictionary, next : int) -> void:
	Signals.response_data.emit(effects, next)
