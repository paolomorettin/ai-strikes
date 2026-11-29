extends Control

@onready var instruction_slides = [
	%Instruction1,
	%Instruction2,
	%Instruction3,
	%Instruction4
]
var instruction_index: int

func _input(event: InputEvent) -> void:
	if (event is InputEventMouseButton or event is InputEventKey) and event.is_pressed():
		if instruction_index < len(instruction_slides) - 1:
			instruction_index += 1
			instruction_slides[instruction_index - 1].visible = false
			instruction_slides[instruction_index].visible = true
		else:
			var curtain_tween: Tween = get_tree().create_tween()
			curtain_tween.tween_property(self, "modulate:a", 0.0, 1.0)
			curtain_tween.tween_callback(queue_free)
				
func _ready() -> void:
	instruction_index = 0
	for i in range(1, len(instruction_slides)):
		instruction_slides[i].visible = false
		
	modulate.a = 0.0
	var curtain_tween: Tween = get_tree().create_tween()
	curtain_tween.tween_property(self, "modulate:a", 1.0, 1.0)
