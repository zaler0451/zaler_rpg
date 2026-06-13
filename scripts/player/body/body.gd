extends CharacterBody3D

# includes code from stock controller and https://www.youtube.com/watch?v=fAVetlIROXM

const LOOK_NORMALIZE = 0.01
const MOVE_SPEED = 3
const LOOK_SPEED = 5
const JUMP_VELOCITY = 4.5

var look_impulse = Vector2.ZERO

@onready var collision : CollisionShape3D = $CollisionShape3D
@onready var mesh : MeshInstance3D = $MeshInstance3D
@onready var camera : Camera3D = $Camera3D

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
	if !move_enabled: return
	jump()
	walk()
	look(delta)

func fall(delta : float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

func jump() -> void:
	if Input.is_action_just_pressed("move_jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

func walk() -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction: Vector3 = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * MOVE_SPEED
		velocity.z = direction.z * MOVE_SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, MOVE_SPEED)
		velocity.z = move_toward(velocity.z, 0, MOVE_SPEED)

func look(delta : float) -> void:
	rotation.y -= look_impulse.x * LOOK_SPEED * delta
	camera.rotation.x = clamp(camera.rotation.x - look_impulse.y * LOOK_SPEED * delta, -1.5, 1.5)
	look_impulse = Vector2.ZERO

func _input(event : InputEvent) -> void: 
	if event is InputEventMouseMotion: 
		look_impulse = event.relative * LOOK_NORMALIZE

func serialize() -> Dictionary:
	return {
		"look_impulse": look_impulse,
		"camera": camera.serialize()
	}

func deserialize(data : Dictionary) -> void:
	look_impulse = data["look_impulse"]
	camera.deserialize(data["camera"])
