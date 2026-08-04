extends Node3D

@onready var die_1 : Die = $dice/die_1
@onready var die_2 : Die = $dice/die_2

@onready var die_1_default : Vector3 = Vector3(-1.0, 3.5, 0.0)
@onready var die_2_default : Vector3 = Vector3(1.0, 3.5, 0.0)

enum DieID {_1, _2}

var die_1_result : int
var die_2_result : int
var die_return_count : int = 0

signal roll_complete

func _ready() -> void:
	die_1.return_signal.connect(handle_die_return.bind(DieID._1))
	die_2.return_signal.connect(handle_die_return.bind(DieID._2))
	Signals.die_escaped.connect(handle_die_escape)

func reset() -> void:
	die_1.safe_set_position(die_1_default)
	die_2.safe_set_position(die_2_default)

func roll() -> void:
	reset()
	die_1.roll()
	die_2.roll()

func handle_die_return(face : int, die : DieID) -> void:
	die_return_count += 1
	if die == DieID._1: 
		print("Die 1 face: " + str(face))
		die_1_result = face
	elif die == DieID._2: 
		print("Die 2 face: " + str(face))
		die_2_result = face
	if die_return_count >= 2:
		die_return_count = 0
		roll_complete.emit([die_1_result, die_2_result])

func handle_die_escape(die : Die) -> void:
	print("die escape recovered")
	die.safe_set_position(Vector3(0.0, 3.0, 0.0))
