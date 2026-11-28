class_name BoomBarrier
extends StaticBody3D

static var strike_cost: int = 25
static var strike_duration: float = 30.0 # s

@export var blocking: bool = true
var strike_timer: Timer

##### GRAPHICS

@onready var selection_overlay_meshes: Array[MeshInstance3D] = [%Bar, %Column]

static var green_light_material: StandardMaterial3D = preload("res://materials/green_light_material.tres")
static var red_light_material: StandardMaterial3D = preload("res://materials/red_light_material.tres")
static var strike_light_material: StandardMaterial3D = preload("res://materials/strike_light_material.tres")

func can_strike() -> bool:
	return strike_timer.is_stopped()
	

func strike():
	strike_timer.start()
	_toggle()
	
func _ready() -> void:
	strike_timer = Timer.new()
	add_child(strike_timer)
	strike_timer.one_shot = true
	strike_timer.wait_time = strike_duration
	strike_timer.timeout.connect(_toggle)
	
	_toggle()
	
func _toggle() -> void:
	
	var tween: Tween = get_tree().create_tween()
	var target_quaternion: Quaternion
	
	if (blocking and strike_timer.is_stopped()) or (not blocking and not strike_timer.is_stopped()): # closed
		target_quaternion = Quaternion()
	else: # open
		target_quaternion = Quaternion(Vector3.RIGHT, -TAU/4)
	
	tween.tween_property(%Bar, "quaternion", target_quaternion, 0.5)
	
	const light_surface = 1
	
	if strike_timer.is_stopped():
		
		if blocking:
			collision_layer = 2
			%Column.set_surface_override_material(light_surface, red_light_material)
			%Bar.set_surface_override_material(light_surface, red_light_material)
		else:
			collision_layer = 0
			%Column.set_surface_override_material(light_surface, green_light_material)
			%Bar.set_surface_override_material(light_surface, green_light_material)
	else:
		%Column.set_surface_override_material(light_surface, strike_light_material)
		%Bar.set_surface_override_material(light_surface, strike_light_material)
		if blocking:
			collision_layer = 0
		else:
			collision_layer = 2
		
