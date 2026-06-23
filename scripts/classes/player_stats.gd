extends Resource

var base_stats : Dictionary[String, int]
var equipment : Storage

func _init(s : Dictionary[String, int], e : Storage) -> void:
	base_stats = s
	equipment = e

func get_base_stat(stat_name : String) -> int:
	return base_stats[stat_name]

func get_effective_stat(stat_name : String) -> int:
	return -1
