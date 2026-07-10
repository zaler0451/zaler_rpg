extends Area3D

func _ready() -> void:
	body_exited.connect(handle_exit)

func handle_exit(node : Node3D) -> void:
	if node is Die: Signals.die_escaped.emit(node as Die)
