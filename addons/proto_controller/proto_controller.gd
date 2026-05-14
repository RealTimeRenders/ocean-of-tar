# ProtoController v1.0 by Brackeys
# CC0 License
# Intended for rapid prototyping of first-person games.
# Happy prototyping!

extends CharacterBody3D

class_name PlayerController

@onready var game: Node3D = $".."
@onready var knife: RayCast3D = $Head/knife
@onready var root: Window = $"../.."
@onready var pause_m: VBoxContainer = $pause
@onready var redicle: CenterContainer = $Control/CenterContainer
@export var carrier: Marker3D
@onready var fish_label_con: VBoxContainer = $"fish label con"
var held_fish: Fish
const global_pars = preload("res://global_pars.tscn")
const bobber = preload("res://scenes/bobber.tscn")
const h_proj = preload("res://scenes/harpoon_proj.tscn")
const trf = preload("res://scenes/trf.tscn")
const tyf = preload("res://scenes/tyf.tscn")
const fish_label = preload("res://scenes/fish_label.tscn")
var casted = false
var tools = ["rod", "harpoon", "knife"]
#^gonna be useful at some point (need a "reader" thingie or smt)
var tool = 0
#0 - rod
#1 - harpoon
#2 - knife
var speaking = false
var paused = false
var water_body = ""
var fish_chances = []
var total_fish = 0
var fi_pointer = 0
var fs_number = 0
var fish_to_spawn = ""


## Can we move around?
@export var can_move : bool = true
## Are we affected by gravity?
@export var has_gravity : bool = true
## Can we press to jump?
@export var can_jump : bool = true
## Can we hold to run?
@export var can_sprint : bool = false
## Can we press to enter freefly mode (noclip)?
@export var can_freefly : bool = false

@export_group("Speeds")
## Look around rotation speed.
@export var look_speed : float = 0.005
## Normal speed.
@export var base_speed : float = 7.0
## Speed of jump.
@export var jump_velocity : float = 4.5
## How fast do we run?
@export var sprint_speed : float = 10.0
## How fast do we freefly?
@export var freefly_speed : float = 25.0

@export_group("Input Actions")
## Name of Input Action to move Left.
@export var input_left : String = "left"
## Name of Input Action to move Right.
@export var input_right : String = "right"
## Name of Input Action to move Forward.
@export var input_forward : String = "forward"
## Name of Input Action to move Backward.
@export var input_back : String = "backward"
## Name of Input Action to Jump.
@export var input_jump : String = "ui_accept"
## Name of Input Action to Sprint.
@export var input_sprint : String = "sprint"
## Name of Input Action to toggle freefly mode.
@export var input_freefly : String = "freefly"

var mouse_captured : bool = true
var look_rotation : Vector2
var move_speed : float = 0.0
var freeflying : bool = false

## IMPORTANT REFERENCES
@onready var head: Node3D = $Head
@onready var collider: CollisionShape3D = $Collider

func _ready() -> void:
	check_input_mappings()
	look_rotation.y = rotation.y
	look_rotation.x = head.rotation.x

func talk():
	speaking = true
	var npc = knife.get_collider()
	npc.talk()

func find_water():
	var global_pars_inst = global_pars.instantiate()
	fish_chances = global_pars_inst.waters[water_body]
	print(fish_chances)
	total_fish = 0
	for fish in fish_chances:
		total_fish += fish
	print(total_fish)
	fs_number = randi() % total_fish + 1
	print(fs_number)
	if fs_number <= fish_chances[0]:
		fish_to_spawn = "trf"
	elif fs_number > fish_chances[0] and fs_number <= total_fish:
		fish_to_spawn = "tyf"
	print(fish_to_spawn)

func spawn_fish():
	if fish_to_spawn == "trf":
		var trf_inst = trf.instantiate()
		trf_inst.position = position
		game.add_child(trf_inst)
	elif fish_to_spawn == "tyf":
		var tyf_inst = tyf.instantiate()
		tyf_inst.position = position
		game.add_child(tyf_inst)

func pause():
	pause_m.visible = true
	paused = true
	can_move = false
	can_jump = false
	has_gravity = false
	Engine.time_scale = 0


func unpause():
	pause_m.visible = false
	can_move = true
	can_jump = true
	has_gravity = true
	Engine.time_scale = 1
	paused = false
	capture_mouse()

func cast():
	var bobber_inst = bobber.instantiate()
	game.add_child(bobber_inst)
	bobber_inst.position = position + Vector3(0, 2, 0)
	bobber_inst.velocity.x = sin(rotation.y) * -15
	bobber_inst.velocity.z = cos(rotation.y) * -15
	bobber_inst.velocity.y = 5

func shoot():
	var harpoon_inst = h_proj.instantiate()
	game.add_child(harpoon_inst)
	harpoon_inst.position = global_position + Vector3(0, 1.75 , 0)
	harpoon_inst.rotation.x = head.rotation.x
	harpoon_inst.rotation.y = rotation.y
	harpoon_inst.velocity.y = sin(head.rotation.x) * 40
	harpoon_inst.velocity.x = (sin(rotation.y) * -45) * cos(head.rotation.x)
	harpoon_inst.velocity.z = (cos(rotation.y) * -45) * cos(head.rotation.x)
	
	# i tried using "* ((tan(head.rotation.x) * sin(head.rotation.x) * -0.76) + 1)" bro :(

func cut():
	if knife.get_collider() != null:
		if knife.get_collider().get_groups().has("fish") == true:
			knife.get_collider().queue_free()

func _unhandled_input(event: InputEvent) -> void:
	# Mouse capturing
	if Input.is_key_pressed(KEY_ESCAPE):
		pause()
		release_mouse()
	
	# Look around
	if mouse_captured and event is InputEventMouseMotion:
		rotate_look(event.relative)
	
	# Toggle freefly mode
	if can_freefly and Input.is_action_just_pressed(input_freefly):
		if not freeflying:
			enable_freefly()
		else:
			disable_freefly()

func _physics_process(delta: float) -> void:
	# If freeflying, handle freefly and nothing else
	if can_freefly and freeflying:
		var input_dir := Input.get_vector(input_left, input_right, input_forward, input_back)
		var motion := (head.global_basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		motion *= freefly_speed * delta
		move_and_collide(motion)
		return
	
	# Apply gravity to velocity
	if has_gravity:
		if not is_on_floor():
			velocity += get_gravity() * delta

	# Apply jumping
	if can_jump:
		if Input.is_action_just_pressed(input_jump) and is_on_floor():
			velocity.y = jump_velocity

	# Modify speed based on sprinting
	if can_sprint and Input.is_action_pressed(input_sprint):
			move_speed = sprint_speed
	else:
		move_speed = base_speed

	# Apply desired movement to velocity
	if can_move:
		var input_dir := Input.get_vector(input_left, input_right, input_forward, input_back)
		var move_dir := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if move_dir:
			velocity.x = move_dir.x * move_speed
			velocity.z = move_dir.z * move_speed
		else:
			velocity.x = move_toward(velocity.x, 0, move_speed)
			velocity.z = move_toward(velocity.z, 0, move_speed)
	else:
		velocity.x = 0
		velocity.y = 0
	
	if Input.is_action_just_pressed("nxt tool") and tool < 2:
		tool += 1
		print(tool)
	if Input.is_action_just_pressed("prv tool") and tool > 0:
		tool -= 1
		print(tool)
	
	if Input.is_action_just_pressed("cast") and paused == false and speaking == false:
		if tool == 0:
			if casted == false:
				cast()
				casted = true
		elif tool == 1:
			if casted == false:
				shoot()
				casted = true
		elif tool == 2:
			cut()
	
	if get_tree().get_first_node_in_group("bobber"):
		if get_tree().get_first_node_in_group("bobber").reward == true:
			find_water()
			spawn_fish()
	
	if Input.is_action_just_pressed("punch") and paused == false and speaking == false:
		var target_fish
		if knife.get_collider() != null and held_fish == null:
				if knife.get_collider().get_groups().has("npc") == true:
					print("garble")
					talk()
				elif knife.get_collider().get_groups().has("fish") == true:
					target_fish = knife.get_collider()
					if knife.get_collider().picked_up == false:
						print("oober")
						held_fish = target_fish
						target_fish.pick_up()
						if held_fish.on_ped == true:
							held_fish.pedestal.is_holding = false
							held_fish.pedestal.fish = ""
							held_fish.on_ped = false
							for child in fish_label_con.get_children():
								child.queue_free()
				elif knife.get_collider().get_groups().has("basket") == true:
					knife.get_collider().release()
					for child in fish_label_con.get_children():
						child.queue_free()
		elif held_fish:
			if knife.get_collider() != null:
				if knife.get_collider().get_groups().has("pedestal") == true:
					if knife.get_collider().is_holding == false:
						print("should hold")
						held_fish.pedestal = knife.get_collider()
						held_fish.put_on_ped()
						held_fish = null
				elif knife.get_collider().get_groups().has("basket") == true:
					print("should hold")
					held_fish.basket = knife.get_collider()
					held_fish.put_in_bsk()
					held_fish = null
				else:
					held_fish.throw()
					held_fish = null
			else: 
				held_fish.throw()
				held_fish = null
				#held_fish.velocity.y = sin(head.rotation.x) * 10
				#held_fish.velocity.x = (sin(rotation.y) * -10) * cos(head.rotation.x)
				#held_fish.velocity.z = (cos(rotation.y) * -10) * cos(head.rotation.x)
	
	check_for_fish()
		
		#if fish_label_con.get_child_count() != 0:
			#for i in fish_label_con.get_child_count():
				#fish_label_con.get_child(i)
	#redicle.dot_rad = move_toward(redicle.dot_rad, 1, 0.05)
	
	# Use velocity to actually move
	move_and_slide()

func check_for_fish():
	if knife.get_collider() != null:
		if knife.get_collider().get_groups().has("pedestal") == true:
			if knife.get_collider().fish != null and fish_label_con.get_child_count() == 0:
				var fl_inst = fish_label.instantiate()
				fl_inst.text = knife.get_collider().fish
				fish_label_con.add_child(fl_inst)
		elif knife.get_collider().get_groups().has("basket") == true:
			if knife.get_collider().fish != null:
				if len(knife.get_collider().fish) > fish_label_con.get_child_count():
					for child in fish_label_con.get_children():
							child.queue_free()
					for fish in len(knife.get_collider().fish):
						var fl_inst = fish_label.instantiate()
						fl_inst.text = knife.get_collider().fish[fish]
						fish_label_con.add_child(fl_inst)
		else:
			for child in fish_label_con.get_children():
				child.queue_free()
	else:
		for child in fish_label_con.get_children():
			child.queue_free()

## Rotate us to look around.
## Base of controller rotates around y (left/right). Head rotates around x (up/down).
## Modifies look_rotation based on rot_input, then resets basis and rotates by look_rotation.
func rotate_look(rot_input : Vector2):
	look_rotation.x -= rot_input.y * look_speed
	look_rotation.x = clamp(look_rotation.x, deg_to_rad(-90), deg_to_rad(90))
	look_rotation.y -= rot_input.x * look_speed
	transform.basis = Basis()
	rotate_y(look_rotation.y)
	head.transform.basis = Basis()
	head.rotate_x(look_rotation.x)


func enable_freefly():
	collider.disabled = true
	freeflying = true
	velocity = Vector3.ZERO

func disable_freefly():
	collider.disabled = false
	freeflying = false


func capture_mouse():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	mouse_captured = true


func release_mouse():
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	mouse_captured = false


## Checks if some Input Actions haven't been created.
## Disables functionality accordingly.
func check_input_mappings():
	if can_move and not InputMap.has_action(input_left):
		push_error("Movement disabled. No InputAction found for input_left: " + input_left)
		can_move = false
	if can_move and not InputMap.has_action(input_right):
		push_error("Movement disabled. No InputAction found for input_right: " + input_right)
		can_move = false
	if can_move and not InputMap.has_action(input_forward):
		push_error("Movement disabled. No InputAction found for input_forward: " + input_forward)
		can_move = false
	if can_move and not InputMap.has_action(input_back):
		push_error("Movement disabled. No InputAction found for input_back: " + input_back)
		can_move = false
	if can_jump and not InputMap.has_action(input_jump):
		push_error("Jumping disabled. No InputAction found for input_jump: " + input_jump)
		can_jump = false
	if can_sprint and not InputMap.has_action(input_sprint):
		push_error("Sprinting disabled. No InputAction found for input_sprint: " + input_sprint)
		can_sprint = false
	if can_freefly and not InputMap.has_action(input_freefly):
		push_error("Freefly disabled. No InputAction found for input_freefly: " + input_freefly)
		can_freefly = false


func _on_resume_pressed() -> void:
	unpause()
	print("oopies")
