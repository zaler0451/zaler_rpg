class_name Die extends RigidBody3D

var new_pos : Vector3
var set_pos : bool = false
signal position_set

var rolling : bool = false
const THROW_STRENGTH : float = 30.0
const THROW_SPIN : float = 30.0
signal die_settled

var timer : Timer = Timer.new()
const TIMER_WAIT : float = 10.0

var settled_margin_counter : int = 0
const SETTLED_MARGIN : int = 10

signal return_signal

func _ready() -> void:
	add_child(timer)
	timer.one_shot = true
	timer.wait_time = TIMER_WAIT

func safe_set_position(pos : Vector3) -> void:
	new_pos = pos
	set_pos = true
	await position_set

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	if set_pos:
		state.transform.origin = new_pos
		set_pos = false
		position_set.emit()

func _physics_process(_delta: float) -> void:
	if !rolling: return
	if (
		linear_velocity.is_zero_approx() &&
		angular_velocity.is_zero_approx()
	   ): settled_margin_counter += 1
	else: settled_margin_counter = 0
	if settled_margin_counter >= SETTLED_MARGIN:
		die_settled.emit()

func roll() -> void:
	failsafe_timer()
	rolling = true
	apply_impulse(Vector3(randf(), randf(), randf()) * THROW_STRENGTH)
	apply_torque_impulse(Vector3(randf(), randf(), randf()) * THROW_SPIN)
	await die_settled
	rolling = false
	return_signal.emit(get_face())

func failsafe_timer() -> void:
	timer.start()
	await timer.timeout
	die_settled.emit()

# basis axis orientation concept from here: https://forum.godotengine.org/t/finding-rotation-of-a-rigidbody/25896/2
# is this too complicated? maybe a big if/else chain is better (or an adjacency list?)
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
