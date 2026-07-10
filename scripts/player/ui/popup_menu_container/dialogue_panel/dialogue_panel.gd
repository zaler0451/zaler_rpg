extends ExclusiveMenu

@onready var responses : VBoxContainer = $responses_container/responses
@onready var portrait : TextureRect = $portrait_container/portrait_icon
@onready var text : RichTextLabel = $text_container/text
@onready var display_name : RichTextLabel = $name_container/name
@onready var end_dialogue_button : Button = $end_dialogue_button
@onready var dice_view_container : SubViewportContainer = $dice_view_container
@onready var dice_box : Node3D = $dice_view_container/dice_view/dice_box

enum Check {SUCCEED, FAIL_NPC_STATE, FAIL_PLAYER_STATE, FAIL_PLAYER_STATS, FAIL_PLAYER_ITEM}
enum Challenge {SUCCEED, FAIL, FAIL_STATS}
enum CheckIndex {STATE, OPERATOR, VALUE}

var conversation : Dictionary
var conversations : Array[Dictionary]
var partner : Talkable

const END : int = -1

func _ready():
	super()
	Signals.start_dialogue.connect(dialogue)
	end_dialogue_button.visible = false
	dice_view_container.visible = false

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
		
		
		var next_line : int = await get_next_line(response_data)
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


func get_next_line(response_data : Dictionary) -> int:
	var challenges : Dictionary = response_data.get("challenges", {})
	if !challenges: return response_data.get("next_line", END)
	var challenge_result : Challenge = check_challenges(response_data)
	if (
		(challenge_result == Challenge.SUCCEED) or
		(challenge_result == Challenge.FAIL_STATS && await saving_throw(challenges))
	   ): return response_data.get("success_line", END)
	else: return response_data.get("fail_line", END)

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


func saving_throw(challenges : Dictionary) -> bool:
	var stats_challenges : Array = challenges.get("player_stats", [])
	var player_stats : Dictionary = player.stats.base_stats
	for challenge : Array in stats_challenges:
		
		var challenge_value : int = challenge[CheckIndex.VALUE]
		var stat_value : int = player_stats[challenge[CheckIndex.STATE]]
		if stat_value >= challenge_value: continue
		
		var success_probability : float = float(stat_value) / float(challenge_value)
		var par : int = probability_to_dice(success_probability)
		var roll_result : int = await roll()
		if roll_result < par: return false
		
	return true

# Array of probabilities that represent the chance of rolling index+2 or higher on a pair of 6-sided dice
var inv_dice_cdf : Array[float] = [1.0, 0.9722, 0.9167, 0.8333, 0.7222, 0.5833, 0.4167, 0.2778, 0.1667, 0.0833, 0.0278, 0]
func probability_to_dice(prob : float) -> int:
	return inv_dice_cdf.bsearch_custom(prob, func(dice_prob, pass_prob): return dice_prob > pass_prob) + 1 # +2 to convert index to dice, -1 to round down rather than up

func roll() -> int:
	dice_view_container.visible = true
	dice_box.roll()
	var result : Array[int]
	result.assign(await dice_box.roll_complete)
	dice_view_container.visible = false
	return result[0] + result[1]


# state challenges/conditions/effects are an array of arrays with format [state, comparator/operator, value]
# item challenges/conditions/effects are arrays of StoredItems
# explicit array/dict typing causes type mismatch errors that can only be solved with assign(), which
# is too much visual clutter for me to stomach

func check_challenges(response_data : Dictionary) -> Challenge:
	var challenges : Dictionary = response_data.get("challenges", {})
	var challenge_result : Check = check_all(challenges)
	if challenge_result == Check.SUCCEED: return Challenge.SUCCEED
	if challenge_result == Check.FAIL_PLAYER_STATS: return Challenge.FAIL_STATS
	else: return Challenge.FAIL

func check_conditions(response_data : Dictionary) -> bool:
	var conditions : Dictionary = response_data.get("conditions", {})
	if check_all(conditions) == Check.SUCCEED: return true
	else: return false

func check_all(dict : Dictionary) -> Check:
	if !check_state(partner.state, dict.get("talkable_state", [])): return Check.FAIL_NPC_STATE
	if !check_state(player.state, dict.get("player_state", [])): return Check.FAIL_PLAYER_STATE
	if !check_statistics(player.stats, dict.get("player_stats", [])): return Check.FAIL_PLAYER_STATS
	if !check_player_items(dict.get("player_items", [])): return Check.FAIL_PLAYER_ITEM
	return Check.SUCCEED

func check_state(source : Dictionary[String, int], state_checks : Array) -> bool:
	for state_check : Array in state_checks:
		if !apply_check(state_check, source[state_check[CheckIndex.STATE]]):
			return false
	return true

func check_statistics(stats : Statistics, stat_checks : Array) -> bool:
	for stat_check : Array in stat_checks:
		if !apply_check(stat_check, stats.get_effective_stat(stat_check[CheckIndex.STATE])):
			return false
	return true

func apply_check(check : Array, to_check : int) -> bool:
	var comparator : Callable = check[CheckIndex.OPERATOR]
	var value : int = check[CheckIndex.VALUE]
	if !comparator.call(to_check, value): return false
	return true

func check_player_items(checks : Array) -> bool:
	if (
		!check_items(player.inventory, checks) and
		!check_items(player.equipment, checks)
	   ): return false
	return true

func check_items(source : Storage, item_checks : Array) -> bool:
	for item : StoredItem in item_checks:
		if !source.has_item(item): return false
	return true


func apply_effects(dict : Dictionary) -> void:
	var effects : Dictionary = dict.get("effects", {})
	apply_state_effect(partner.state, effects.get("talkable_state", []))
	apply_state_effect(player.state, effects.get("player_state", []))
	apply_state_effect(player.stats.base_stats, effects.get("player_stats", []))
	apply_player_item_effects(effects.get("player_items", []))

func apply_state_effect(target : Dictionary[String, int], effects : Array) -> void:
	for effect : Array in effects:
		var state : String = effect[CheckIndex.STATE]
		var operator : String = effect[CheckIndex.OPERATOR]
		var value : int = effect[CheckIndex.VALUE]
		if operator == "set":
			target[state] = value
		if operator == "mod":
			var cur_value : int = target[state]
			target[state] = cur_value + value

func apply_player_item_effects(item_effects : Array) -> void:
	for item_effect : StoredItem in item_effects:
		if apply_item_effect(player.inventory, item_effect): continue
		if item_effect.amount >= 0: continue
		apply_item_effect(player.equipment, item_effect)

func apply_item_effect(source : Storage, item_effect : StoredItem) -> bool:
	if item_effect.amount >= 0:
		return source.add_item(item_effect)
	else:
		item_effect.amount = abs(item_effect.amount)
		return source.take_item(item_effect)
