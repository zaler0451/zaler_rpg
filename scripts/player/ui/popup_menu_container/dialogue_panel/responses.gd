extends VBoxContainer

var current_responses : Array[Dictionary]

func generate(responses : Array[Dictionary]) -> void:
	current_responses = responses
	for response_data in responses:
		var response = Button.new()
		response.text = response_data["text"]
		response.pressed.connect(response_selected.bind(response_data))
		add_child(response)

func add(display_text : String, next_line : int) -> void:
	var next = Button.new()
	next.text = display_text
	next.pressed.connect(response_selected.bind({"next_line" : next_line}))
	add_child(next)

func clear() -> void:
	for response in get_children():
		response.queue_free()

func response_selected(response_data : Dictionary) -> void:
	Signals.response_data.emit(response_data)
