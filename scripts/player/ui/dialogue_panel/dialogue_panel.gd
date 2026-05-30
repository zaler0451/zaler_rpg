extends Panel

@onready var responses : VBoxContainer = $responses_container/responses
@onready var portrait : TextureRect = $portrait_container/portrait_icon
@onready var text : RichTextLabel = $text_container/text
@onready var display_name : RichTextLabel = $name_container/name
@onready var end_dialogue_button : Button = $end_dialogue_button

var player_body : CharacterBody3D

enum {state_loc, operator_loc, value_loc}

var conversation : Dictionary[String, Dictionary]
var conversations : Array[Dictionary]
var partner : Talkable

func _ready():
	visible = false
	end_dialogue_button.visible = false
	Signals.start_dialogue.connect(dialogue)
	await get_tree().process_frame
	player_body = Globals.player(self).body

func dialogue(talkable : Talkable):
	if talkable == null: return
	
	partner = talkable
	conversations.assign(partner.dialogue.get_conversations())
	var filtered_conversations = conversations.filter(func(convo): return check_conditions(convo))
	if !filtered_conversations.is_empty():
		conversation = filtered_conversations.front()
		
		Signals.dialogue_mouse_lock.emit(true)
		player_body.process_mode = Node.PROCESS_MODE_DISABLED
		
		portrait.texture = partner.portrait
		display_name.text = partner.display_name
	
		while true:
			await display_conversation()
			if !is_next_valid(): break
			else: conversation = next_conversation()
	
		end_dialogue_button.visible = true
		await Signals.end_dialogue
		visible = false
		end_dialogue_button.visible = false
		
		player_body.process_mode = Node.PROCESS_MODE_PAUSABLE
		Signals.dialogue_mouse_lock.emit(false)

func next_conversation() -> Dictionary:
	var next_conversation_index : int = conversation.get("next", {}).get("convo", -1)
	return conversations.get(next_conversation_index) if next_conversation_index > -1 else {}
	
func is_next_valid() -> bool:
	var next : Dictionary = next_conversation()
	return next && check_conditions(next)

func display_conversation() -> void:
	var lines : Dictionary = conversation["lines"]
	var line : Dictionary = lines[0]
	while true:
		text.text = line["text"]
		if !display_responses(line): break
		visible = true

		var response_data : Array = await Signals.response_data
		var effects : Dictionary = response_data.front()
		execute_response_effects(effects)
		
		responses.remove_responses()
		
		var next_line : int = response_data.back()
		if next_line == -1: break
		line = lines[next_line]

# check if conditions of dictionary are met
func check_conditions(to_check : Dictionary) -> bool:
	var conditions : Dictionary = to_check.get("conditions", {})
	for state_condition in conditions.get("state", {}):
		var state : int = partner.state[state_condition[state_loc]]
		var comparator : Callable = state_condition[operator_loc]
		var value : int = state_condition[value_loc]
		if !comparator.call(state, value):
			return false
	return true

# display responses to current line, or "next" for transition to next conversation
func display_responses(line : Dictionary) -> bool:
	var transition : bool = is_next_valid()
	var raw_responses = line.get("responses", null)
	if !raw_responses && transition:
		responses.conversation_transition()
	elif !raw_responses: return false
	else:
		var response_list : Array[Dictionary]
		response_list.assign(raw_responses)
		responses.generate_responses(response_list)
	return true

func execute_response_effects(effects : Dictionary):
	for state_effect in effects.get("state", {}):
		var state : String = state_effect[state_loc]
		var operator : String = state_effect[operator_loc]
		var value : int = state_effect[value_loc]
		if operator == "set":
			partner.state[state] = value
		if operator == "mod":
			var state_val : int = partner.state[state]
			partner.state[state] = state_val + value
