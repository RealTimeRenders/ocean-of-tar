extends RigidBody3D

class_name Fish

@onready var game: Game = get_tree().current_scene
var player: PlayerController
var pedestal: StaticBody3D
var basket: StaticBody3D
var picked_up = false
var on_ped = false
var fish_type: String

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")

func pick_up():
	picked_up = true
	freeze = true
	reparent(player.carrier)
	global_position = player.carrier.global_position

func throw():
	picked_up = false
	freeze = false
	reparent(game)
	

func put_on_ped():
	freeze = true
	reparent(pedestal)
	global_position = pedestal.holder.global_position
	picked_up = false
	pedestal.is_holding = true
	on_ped = true
	pedestal.fish = name

func put_in_bsk():
	basket.fish.append(fish_type)
	print(basket.fish)
	queue_free()
