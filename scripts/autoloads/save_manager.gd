class_name SaveManager extends Node

@onready var player : Player = Globals.player(self)
@onready var usable_categories : Node3D = Globals.world(self).get_node("usables")

const base_dir_path : String = "user://saves/"

var screenshot : Image

func _ready() -> void:
	Signals.pause_menu_opened.connect(take_screenshot)

func take_screenshot() -> void:
	screenshot = get_viewport().get_texture().get_image()

func make_save() -> void:
	var save_data : Dictionary = collect_save_data()
	var save_file : FileAccess = set_up_save_file()
	if save_file:
		save_data_to_file(save_data, save_file)
	
	var save_file_path : String = save_file.get_path()
	var meta_data : Dictionary = collect_meta_data(save_file_path)
	var save_dir_path : String = save_file_path.rsplit("/", false, 1)[0]
	var meta_file : FileAccess = set_up_meta_file(save_dir_path)
	if meta_file:
		save_data_to_file(meta_data, meta_file)
	
	screenshot.save_png(save_dir_path + "/screenshot.png")

func collect_save_data() -> Dictionary:
	var save_data : Dictionary = {
		"player" : player.serialize(),
		"usables" : []
	}
	for category : Node3D in usable_categories:
		for scene_root : RigidBody3D in category:
			var usable : Usable = scene_root.find_children("*", "Usable", true, false)[0]
			save_data["usables"].append(usable.serialize())
	return save_data

func set_up_save_file() -> FileAccess:
	var save_number : int = get_save_count() + 1
	var save_name : String = "save_" + str(save_number)
	var save_dir_path : String = base_dir_path + save_name
	if DirAccess.make_dir_absolute(save_dir_path) != OK:
		print("Directory " + save_dir_path + " failed to be created")
		return
	var save_file_path : String = save_dir_path + "/save.json"
	var save_file : FileAccess = FileAccess.open(save_file_path, FileAccess.WRITE)
	if !save_file:
		print("File " + save_file_path + " failed to be created")
		return
	return save_file

func collect_meta_data(save_file_path : String) -> Dictionary:
	var save_name : String = save_file_path.rsplit("/", false)[-2]
	var date_time : String = Time.get_datetime_string_from_system(false, true)
	return {
		"save_name" : save_name,
		"save_filepath" : save_file_path,
		"date_time" : date_time
	}

func set_up_meta_file(save_dir_path : String) -> FileAccess:
	var meta_file_path : String = save_dir_path + "/meta.json"
	var meta_file : FileAccess = FileAccess.open(meta_file_path, FileAccess.WRITE)
	if !meta_file:
		print("File " + meta_file_path + " failed to be created")
		return
	return meta_file


func load_save_data(filepath : String) -> void:
	var save_file : FileAccess = FileAccess.open(filepath, FileAccess.READ)
	var save_data : Dictionary = parse_json(save_file)
	if save_data.is_empty(): return
	
	player.deserialize(save_data["player"])
	
	for node : Node in usable_categories:
		node.queue_free()
	for usable_data : Dictionary in save_data["usables"]:
		var packed_scene : PackedScene = load(usable_data["path"])
		var scene_root : RigidBody3D = packed_scene.instantiate()
		var usable : Usable = scene_root.find_children("*", "Usable", true, false)[0]
		usable.deserialize(usable_data)
		usable_categories.add_child(scene_root)

func get_metadata() -> Array[Dictionary]:
	var meta_data : Array[Dictionary] = []
	
	for path in get_save_dir_paths():
		var meta_data_file : FileAccess = FileAccess.open(path + "/meta.json", FileAccess.READ)
		var meta_data_parsed : Dictionary = parse_json(meta_data_file)
		if meta_data_parsed.is_empty(): continue
		
		var saved_screenshot : Image = Image.load_from_file(path + "/screenshot.json")
		if saved_screenshot:
			var screenshot_texture : ImageTexture = ImageTexture.create_from_image(saved_screenshot)
			meta_data_parsed.merge({
				"screenshot": screenshot_texture
			})
		
		meta_data.append(meta_data_parsed)
		
	return meta_data


func parse_json(file : FileAccess) -> Dictionary:
	var json : JSON = JSON.new()
	var json_data : String = file.get_line()
	if !json.parse(json_data):
		print("JSON parse failed")
		return {}
	return json.data

func save_data_to_file(data : Dictionary, file : FileAccess) -> void:
	var json_data : String = JSON.stringify(data, "", false, true)
	file.store_line(json_data)

func get_save_count() -> int:
	return get_save_dir_paths().size()

func get_save_dir_paths() -> Array[String]:
	var directory : DirAccess = DirAccess.open(base_dir_path)
	var save_names : Array[String] = directory.get_directories()
	return save_names.map(func(save_name): return base_dir_path + save_name)
