extends Camera3D

#reference: https://docs.godotengine.org/en/stable/tutorials/physics/ray-casting.html

const LOOK_DIST = 1000

var player : Player
var body : CharacterBody3D
var inventory : InventoryStorage

var usable : Usable

var look_enabled : bool = false

func _ready() -> void:
	await get_tree().process_frame
	player = Globals.player(self)
	body = player.body
	inventory = player.inventory
	look_enabled = true

func _physics_process(_delta: float) -> void:
	if look_enabled:
		usable = look_and_get_usable()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("use"): 
		body.camera.use()

func look_and_get_usable() -> Usable:
	toggle_highlight_shader(false)
	usable = get_usable(look())
	toggle_highlight_shader(true)
	if usable: Signals.tooltip_display.emit(usable.usage_message())
	else: Signals.tooltip_display.emit("")
	return usable

func toggle_highlight_shader(state : bool) -> void:
	if !usable: return
	var shader : ShaderMaterial = usable.mesh.get_active_material(0)
	shader.set_shader_parameter("looked_at", state)

func look() -> Object:
	var screen_center : Vector2 = get_viewport().get_visible_rect().size / 2
	var world : PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	
	var origin : Vector3 = project_ray_origin(screen_center)
	var end : Vector3 = origin + project_ray_normal(screen_center) * LOOK_DIST
	
	var query : PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin, end)
	query.collide_with_areas = true
	query.exclude = [body]
	
	var dict : Dictionary = world.intersect_ray(query)
	if (dict): return dict["collider"]
	else: return null

func get_usable(object : Object) -> Usable:
	if not object: return null
	var results : Array[Node] = object.get_children().filter(func(node): return node is Usable)
	if results.is_empty(): return null
	else: return results.front()

func use():
	if usable is Interactable: usable.activate()
	if usable is Pickup: pick_up(usable as Pickup)

func pick_up(pickup : Pickup) -> void:
	var storable : StoredItem = pickup.stored_item()
	if inventory.add_item(storable):
		pickup.delete()
	else:
		Signals.inv_full.emit(pickup.display_name)

func serialize() -> Dictionary:
	return {
		"usable" : usable,
		"look_enabled" : look_enabled,
		"rotation" : [rotation.x, rotation.y, rotation.z]
	}

func deserialize(data : Dictionary) -> void:
	usable = data["usable"]
	look_enabled = data["look_enabled"]
	var data_rotation : Array[float]
	data_rotation.assign(data["rotation"])
	rotation = Vector3(data_rotation[0], data_rotation[1], data_rotation[2])
