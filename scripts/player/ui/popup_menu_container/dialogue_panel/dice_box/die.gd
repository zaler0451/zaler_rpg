class_name Die extends RigidBody3D

var new_pos : Basis
var set_pos : bool = false
signal position_set

var rolling : bool = false
signal die_settled

func _ready() -> void:
	freeze = true

func safe_set_position(pos : Basis) -> void:
	new_pos = pos
	set_pos = true
	freeze = false
	await position_set
	freeze = true

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	if set_pos:
		state.transform.basis = new_pos
		set_pos = false
		position_set.emit()

func roll() -> int:
	get_tree().create_timer(10.0).timeout.connect(func(): die_settled.emit())
	freeze = false
	apply_impulse(Vector3(randf(), randf(), randf()) * 10.0)
	rolling = true
	await die_settled
	rolling = false
	freeze = true
	return get_face()

func _physics_process(_delta: float) -> void:
	if !rolling: return
	if (
		linear_velocity.is_zero_approx() &&
		angular_velocity.is_zero_approx()
	   ): die_settled.emit()

# basis axis orientation concept from here: https://forum.godotengine.org/t/finding-rotation-of-a-rigidbody/25896/2
# is this too complicated? maybe a big if/else chain is better
var faces : Array[Array] = [
	[3,4],
	[5,2],
	[6,1],
]
func get_face() -> int:
	for axis_index : int in range(faces.size()):
		var axis : Vector3 = transform.basis[axis_index].round()
		if axis.y: return faces[axis_index][max(0, axis.y)]
		axis_index += 1
	return 6
