extends Panel

func _ready() -> void:
	mouse_entered.connect(mouse_enter_gui)
	mouse_exited.connect(mouse_exit_gui)

func mouse_enter_gui():
	get_parent().mouse_over_gui = true

func mouse_exit_gui():
	get_parent().mouse_over_gui = false
