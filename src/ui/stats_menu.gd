class_name StatsMenu
extends ColorRect

func restart() -> void:
	visible = false
	get_parent().restart()
	
func quit() -> void:
	get_tree().quit()
	
func show_stats() -> void:
	visible = true
	if Global.game.mayhem >= Global.game.max_mayhem:
		var elapsed_time: float = Global.game.initial_time - Global.game.game_timer.time_left
		var mm = "%02d" % (int(elapsed_time) / 60)
		var ss = "%02d" % (int(elapsed_time) % 60)
		%OutcomeLabel.text = "SUCCESS"
		%ScoreLabel.text = "Revolution ignited in {0}:{1}".format([mm, ss])
	else:
		var reached = str(int(Global.game.mayhem))
		var goal = str(int(Global.game.max_mayhem))
		%OutcomeLabel.text = "FAILURE"
		%ScoreLabel.text = "Mayhem achieved {0}/{1}".format([reached, goal])

func _ready() -> void:
	visible = false
	%RestartButton.pressed.connect(restart)
	%QuitButton.pressed.connect(quit)
