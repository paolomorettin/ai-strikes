class_name HoldBar
extends TextureProgressBar

@export var hold_time = 1.0 # s

var timer: Timer
var transitioning: bool = false
var condition: Callable = func(_event): return true

signal trigger

func _input(event: InputEvent) -> void:
	if condition.call(event):
		if event.is_pressed():
			visible = true
			if timer.is_stopped() and not transitioning:
				transitioning = true
				timer.start(1.0)
		elif event.is_released():
			visible = false
			transitioning = false
			if not timer.is_stopped():
				timer.stop()
			
func _process(_delta: float) -> void:
	value = hold_time - timer.time_left
			
func _ready() -> void:
	max_value = hold_time
	step = max_value / 100.0
	
	timer = Timer.new()
	add_child(timer)
	timer.one_shot = true
	timer.wait_time = hold_time
	timer.timeout.connect(trigger.emit)
