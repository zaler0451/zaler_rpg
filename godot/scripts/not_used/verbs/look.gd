extends Node

@onready var player = get_parent().get_parent()
var camera

func _ready():
	await player.ready
	camera = player.camera

#reference: https://docs.godotengine.org/en/stable/tutorials/physics/ray-casting.html

const LOOK_DIST = 1000

func get_looking_at() -> Object:
	var screen_center = get_viewport().get_visible_rect().size / 2
	var world = player.get_world_3d().direct_space_state
	
	var origin = camera.project_ray_origin(screen_center)
	var end = origin + camera.project_ray_normal(screen_center) * LOOK_DIST
	
	var query = PhysicsRayQueryParameters3D.create(origin, end)
	query.collide_with_areas = true
	query.exclude = [player]
	
	var dict = world.intersect_ray(query)
	if (dict): return dict["collider"]
	else: return null
