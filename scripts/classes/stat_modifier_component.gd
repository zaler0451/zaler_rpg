class_name StatModifierComponent extends Component

@export var modifiers : Array[StatModifier]

func modify_stat(stat_name : String, stat_value : int) -> int:
	var new_stat_value : int = stat_value
	for modifier in modifiers:
		new_stat_value = modifier.modify_stat(stat_name, stat_value)
	return new_stat_value

func serialize() -> Dictionary:
	var data : Dictionary = super()
	var modifier_data : Array[Dictionary]
	for modifier in modifiers:
		modifier_data.append(modifier.serialize())
	data.merge({
		"modifiers" : modifier_data
	})
	return data

func deserialize(data : Dictionary) -> void:
	var new_modifiers : Array[StatModifier]
	for modifier in data["modifiers"]:
		new_modifiers.append(StatModifier.deserialize(modifier))
	modifiers = new_modifiers
