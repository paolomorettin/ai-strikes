extends StaticBody3D

static var charred_material: StandardMaterial3D = preload("res://materials/charred_material.tres")

@export var mayhem_score: int = 20

@onready var computers: Array[MeshInstance3D] = [%Computer1, %Computer2]
@onready var screens: Array[CPUParticles3D] = [%Screen1, %Screen2, %Screen3]
@onready var smoke: Array[CPUParticles3D] = [%SmokeParticle1, %SmokeParticle2]

var destroyed: bool = false

func explode() -> void:
	
	if not destroyed:
		destroyed = true
		Global.game.score(mayhem_score)
		
		for screen in screens:
			screen.emitting = false
			
		var explosion := Explosion.new(global_position, 2 * Wheelchair.explosion_radius, Wheelchair.explosion_speed)
		get_parent().add_child(explosion)
		
		for computer in computers:
			for surf_id in computer.get_surface_override_material_count():
				computer.set_surface_override_material(surf_id, charred_material)
				
		for s in smoke:
			s.emitting = true

func aftermath() -> void:
	for computer in computers:
		for surf_id in computer.get_surface_override_material_count():
			computer.set_surface_override_material(surf_id, charred_material)
			
	for s in smoke:
		s.emitting = true

func _ready() -> void:
	for s in smoke:
		s.emitting = false
	
