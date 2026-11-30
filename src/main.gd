extends Node

var game_scene = preload("res://src/game.tscn")

var soundtrack_music: AudioStream = preload("res://sounds/soundtrack.wav")
var soundtrack_player: AudioStreamPlayer

@onready var intro = %Intro

var game: Game
var first_game: bool = true

func play() -> void:
	
	soundtrack_player = AudioStreamPlayer.new()
	add_child(soundtrack_player)
	soundtrack_player.stream = soundtrack_music
	soundtrack_player.finished.connect(soundtrack_player.play)
	soundtrack_player.play()
	
	game = game_scene.instantiate()
	add_child(game)
	%BlackRect.modulate.a = 1.0
	var curtain_tween = get_tree().create_tween()
	curtain_tween.tween_property(%BlackRect, "modulate:a", 0.0, 3.0)
	
	if first_game:
		first_game = false
		game.process_mode = Node.PROCESS_MODE_DISABLED
		var instructions = preload("res://src/ui/instructions.tscn").instantiate()
		add_child(instructions)
		instructions.tree_exited.connect(func(): game.process_mode = Node.PROCESS_MODE_INHERIT)




func _ready() -> void:
	%BlackRect.modulate.a = 0.0
	intro.tree_exited.connect(play)
