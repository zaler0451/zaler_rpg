extends VBoxContainer

var current_responses : Array[Dictionary]

var packed_response : PackedScene = preload("res://scenes/ui/response.tscn")

func generate(responses : Array[Dictionary]) -> void:
	current_responses = responses
	for response_data in responses:
		var response : Response = packed_response.instantiate().init(response_data)
		add_child(response)

func add(display_text : String, next_line : int) -> void:
	var next = packed_response.instantiate().init({
		"text" : display_text,
		"next_line" : next_line
	})
	add_child(next)

func clear() -> void:
	for response in get_children():
		response.queue_free()
