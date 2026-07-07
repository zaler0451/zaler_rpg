extends Node3D

@onready var die_1 : Die = $dice/die_1
@onready var die_2 : Die = $dice/die_2

@onready var die_1_default : Basis = die_1.transform.basis
@onready var die_2_default : Basis = die_2.transform.basis

func reset() -> void:
	die_1.safe_set_position(die_1_default)
	die_2.safe_set_position(die_2_default)

func roll() -> Array[int]:
	return [await die_1.roll(), await die_2.roll()]
