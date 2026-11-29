extends Node

var game_scene = preload("res://src/game.tscn")

@onready var intro = %Intro
var game: Game

func play() -> void:
	game = game_scene.instantiate()
	add_child(game)
	

func _ready() -> void:
	intro.tree_exited.connect(play)
