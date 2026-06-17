extends CharacterBody3D

# includes code from stock controller and https://www.youtube.com/watch?v=fAVetlIROXM

const LOOK_NORMALIZE = 0.01
const MOVE_SPEED = 3
const LOOK_SPEED = 5
const JUMP_VELOCITY = 4.5

@onready var collision : CollisionShape3D = $CollisionShape3D
@onready var mesh : MeshInstance3D = $MeshInstance3D
@onready var camera : Camera3D = $Camera3D

var look_impulse = Vector2.ZERO
var move_enabled = true

func _ready() -> void:
	Signals.player_move_enabled.connect(func(toggle):
		move_enabled = toggle
	)

func _physics_process(delta: float) -> void:
	prep_movement(delta)
	move_and_slide()

func prep_movement(delta : float) -> void:
	fall(delta)
	jump()
	walk()
	look(delta)

func fall(delta : float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

func jump() -> void:
	if Input.is_action_just_pressed("move_jump") and is_on_floor() and move_enabled:
		velocity.y = JUMP_VELOCITY

func walk() -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction: Vector3 = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction and move_enabled:
		velocity.x = direction.x * MOVE_SPEED
		velocity.z = direction.z * MOVE_SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, MOVE_SPEED)
		velocity.z = move_toward(velocity.z, 0, MOVE_SPEED)

func look(delta : float) -> void:
	if move_enabled:
		rotation.y -= look_impulse.x * LOOK_SPEED * delta
		camera.rotation.x = clamp(camera.rotation.x - look_impulse.y * LOOK_SPEED * delta, -1.5, 1.5)
		look_impulse = Vector2.ZERO

func _input(event : InputEvent) -> void: 
	if event is InputEventMouseMotion: 
		look_impulse = event.relative * LOOK_NORMALIZE

func serialize() -> Dictionary:
	return {
		"position" : [position.x, position.y, position.z],
		"rotation" : [rotation.x, rotation.y, rotation.z],
		"velocity" : [velocity.x, velocity.y, velocity.z],
		"look_impulse" : [look_impulse.x, look_impulse.y],
		"move_enabled" : move_enabled,
		"camera" : camera.serialize()
	}

func deserialize(data : Dictionary) -> void:
	position = Vector3(data.position[0], data.position[1], data.position[2])
	rotation = Vector3(data.rotation[0], data.rotation[1], data.rotation[2])
	velocity = Vector3(data.velocity[0], data.velocity[1], data.velocity[2])
	look_impulse = Vector2(data.look_impulse[0], data.look_impulse[1])
	move_enabled = data.move_enabled
	camera.deserialize(data.camera)
