extends ExclusiveMenu

@onready var responses : VBoxContainer = $responses_container/responses
@onready var portrait : TextureRect = $portrait_container/portrait_icon
@onready var text : RichTextLabel = $text_container/text
@onready var display_name : RichTextLabel = $name_container/name
@onready var end_dialogue_button : Button = $end_dialogue_button

enum {state_loc, operator_loc, value_loc}

var conversation : Dictionary
var conversations : Array[Dictionary]
var partner : Talkable

const END : int = -1

func _ready():
	super()
	Signals.start_dialogue.connect(dialogue)
	
	await get_tree().process_frame
	end_dialogue_button.visible = false

func dialogue(talkable : Talkable):
	if talkable == null: return
	
	partner = talkable
	conversations.assign(partner.dialogue.get_conversations())
	var filtered_conversations = conversations.filter(func(convo): return check_conditions(convo))
	if !filtered_conversations.is_empty():
		conversation = filtered_conversations.front()
		
		toggle()
		
		portrait.texture = partner.portrait
		display_name.text = partner.display_name
		
		while true:
			await display_conversation()
			apply_effects(conversation)
			var next : Dictionary = conversations.get(conversation.get("next_conversation", END))
			while true:
				if check_conditions(next): break
				next = conversations.get(next.get("next_conversation", END))
			if !next: break
			conversation = next
		
		#end_dialogue_button.visible = true
		#await Signals.end_dialogue
		#end_dialogue_button.visible = false
		
		toggle()

func display_conversation() -> void:
	var lines : Dictionary = conversation["lines"]
	var line : Dictionary = lines[0]
	while true:
		if !display_line(line):
			line = lines[line.get("next_line")]
			continue

		var response_data : Dictionary = await Signals.response_data
		apply_effects(response_data)
		responses.clear()
		
		var next_line : int = response_data["next_line"]
		if next_line == END: break
		line = lines[next_line]

func display_line(line : Dictionary) -> bool:
	if !check_conditions(line): return false
	display_responses(line)
	text.text = line["text"]
	apply_effects(line)
	visible = true
	return true

# display responses to current line
func display_responses(line : Dictionary) -> void:
	var raw_responses = line.get("responses", null)
	var next_line : int = line.get("next_line", END)
	if raw_responses:
		var response_list : Array[Dictionary]
		response_list.assign(raw_responses)
		response_list = response_list.filter(func(response): return check_conditions(response))
		responses.generate(response_list)
	elif !next_valid_conversation():
		responses.add("End Dialogue", next_line)
	else:
		responses.add("Next", next_line)


func next_conversation(dict : Dictionary = conversation) -> Dictionary:
	var next_conversation_index : int = dict.get("next_conversation", END)
	return conversations.get(next_conversation_index) if next_conversation_index != END else {}
	
func next_valid_conversation(dict : Dictionary = conversation) -> Dictionary:
	var current : Dictionary = dict
	while true:
		var next : Dictionary = next_conversation(current)
		if !next: return {}
		elif check_conditions(next): return next
		else: current = next
	return {} # unreachable return to silence false positive


# check if conditions of dictionary are met
func check_conditions(dict : Dictionary) -> bool:
	var conditions : Dictionary = dict.get("conditions", {})
	for state_condition in conditions.get("state", {}):
		var state : int = partner.state[state_condition[state_loc]]
		var comparator : Callable = state_condition[operator_loc]
		var value : int = state_condition[value_loc]
		if !comparator.call(state, value):
			return false
	return true

func apply_effects(dict : Dictionary) -> void:
	var effects : Dictionary = dict.get("effects", {})
	for state_effect in effects.get("state", {}):
		var state : String = state_effect[state_loc]
		var operator : String = state_effect[operator_loc]
		var value : int = state_effect[value_loc]
		if operator == "set":
			partner.state[state] = value
		if operator == "mod":
			var state_val : int = partner.state[state]
			partner.state[state] = state_val + value
