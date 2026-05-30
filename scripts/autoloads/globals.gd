class_name Globals extends Node

static func base_node(node : Node) -> Node3D: return node.get_tree().get_root().get_node("scene")

static func player(node) -> Node3D: return base_node(node).get_node("player")
static func world(node) -> Node3D: return base_node(node).get_node("world")
static func environment(node) -> Node3D: return base_node(node).get_node("environment")
