extends Camera3D

#reference: https://docs.godotengine.org/en/stable/tutorials/physics/ray-casting.html

const LOOK_DIST = 1000

func look_and_get_usable(body : CharacterBody3D) -> Usable:
	var usable : Usable = get_usable(look(body))
	if usable: Signals.tooltip_display.emit(usable.usage_message())
	else: Signals.tooltip_display.emit("")
	return usable

func look(body : CharacterBody3D) -> Object:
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

func use(usable : Usable, inventory : Resource):
	if usable is Interactable: usable.activate()
	if usable is Pickup: pick_up(inventory, usable as Pickup)

func pick_up(inventory : Resource, pickup : Pickup) -> void:
	var storable : StoredItem = pickup.stored_item()
	if inventory.add_item(storable):
		pickup.delete()
	else:
		Signals.inv_full.emit(pickup.display_name)
