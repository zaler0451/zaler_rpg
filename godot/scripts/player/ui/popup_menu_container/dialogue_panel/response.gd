class_name Response extends Button

var response_data : Dictionary
var player : Player

enum StatIndex {STAT, OPERATOR, VALUE}
enum ItemCheckIndex {TYPE, AMOUNT}

func init(rd : Dictionary) -> Response:
	response_data = rd
	return self

func _ready() -> void:
	pressed.connect(selected)
	update()

func _enter_tree() -> void:
	player = await Globals.player()

func selected() -> void:
	Signals.response_data.emit(response_data)

func update() -> void:
	var response_text : String = response_data.get("text", "")
	var challenge_text : String = get_challenge_text()
	text = challenge_text + response_text

func get_challenge_text() -> String:
	var challenge_text : String = ""
	var challenges : Dictionary = response_data.get("challenges", {})
	for stat_challenge : Array in challenges.get("player_stats", []):
		var stat : String = stat_challenge[StatIndex.STAT]
		var target_value : String = str(stat_challenge[StatIndex.VALUE])
		var player_value : String = str(player.stats.get_effective_stat(stat))
		challenge_text += " [" + stat + " " + player_value + "/" + target_value + "] "
	for item_challenge : Array in challenges.get("player_items", []):
		var target_item_type : String = item_challenge[ItemCheckIndex.TYPE]
		var target_item_amount : String = str(item_challenge[ItemCheckIndex.AMOUNT])
		var player_item_amount : String = str(player.get_item_amount(target_item_type))
		challenge_text += " [" + target_item_type + " " + player_item_amount + "/" + target_item_amount + "] "
	return challenge_text
