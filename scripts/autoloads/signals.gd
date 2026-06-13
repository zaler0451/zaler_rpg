@warning_ignore_start("unused_signal")
extends Node

# inventory management
signal slot_clicked
signal slot_double_clicked
signal item_dropped
signal inventory_updated
signal inventory_slot_updated
signal container_updated
signal container_opened
signal menu_closed

# interaction tooltip
signal tooltip_display

# pause state management
signal meta_menu_open
signal save_menu_open
signal pause_menu_opened
signal player_move_enabled

# fail notifs
signal inv_full
signal drop_timeout

# dialogue
signal start_dialogue
signal end_dialogue
signal response_selected
signal response_data
signal dialogue_toggle

# save management
signal save_listing_clicked
signal save_listing_deleted
