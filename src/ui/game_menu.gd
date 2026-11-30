class_name GameMenu
extends ColorRect

func resume() -> void:
	visible = false
	Global.game.process_mode = Node.PROCESS_MODE_INHERIT
	
func restart() -> void:
	visible = false
	get_parent().restart()
	
func quit() -> void:
	get_tree().quit()
	
func show_menu() -> void:
	visible = true
	Global.game.process_mode = Node.PROCESS_MODE_DISABLED

func _ready() -> void:
	visible = false
	%ResumeButton.pressed.connect(resume)
	%RestartButton.pressed.connect(restart)
	%QuitButton.pressed.connect(quit)
