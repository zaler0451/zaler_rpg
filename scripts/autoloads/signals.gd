@warning_ignore_start("unused_signal")
extends Node

# inventory management
signal inv_slot_clicked
signal inv_slot_double_clicked
signal drop_field_clicked

# interaction tooltip
signal tooltip_display

# pause state management
signal meta_menu_open

# fail notifs
signal inv_full
signal drop_timeout

# dialogue
signal start_dialogue
signal end_dialogue
signal response_selected
signal response_data
signal dialogue_mouse_lock
