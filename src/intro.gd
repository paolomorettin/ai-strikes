extends Node

var intro_music: AudioStream = preload("res://sounds/intro.wav")
var intro_player: AudioStreamPlayer

var strike_sound: AudioStream = preload("res://sounds/strike.wav")
var strike_player: AudioStreamPlayer

var target_head_quaternion: Quaternion = Quaternion()
var head_rotation_speed: float = 0.25 * TAU # rad / s
	
@onready var story_bits: Array[Label] = [
	%Story1,
	%Story2,
	%Story3,
	%Story4,
	%Story5,
	%Story6,
	%Story7,
]

@onready var hold_bar = %HoldBar

var story_tween: Tween
var title_tween: Tween

func transition_title_outro() -> void:
	var curtain_tween: Tween = get_tree().create_tween()
	curtain_tween.tween_property(%BlackRect, "modulate:a", 1.0, 2.0)
	curtain_tween.parallel()
	curtain_tween.tween_property(intro_player, "volume_linear", 0.0, 2.0)
	curtain_tween.tween_callback(queue_free)
	
func transition_story_title():
	story_tween.pause()
	phase_title()

func phase_story() -> void:
	hold_bar.trigger.connect(transition_story_title)

	var curtain_tween: Tween = get_tree().create_tween()

	curtain_tween.tween_interval(2.0)
	curtain_tween.tween_callback(intro_player.play)
	curtain_tween.tween_property(%BlackRect, "modulate:a", 0.0, 6.0)
	
	story_tween = get_tree().create_tween()
	story_tween.tween_await(curtain_tween.finished)
	for line in story_bits:
		story_tween.tween_property(line, "self_modulate:a", 1.0, 2.5)
		story_tween.tween_interval(1.0)
		
	#story_tween.tween_interval(1.0)
	story_tween.tween_callback(
		func(): 
			%HeadMesh.set_surface_override_material(2, preload("res://materials/strike_light_material.tres"))
			strike_player.stream = strike_sound
			strike_player.play()
	)
	story_tween.tween_property(self, "head_rotation_speed", head_rotation_speed * 10, 3.0)
	story_tween.tween_callback(phase_title)
	
func phase_title() -> void:

	hold_bar.trigger.disconnect(transition_story_title)
	hold_bar.trigger.connect(transition_title_outro)

	title_tween = get_tree().create_tween()
	title_tween.tween_property(%Story, "modulate:a", 0.0, 2.0)
	title_tween.tween_property(%Title, "modulate:a", 1.0, 5.0)

func _process(delta: float) -> void:
	# move the head
	var anglular_distance: float = %HeadMesh.quaternion.angle_to(target_head_quaternion)
	if anglular_distance < 0.01:
		target_head_quaternion = Quaternion(Vector3.UP, randf_range(-TAU/8, TAU/8)) * Quaternion(Vector3.FORWARD, randf_range(-TAU/8, TAU/8))
	else:
		%HeadMesh.quaternion = %HeadMesh.quaternion.slerp(target_head_quaternion, min(1.0, head_rotation_speed * delta / anglular_distance))
	
func _ready() -> void:
	
	intro_player = AudioStreamPlayer.new()
	add_child(intro_player)
	intro_player.stream = intro_music
	intro_player.finished.connect(intro_player.play)
	
	strike_player = AudioStreamPlayer.new()
	add_child(strike_player)
	strike_player.stream = strike_sound

	for line in story_bits:
		line.self_modulate.a = 0.0
		
	%Title.modulate.a = 0.0
	phase_story()
	
	
