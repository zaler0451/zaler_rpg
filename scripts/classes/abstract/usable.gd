@abstract class_name Usable extends Node
@abstract func usage_message() -> String

const shader : Shader = preload("res://shaders/fresnel.gdshader")
var shader_material : ShaderMaterial = ShaderMaterial.new()

var parent : RigidBody3D
var mesh : MeshInstance3D

const INTENSITY_MAX = 5.0
var witcher_vision_pressed : bool = false
var witcher_vision_intensity : float = 0.0

func _ready() -> void:
	parent = get_parent()
	mesh = parent.get_node("MeshInstance3D")
	
	var cur_material : Material = mesh.get_active_material(0)
	
	var texture : Texture2D
	if (cur_material):
		texture = cur_material.albedo_texture
	else:
		var image : Image = Image.create(1,1,false,Image.FORMAT_RGB8)
		image.fill(Color.DIM_GRAY)
		texture = ImageTexture.create_from_image(image)
	
	shader_material.shader = shader
	shader_material.set_shader_parameter("tex", texture)
	mesh.set_surface_override_material(0, shader_material)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("witcher_vision"):
		witcher_vision_pressed = true
	elif event.is_action_released("witcher_vision"):
		witcher_vision_pressed = false

func _process(_delta: float) -> void:
	if (witcher_vision_pressed):
		witcher_vision_intensity	 = min(INTENSITY_MAX, witcher_vision_intensity+1.0)
	else:
		witcher_vision_intensity	 = max(0.0, witcher_vision_intensity-1.0)
	var smooth_intensity : float = smoothstep(0.0, INTENSITY_MAX, witcher_vision_intensity)
	shader_material.set_shader_parameter("witcher_intensity", smooth_intensity)

func serialize() -> Dictionary:
	return {
		"path" : parent.scene_file_path,
		"position" : [parent.position.x, parent.position.y, parent.position.z],
		"rotation" : [parent.rotation.x, parent.rotation.y, parent.rotation.z],
	}

func deserialize(data : Dictionary) -> void:
	var data_position : Array[float]
	data_position.assign(data["position"])
	parent.position = Vector3(data_position[0], data_position[1], data_position[2])
	var data_rotation : Array[float]
	data_rotation.assign(data["rotation"])
	parent.rotation = Vector3(data_rotation[0], data_rotation[1], data_rotation[2])
