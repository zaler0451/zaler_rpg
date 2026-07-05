@abstract class_name Usable extends RigidBody3D
@abstract func usage_message() -> String

const shader : Shader = preload("res://shaders/fresnel.gdshader")
var shader_material : ShaderMaterial = ShaderMaterial.new()

var mesh : MeshInstance3D

const INTENSITY_MAX = 5.0
var witcher_vision_pressed : bool = false
var witcher_vision_intensity : float = 0.0

var physics_data_queued : bool = false
var physics_data : Dictionary

func _ready() -> void:
	mesh = get_node("MeshInstance3D")
	'''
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
	'''
	shader_material.shader = shader
	mesh.material_overlay = shader_material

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

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	if physics_data_queued:
		physics_data_queued = false
		state.transform.origin = Vector3(physics_data.origin[0], physics_data.origin[1], physics_data.origin[2])
		state.transform.basis = Basis(
			Vector3(physics_data.basis.x[0], physics_data.basis.x[1], physics_data.basis.x[2]),
			Vector3(physics_data.basis.y[0], physics_data.basis.y[1], physics_data.basis.y[2]),
			Vector3(physics_data.basis.z[0], physics_data.basis.z[1], physics_data.basis.z[2]),
		)
		state.linear_velocity = Vector3(physics_data.linear_velocity[0], physics_data.linear_velocity[1], physics_data.linear_velocity[2])
		state.angular_velocity = Vector3(physics_data.angular_velocity[0], physics_data.angular_velocity[1], physics_data.angular_velocity[2])

func serialize() -> Dictionary:
	return {
		"path" : scene_file_path,
		"origin" : [transform.origin.x, transform.origin.y, transform.origin.z],
		"basis" : {
			"x" : [transform.basis.x.x, transform.basis.x.y, transform.basis.x.z],
			"y" : [transform.basis.y.x, transform.basis.y.y, transform.basis.y.z],
			"z" : [transform.basis.z.x, transform.basis.z.y, transform.basis.z.z],
		},
		"rotation" : [rotation.x, rotation.y, rotation.z],
		"linear_velocity" : [linear_velocity.x, linear_velocity.y, linear_velocity.z],
		"angular_velocity" : [angular_velocity.x, angular_velocity.y, angular_velocity.z]
	}

func deserialize(data : Dictionary) -> void:
	physics_data_queued = true
	physics_data = data
