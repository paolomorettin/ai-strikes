class_name Recharger
extends Node3D

static var strike_cost: int = 30
static var strike_duration: float = 30.0 # s

@export var recharge_amount: float = 30.0 # s
@onready var recharge_area: Area3D = %RechargeArea
var strike_timer: Timer

##### GRAPHICS

@onready var selection_overlay_meshes: Array[MeshInstance3D] = [%Mesh]

static var green_light_material: StandardMaterial3D = preload("res://materials/green_light_material.tres")
static var strike_light_material: StandardMaterial3D = preload("res://materials/strike_light_material.tres")

func can_strike() -> bool:
	return strike_timer.is_stopped()
	

func strike():
	strike_timer.start()
	_set_lights()

func recharge(body: Node3D) -> void:
	if not (body is Wheelchair) or not strike_timer.is_stopped():
		return
	var wc: Wheelchair = (body as Wheelchair)
	wc.ttl_timer.start(min(wc.time_to_live, wc.ttl_timer.time_left + recharge_amount))
	%RechargeParticles.emitting = true

func _ready() -> void:
	recharge_area.body_entered.connect(recharge)
	
	strike_timer = Timer.new()
	add_child(strike_timer)
	strike_timer.one_shot = true
	strike_timer.wait_time = strike_duration
	strike_timer.timeout.connect(_set_lights)
	
	_set_lights()
	
func _set_lights() -> void:
	const light_surface = 1
	if strike_timer.is_stopped():
		%Mesh.set_surface_override_material(light_surface, green_light_material)
	else:
		%Mesh.set_surface_override_material(light_surface, strike_light_material)
