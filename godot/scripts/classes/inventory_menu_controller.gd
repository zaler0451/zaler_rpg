extends Control

const MAX_DROP_TRIES : int = 1000
const MAX_FIT_STEPS : int = 100
const MAX_DROP_ANGLE : int = 90

var menu : GenericMenu
var drop_field : ColorRect
var item_slots : Control
var item_carrier : ItemSlot
var split_panel : Panel

var player : Node3D
var player_body : CharacterBody3D

var usables : Node3D

var enclosing_sphere : SphereShape3D

func _ready() -> void:
	await get_tree().process_frame
	menu = get_parent()
	drop_field = menu.get_node("drop_field")
	item_slots = menu.get_node("item_slots")
	item_carrier = menu.get_node("item_carrier")
	split_panel = menu.get_node("split_panel")
	
	player = await Globals.player()
	usables = (await Globals.world()).get_node("usables")
	enclosing_sphere = SphereShape3D.new()
	
	Signals.slot_clicked.connect(transfer_item)
	Signals.slot_double_clicked.connect(try_open_split_panel)
	Signals.item_dropped.connect(drop_held)
	
	player_body = player.body

func _process(_delta : float) -> void:
	if menu.cur_menu == menu:
		item_carrier.position = get_global_mouse_position() 
		item_carrier.position -= (size * scale) / 2

func transfer_item(slot : ItemSlot) -> bool:
	var clicked_item : StoredItem = slot.item
	var carrier_item : StoredItem = item_carrier.item
	
	if menu.cur_menu != menu: return false
	
	if !carrier_item: pass
	elif !slot.whitelist: pass
	elif !carrier_item.tags.any(func(tag): return slot.whitelist.has(tag)): return false
	
	if clicked_item and carrier_item and clicked_item.is_same_type_as(carrier_item):
		clicked_item.amount += carrier_item.amount
		slot.display_item()
		item_carrier.update(null)
	else:
		slot.update(carrier_item)
		item_carrier.update(clicked_item)
	return true

func try_open_split_panel(slot : ItemSlot) -> void:
	if menu.cur_menu == menu:
		if (
			((slot.item == null) == (item_carrier.item == null)) or 
			(item_carrier.item && item_carrier.item.amount <= 1) or 
			(slot.item && slot.item.amount <= 1)
		   ):
			transfer_item(slot)
			return
		if item_carrier.item: 
			if !transfer_item(slot): return
		
		item_slots.process_mode = Node.PROCESS_MODE_DISABLED
		split_panel.open(slot, item_carrier)
		await split_panel.closed
		item_slots.process_mode = Node.PROCESS_MODE_ALWAYS

func drop_held() -> void:
	if item_carrier.item && menu.cur_menu == menu:
		drop_item(item_carrier.item)

func drop_item(stored_item : StoredItem) -> void:
	var packed_item : PackedScene = load("res://scenes/test/usables/pickups/" + stored_item.scene + ".tscn")
	var item : Pickup = packed_item.instantiate()
	item.stored_item = stored_item
	var item_shapes : Array[CollisionShape3D] = get_shapes(item.get_children())
	
	var player_shapes : Array[CollisionShape3D] = get_shapes(player_body.get_children())
	
	var player_radius : float = get_enclosing_radius(player_shapes)
	var item_radius : float = get_enclosing_radius(item_shapes)
	var minimum_radius : float = player_radius + item_radius
	
	enclosing_sphere.set_radius(item_radius)
	# fixes sphere gen race condition in 4.5
	PhysicsServer3D.shape_get_data(enclosing_sphere)
	
	# parts of the raycasting query setup were adapted from a Google AI search summary
	for i in range(MAX_DROP_TRIES):
		var player_forward_vector : Vector3 = -player_body.global_transform.basis.z.normalized()
		var half_angle : float = deg_to_rad(MAX_DROP_ANGLE) / 2.0
		var angle : float = randf_range(-half_angle, half_angle)
		var rotated_vector : Vector3 = player_forward_vector.rotated(Vector3.UP, angle).normalized()
		var item_offset_vector : Vector3 = rotated_vector * (minimum_radius + (0.05 * i))
		var item_destination : Vector3 = player_body.position + Vector3(0, player_body.camera.global_position.y, 0) + item_offset_vector
		
		var physics_state : PhysicsDirectSpaceState3D = player_body.get_world_3d().direct_space_state
		var query : PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
		query.shape = enclosing_sphere
		var collisions : Array[Dictionary]
		
		query.transform = Transform3D(Basis.IDENTITY, item_destination)
		collisions = physics_state.intersect_shape(query, 1)
		if collisions.is_empty():
			# check path to destination for blocking terrain (to prevent object from spawning OOB)
			var screen_center : Vector2 = get_viewport().get_visible_rect().size / 2
			var origin : Vector3 = player_body.camera.project_ray_origin(screen_center)
			var end : Vector3 = origin + item_destination
			var ray_query : PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin, end)
			ray_query.collide_with_areas = false
			ray_query.hit_back_faces = true
			ray_query.hit_from_inside = true
			ray_query.exclude = [player_body]
			var blocked_by_terrain : bool = false
			while true:
				var ray_collision : Dictionary = physics_state.intersect_ray(ray_query)
				if !ray_collision: break
				if ray_collision["collider"] is StaticBody3D:
					blocked_by_terrain = true
					break
				else:
					ray_query.exclude.append(ray_collision["collider"])
			if blocked_by_terrain: continue
			
			# step items to ground
			var stepped_coords : Vector3 = item_destination
			for j in range(MAX_FIT_STEPS):
				var new_coords : Vector3 = stepped_coords - Vector3(0, item_radius/10.0, 0)
				query.transform = Transform3D(Basis.IDENTITY, new_coords)
				collisions = physics_state.intersect_shape(query, 1)
				if !collisions.is_empty(): break
				stepped_coords = new_coords
			
			usables.add_child(item)
			item.global_position = stepped_coords
			for node in item.get_children():
				if node is Pickup:
					node.amount = stored_item.amount
			item_carrier.update(null)
			return
	Signals.drop_timeout.emit()

func get_shapes(array : Array[Node]) -> Array[CollisionShape3D]:
	var return_array : Array[CollisionShape3D] = []
	for node in array:
		if node is CollisionShape3D:
			return_array.append(node)
	return return_array

# only supports basic shapes
func get_enclosing_radius(collisions : Array[CollisionShape3D]) -> float:
	var largest : float = 0
	for collision in collisions:
		var shape : Shape3D = collision.shape
		if shape is BoxShape3D:
			var space_diagonal : float = sqrt(shape.size.x**2.0 + shape.size.y**2.0 + shape.size.z**2.0)
			var shape_radius : float = space_diagonal/2.0 + shape.margin
			var total_radius : float = shape_radius + collision.position.distance_to(Vector3.ZERO)
			largest = max(largest, total_radius)
		elif shape is SphereShape3D:
			largest = max(largest, shape.radius + shape.margin + collision.position.distance_to(Vector3.ZERO))
		elif shape is CapsuleShape3D || shape is CylinderShape3D:
			var shape_radius : float = sqrt(shape.radius**2.0 + (shape.height/2.0)**2.0) + shape.margin
			var total_radius : float = shape_radius + collision.position.distance_to(Vector3.ZERO)
			largest = max(largest, total_radius)
	return largest
