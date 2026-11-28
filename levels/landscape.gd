class_name Landscape
extends Node3D

@export var distance: float = 2
@export var height: float = 2

var sun: DirectionalLight3D

func _ready() -> void:
	position.y -= distance
	position.z -= distance
	
	sun = DirectionalLight3D.new()
	add_child(sun)
	sun.light_cull_mask = 2
	sun.position = Vector3(2, 2, 2)
	sun.look_at(self.global_position)
	
