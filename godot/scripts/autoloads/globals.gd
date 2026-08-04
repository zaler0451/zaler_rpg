extends Node

# Should not be used
var nodes : Dictionary[String, Node] = {}
signal nodes_ready

func _ready() -> void:
	await get_tree().process_frame
	nodes.base_node = get_tree().get_root().get_node("scene")
	nodes.player = nodes.base_node.get_node("player")
	nodes.world = nodes.base_node.get_node("world")
	nodes.environment = nodes.base_node.get_node("environment")
	nodes_ready.emit()

func safe_get(node : String) -> Node:
	if !nodes.get(node): await nodes_ready
	return nodes.get(node)

func base_node() -> Node3D: return await safe_get("base_node")
func player() -> Node3D: return await safe_get("player")
func world() -> Node3D: return await safe_get("world")
func environment() -> Node3D: return await safe_get("environment")
