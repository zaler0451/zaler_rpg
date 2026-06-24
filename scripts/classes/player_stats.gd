class_name Statistics extends Resource

var base_stats : Dictionary[String, int]
var equipment : Storage

func _init(e : Storage, s : Dictionary[String, int]) -> void:
	base_stats = s
	equipment = e

func get_base_stat(stat_name : String) -> int:
	return base_stats[stat_name]

func get_effective_stat(stat_name : String) -> int:
	var effective_stat : int = base_stats[stat_name]
	for equipped in equipment.items:
		if !equipped || !equipped.has_component("StatModifierComponent"): continue
		var modifier : StatModifierComponent = equipped.get_component("StatModifierComponent")
		effective_stat = modifier.modify_stat(stat_name, effective_stat)
	return effective_stat

func serialize() -> Dictionary:
	return base_stats

func deserialize(e : Storage, b : Dictionary) -> void:
	equipment = e
	base_stats.assign(b)
