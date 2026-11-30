extends Node

var game_scene = preload("res://src/game.tscn")

var soundtrack_music: AudioStream = preload("res://sounds/soundtrack.wav")
var soundtrack_player: AudioStreamPlayer

var gameover_music: AudioStream = preload("res://sounds/game_over.wav")
var gameover_player: AudioStreamPlayer

@onready var intro = %Intro

var first_game: bool = true
var game: Game
var game_menu: GameMenu
var stats_menu: StatsMenu

var in_game: bool = false

func game_over() -> void:
	in_game = false
	game.game_timer.paused = true
	game.strokens_timer.paused = true
	game.player.process_mode = Node.PROCESS_MODE_DISABLED
	
	
	var curtain_tween: Tween = get_tree().create_tween()
	curtain_tween.tween_property(soundtrack_player, "volume_linear", 0.0, 0.1)
	curtain_tween.tween_callback(
		func():
			stats_menu.show_stats()
			gameover_player.play()
	)

func restart() -> void:
	var curtain_tween: Tween = get_tree().create_tween()
	curtain_tween.tween_property(soundtrack_player, "volume_linear", 0.0, 2.0)
	curtain_tween.parallel()
	curtain_tween.tween_property(%BlackRect, "modulate:a", 1.0, 2.0)
	curtain_tween.tween_callback(
		func():
			soundtrack_player.volume_linear = 1.0
			game.queue_free()
			play()
	)

func play() -> void:

	soundtrack_player.play()
	
	game = game_scene.instantiate()
	add_child(game)
	
	%BlackRect.modulate.a = 1.0
	var curtain_tween = get_tree().create_tween()
	curtain_tween.tween_property(%BlackRect, "modulate:a", 0.0, 5.0)
	
	if first_game:
		first_game = false
		game.process_mode = Node.PROCESS_MODE_DISABLED
		var instructions = preload("res://src/ui/instructions.tscn").instantiate()
		add_child(instructions)
		instructions.tree_exited.connect(
			func(): 
				game.process_mode = Node.PROCESS_MODE_INHERIT
				in_game = true
		)
	else:
		in_game = true
		
	game.game_finished.connect(game_over)

func _input(event: InputEvent) -> void:
	if in_game and event.is_action_pressed("menu"):
		if not game_menu.visible:
			game_menu.show_menu()
		else:
			game_menu.hide_menu()

func _ready() -> void:
	%BlackRect.modulate.a = 0.0
	intro.tree_exited.connect(play)
	
	game_menu = preload("res://src/ui/game_menu.tscn").instantiate()
	add_child(game_menu)
	
	stats_menu = preload("res://src/ui/stats_menu.tscn").instantiate()
	add_child(stats_menu)
	
	soundtrack_player = AudioStreamPlayer.new()
	add_child(soundtrack_player)
	soundtrack_player.stream = soundtrack_music
	soundtrack_player.finished.connect(soundtrack_player.play)
	
	gameover_player = AudioStreamPlayer.new()
	add_child(gameover_player)
	gameover_player.stream = gameover_music
