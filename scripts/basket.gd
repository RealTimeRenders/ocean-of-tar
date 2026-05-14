extends StaticBody3D

class_name Basket

@onready var game: Game = $".."
var player: PlayerController

const trf = preload("uid://bn56ntdpofc6y")
const tyf = preload("uid://drqtr0p8guphb")

var fish = []

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")

func release():
	if fish.is_empty() == false:
		if fish[0].find("trf") != -1:
			var fish_inst = trf.instantiate()
			game.add_child(fish_inst, true)
			fish_inst.pick_up()
			player.held_fish = fish_inst
		elif fish[0].find("tyf") != -1:
			var fish_inst = tyf.instantiate()
			game.add_child(fish_inst, true)
			fish_inst.pick_up()
			player.held_fish = fish_inst
			fish_inst.pick_up()
		fish.remove_at(0)
		print(fish)
