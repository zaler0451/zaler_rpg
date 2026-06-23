extends Pickup

func usage_message() -> String: return "(E): Pick up " + stored_item.display_name + " [" + str(stored_item.amount) + "]"
