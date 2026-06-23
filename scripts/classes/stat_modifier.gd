class_name StatModifier extends Resource

enum set_mod {SET, MOD}

@export var statistic : String
@export var set_or_mod : set_mod
@export var modifier : int

func _init(s : String = "", sm : int = -1, m : int = -1):
	statistic = s
	set_or_mod = sm as set_mod
	modifier = m

func modify_stat(stat_name : String, stat_value : int) -> int:
	if stat_name != statistic: return stat_value
	if set_or_mod == set_mod.SET:
		return modifier
	else:
		return max(stat_value + modifier, 0)

func serialize() -> Dictionary:
	return {
		"statistic" : statistic,
		"set_or_mod" : set_or_mod,
		"modifier" : modifier
	}

static func deserialize(data : Dictionary) -> StatModifier:
	return StatModifier.new(data["statistic"], data["set_or_mod"], data["modifier"])
