extends PauseMenu

@onready var save_list : VBoxContainer = $save_container/save_list_margin/save_list
@onready var save_button : Button = $save
@onready var close_button : Button = $close
@onready var load_button : Button = $load

var listing_scene : PackedScene = preload("res://scenes/ui/save_listing.tscn")

var cur_listing : Button

func _ready() -> void:
	super()
	Signals.save_menu_open.connect(toggle)
	Signals.save_listing_deleted.connect(delete_save)
	Signals.save_listing_clicked.connect(func(listing):
		cur_listing = listing
	)
	gui_input.connect(deselect_listing)
	save_button.pressed.connect(save_game)
	load_button.pressed.connect(load_game)
	close_button.pressed.connect(func():
		Signals.meta_menu_open.emit()
	)

func deselect_listing(event : InputEvent) -> void:
	if cur_listing && event.is_action_pressed("gui_interact"):
		cur_listing.release_focus()
		cur_listing = null

func open() -> void:
	super()
	refresh_listings()

func save_game() -> void:
	if cur_listing:
		SaveManager.make_save(cur_listing.name_label.text)
	else:
		SaveManager.make_save()
	refresh_listings()

func load_game() -> void:
	if cur_listing:
		SaveManager.load_save(cur_listing.name_label.text)
		refresh_listings()

func delete_save(save_name : String) -> void:
	if save_name:
		SaveManager.delete_save(save_name)
		refresh_listings()

func refresh_listings() -> void:
	clear_listings()
	create_listings()
	cur_listing = null

func get_listings() -> Array[Button]:
	var listings : Array[Button]
	listings.assign(save_list.find_children("*", "Button", false, false))
	return listings

func clear_listings() -> void:
	var old_listings : Array[Button] = get_listings()
	old_listings.map(func(l): l.queue_free())

func create_listings() -> void:
	var metadata_entries : Array[Dictionary] = SaveManager.get_all_metadata()
	metadata_entries.sort_custom(func(a, b): return a["date_time"] >= b["date_time"])
	for metadata in metadata_entries:
		var save_scene : Button = listing_scene.instantiate()
		save_list.add_child(save_scene)
		save_scene.name_label.text = metadata["save_name"]
		save_scene.date_label.text = metadata["date_time"]
		save_scene.screenshot_texture.texture = metadata["screenshot"]
