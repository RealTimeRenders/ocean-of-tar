extends Control

@onready var music: AudioStreamPlayer = $music

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	music.play()


func _on_start_pressed():
	get_tree().change_scene_to_file("res://scenes/b1.tscn")


func _on_quit_b_pressed():
	get_tree().quit()


func _on_opt_b_pressed() -> void:
	pass # Replace with function body.


func _on_music_finished() -> void:
	music.stream = preload("res://music/the charm of a lucky soul (loop).ogg")
	music.play()
