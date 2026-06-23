@abstract
class_name Component extends Resource

func serialize() -> Dictionary:
	return {
		"path": get_script().resource_path
	}

@abstract func deserialize(data : Dictionary) -> void
