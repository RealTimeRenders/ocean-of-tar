extends Node3D


const globalparameters = preload("res://global_pars.tscn")
var gp


func _ready() -> void:
	gp = globalparameters.instantiate()

func talk():
	if gp.goober["gets_fish"] == false:
		DialogueManager.show_example_dialogue_balloon(load("res://dialogue/goober.dialogue"), "start")
	else:
		DialogueManager.show_example_dialogue_balloon(load("res://dialogue/goober.dialogue"), "have_fish")
