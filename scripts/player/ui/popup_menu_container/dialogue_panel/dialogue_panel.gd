extends ExclusiveMenu

@onready var responses : VBoxContainer = $responses_container/responses
@onready var portrait : TextureRect = $portrait_container/portrait_icon
@onready var text : RichTextLabel = $text_container/text
@onready var display_name : RichTextLabel = $name_container/name
@onready var end_dialogue_button : Button = $end_dialogue_button

enum {state_loc, operator_loc, value_loc}
enum {item_loc}

var conversation : Dictionary
var conversations : Array[Dictionary]
var partner : Talkable
var player : Player

const END : int = -1

func _ready():
	super()
	Signals.start_dialogue.connect(dialogue)
	end_dialogue_button.visible = false
	
	await get_tree().process_frame
	player = Globals.player(self)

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
			conversation = next_valid_conversation()
			if !conversation: break
		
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


# state conditions/effects are an array of arrays with format [state, comparator/operator, value]
# item conditions/effects are arrays of StoredItems
# explicit argument typing causes type mismatch errors that can only be solved with assign(), which
# is too much visual clutter for me to stomach
func check_conditions(dict : Dictionary) -> bool:
	var conditions : Dictionary = dict.get("conditions", {})
	if (
		!check_state(partner.state, conditions.get("talkable_state", [])) or
		!check_state(player.state, conditions.get("player_state", [])) or
		!check_state(player.stats.base_stats, conditions.get("player_stats", [])) or
		!check_player_items(conditions.get("player_items", []))
	   ): return false
	else: return true

func check_state(source : Dictionary[String, int], state_conditions : Array) -> bool:
	for state_condition in state_conditions:
		var state : int = source[state_condition[state_loc]]
		var comparator : Callable = state_condition[operator_loc]
		var value : int = state_condition[value_loc]
		if !comparator.call(state, value):
			return false
	return true

func check_player_items(conditions : Array) -> bool:
	if (
		!check_items(player.inventory, conditions) and
		!check_items(player.equipment, conditions)
	   ): return false
	return true

func check_items(source : Storage, item_conditions : Array) -> bool:
	for item in item_conditions:
		if !source.has_item(item): return false
	return true


func apply_effects(dict : Dictionary) -> void:
	var effects : Dictionary = dict.get("effects", {})
	apply_state_effect(partner.state, effects.get("talkable_state", []))
	apply_state_effect(Globals.player(self).state, effects.get("player_state", []))
	apply_state_effect(player.stats.base_stats, effects.get("player_stats", []))
	apply_player_item_effects(effects.get("player_items", []))

func apply_state_effect(target : Dictionary[String, int], effects : Array) -> void:
	for effect in effects:
		var state : String = effect[state_loc]
		var operator : String = effect[operator_loc]
		var value : int = effect[value_loc]
		if operator == "set":
			target[state] = value
		if operator == "mod":
			var cur_value : int = target[state]
			target[state] = cur_value + value

func apply_player_item_effects(item_effects : Array) -> void:
	for item_effect in item_effects:
		if apply_item_effect(player.inventory, item_effect): continue
		if item_effect.amount >= 0: continue
		apply_item_effect(player.equipment, item_effect)

func apply_item_effect(source : Storage, item_effect : StoredItem) -> bool:
	if item_effect.amount >= 0:
		return source.add_item(item_effect)
	else:
		item_effect.amount = abs(item_effect.amount)
		return source.take_item(item_effect)
