extends Panel

@onready var stats_label : RichTextLabel = $stats_scroll_margin/stats_scroll/stats_label_margin/stats_label
@onready var player_stats : Statistics

func _ready() -> void:
	stats_label.bbcode_enabled = true
	Signals.storage_updated.connect(handle_storage_update)
	
	await get_tree().process_frame
	player_stats = Globals.player(self).stats
	refresh_stats()

func handle_storage_update(_items : Array[StoredItem], storage_id : String) -> void:
	if storage_id != "player_equipment": return
	refresh_stats()

func refresh_stats() -> void:
	var stats_text : String = "[b]Stats:[/b]\n"
	var base_stats : Dictionary[String, int] = player_stats.base_stats
	for stat in base_stats:
		stats_text +=  (
						stat + ":" +
						"\n\tBase value: " + str(base_stats[stat]) + 
						"\n\tCurrent value: " + str(player_stats.get_effective_stat(stat)) +
						"\n"
					   )
	stats_label.text = stats_text
