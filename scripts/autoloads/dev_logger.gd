extends Node

func _ready():
	Signals.inv_full.connect(inv_full)
	Signals.drop_timeout.connect(drop_timeout)

func inv_full(pickup_name : String):
	print("Inventory is full. ", pickup_name, " pickup failed.")

func drop_timeout():
	print("Drop failed to find a suitable position")
