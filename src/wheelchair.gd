class_name Wheelchair
extends CharacterBody3D

const THETA = deg_to_rad(5)

static var time_to_live: float = 60.0 # s
static var acceleration: float = 0.05 # m/s^2
static var deceleration: float = 0.15 # m/s^2
static var max_speed: float = 4.0 # m/s
static var turn_around_time: float = 1.0 # TAU/2*s

static var explosion_radius: float = 3.0 # m
static var explosion_speed: float = 9.0 # m/s

static var mayhem_score: int = 2
static var strike_cost: int = 5
static var strike_duration: float = 4.0

var strike_buffered: bool = false # needed for buffering a strike during an autonomous rotation

@onready var halt_timer: Timer
@onready var ttl_timer: Timer
@onready var sensing: Area3D = %Sensing

##### GRAPHICS

var target_head_quaternion: Quaternion = Quaternion()
var head_rotation_speed: float = 0.25 * TAU # rad / s

# particles
static var spark_particles = preload("res://particles/sparks.tscn")

# materials
static var no_light_material = preload("res://materials/no_light_material.tres")
static var override_light_material = preload("res://materials/override_light_material.tres")
static var red_light_material = preload("res://materials/red_light_material.tres")
static var strike_light_material = preload("res://materials/strike_light_material.tres")

# clothing
var clothing_colors: Array[Color] = [
	Color.ORANGE,
	Color.AQUAMARINE,
	Color.HOT_PINK,
	Color.SLATE_GRAY,
	Color.GREEN_YELLOW,
	Color.MEDIUM_PURPLE,
	Color.ORANGE_RED,
	Color.DARK_BLUE
]

# selection
@onready var selection_overlay_meshes: Array[MeshInstance3D] = [%BodyMesh, %HeadMesh]

# sparks
var spark_timer: Timer
var spark_frequency: float = 0.2


enum State {
	BRAKE, # braking
	IDLE, # initially or after turnaround
	MOVE, # increasing velocity or peaked
	OVERRIDE, # something took control
	ROTATE, # turning around
	STRIKE # rotating in place
}
var current_state: State:
	set(state):
		current_state = state
		_set_brake_lights(state)
		%OverrideAura.emitting = current_state == State.OVERRIDE
		
		if state == State.OVERRIDE or state == State.MOVE:
			halt_timer.stop()

# normalized direction vectors updated during '_physics_process'
var facing: Vector3
var up: Vector3


func explode() -> void:
	var explosion := Explosion.new(global_position, Wheelchair.explosion_radius, Wheelchair.explosion_speed)
	get_parent().add_child(explosion)

	# score and cleanup
	Global.game.score(mayhem_score)
	call_deferred("queue_free")

func can_strike() -> bool:
	return current_state != State.OVERRIDE and current_state != State.STRIKE and not strike_buffered

func strike() -> void:
	if current_state == State.ROTATE:
		strike_buffered = true
	else:
		current_state = State.STRIKE
		var tween: Tween = get_tree().create_tween()
		var target_quaternion: Quaternion = quaternion
		 # strike turn around are twice as fast
		var strike_turn_arounds: int = 2 * int(strike_duration / turn_around_time)
		for n in range(strike_turn_arounds):
			target_quaternion = Quaternion(Vector3.UP, PI) * target_quaternion
			tween.tween_property(self, "quaternion", target_quaternion, turn_around_time / 2.0)
			
		tween.tween_callback(func (): current_state = State.IDLE)

func turn_around(who_did = null) -> void:
	if current_state == State.STRIKE:
		return

	if current_state != State.OVERRIDE:
		current_state = State.ROTATE
		
	var tween = get_tree().create_tween()
	var rotated_quaternion: Quaternion = quaternion * Quaternion(Vector3.UP, TAU/2)
	tween.tween_property(self, "quaternion", rotated_quaternion, turn_around_time)
	tween.tween_callback(func():
		if current_state != State.OVERRIDE:
			current_state = State.IDLE
		if strike_buffered:
			strike_buffered = false
			strike()
	)

func _physics_process(delta: float) -> void:
	
	# move the head
	var anglular_distance: float = $HeadMesh.quaternion.angle_to(target_head_quaternion)
	if anglular_distance < 0.01:
		target_head_quaternion = Quaternion(Vector3.UP, randf_range(-TAU/8, TAU/8)) * Quaternion(Vector3.FORWARD, randf_range(-TAU/8, TAU/8))
	else:
		$HeadMesh.quaternion = $HeadMesh.quaternion.slerp(target_head_quaternion, min(1.0, head_rotation_speed * delta / anglular_distance))
	

	##### update the facing and up vector

	facing = (quaternion * Vector3.RIGHT).normalized()
	up = (quaternion * Vector3.UP).normalized()

	##### handle autonomous movement state transition

	if not current_state in [State.OVERRIDE, State.ROTATE, State.STRIKE]:
		
		# TODO: this better be handled via signals / attributes rather than cycling all overlapping bodies
		# computes the closest obstacle ahead (if any)
		var obstacles_ahead: Array[Node3D] = sensing.get_overlapping_bodies()
		obstacles_ahead = obstacles_ahead.filter(func(obj): return obj != self)
		var closest_obstacle = null
		var min_dist = null
		for obs in obstacles_ahead:
			var dist = obs.global_position.distance_squared_to(self.global_position)
			if closest_obstacle == null or dist < min_dist:
				closest_obstacle = obs
				min_dist = dist
		
		# TODO: (MAYBE NOT NECESSARY) change this for arbitrary facing vectors
		if closest_obstacle == null or (
			closest_obstacle is CharacterBody3D and
			closest_obstacle.velocity.x * self.velocity.x > 0 and
			abs(closest_obstacle.velocity.x) - abs(self.velocity.x) > 0
		):
			# if the closest obstacle (if any) is moving in the same direction at higher speed
			if current_state != State.MOVE:
				current_state = State.MOVE
		else:
			if current_state != State.BRAKE:
				current_state = State.BRAKE

	##### set physical quantities

	var was_flying: bool = not is_on_floor()
	
	if not was_flying:
		# handle horizontal velocity
		if current_state == State.BRAKE:
			if abs(velocity.x) > 0:
				velocity.x = sign(facing.x) * max(0.0, abs(velocity.x) - deceleration)
			else:
				if halt_timer.is_stopped():
					halt_timer.start()

		elif current_state == State.MOVE:
			velocity.x = sign(facing.x) * min(max_speed, abs(velocity.x) + acceleration)
			
		elif current_state in [State.OVERRIDE, State.ROTATE, State.STRIKE]:
			velocity.x = 0.0

	else:
		velocity += get_gravity() * delta
		
		if abs(velocity.y) > 100.0:
			explode()
		
	
	var velocity_y_delta: float = velocity.y
	move_and_slide()
	
	# impact with floor
	if was_flying and is_on_floor():
		if abs(velocity_y_delta) > abs(get_gravity().y) * 1.0:
			explode()
		
	# adjust the up direction wrt the floor
	if is_on_floor() and current_state != State.ROTATE:
		var floor_normal: Vector3 = get_floor_normal()
		if floor_normal.angle_to(up) > THETA:
			quaternion = (Quaternion(up, floor_normal) * quaternion).normalized()

func _ready() -> void:
	
	_set_clothes_colors()
	
	halt_timer = Timer.new()
	add_child(halt_timer)
	halt_timer.one_shot = true
	halt_timer.wait_time = 2.0 # s
	halt_timer.timeout.connect(turn_around)
	
	ttl_timer = Timer.new()
	add_child(ttl_timer)
	ttl_timer.one_shot = true
	ttl_timer.wait_time = Wheelchair.time_to_live
	ttl_timer.timeout.connect(explode)
	ttl_timer.start()
	
	spark_timer = Timer.new()
	add_child(spark_timer)
	spark_timer.wait_time = spark_frequency
	spark_timer.timeout.connect(
		func ():
			var ttl_ratio: float = ttl_timer.time_left / time_to_live # [0, 1]
			if randf() > (ttl_ratio + 0.5): # doesn't spark above 50% life
				var spark_particle: CPUParticles3D = spark_particles.instantiate()
				spark_particle.finished.connect(func(): spark_particle.queue_free())
				get_parent().add_child(spark_particle)
				var spark_offset: Vector3 = Vector3(
					randf_range(-0.5, 0.5), 
					randf_range(-0.5, 0.5), 
					randf_range(-0.5, 0.5)
				)
				spark_particle.global_position = global_position + spark_offset
				spark_particle.emitting = true
	)
	spark_timer.start()
	
	current_state = State.IDLE

func _set_brake_lights(state: State) -> void:
	const light_surface = 1
	if state in [State.IDLE, State.MOVE]:
		$BodyMesh.set_surface_override_material(light_surface, no_light_material)
	elif state in [State.BRAKE, State.ROTATE]:
		$BodyMesh.set_surface_override_material(light_surface, red_light_material)
	elif state == State.OVERRIDE:
		$BodyMesh.set_surface_override_material(light_surface, override_light_material)
	elif state == State.STRIKE:
		$BodyMesh.set_surface_override_material(light_surface, strike_light_material)
		
func _set_clothes_colors() -> void:
	const suit_surface = 2
	const hair_surface = 3
	var suit_material: StandardMaterial3D = StandardMaterial3D.new()
	suit_material.albedo_color = clothing_colors[randi_range(0, len(clothing_colors) - 1)]
	var hair_material: StandardMaterial3D = StandardMaterial3D.new()
	hair_material.albedo_color = clothing_colors[randi_range(0, len(clothing_colors) - 1)]
	$BodyMesh.set_surface_override_material(suit_surface, suit_material)
	$HeadMesh.set_surface_override_material(hair_surface, hair_material)

		
