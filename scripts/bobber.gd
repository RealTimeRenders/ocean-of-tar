extends CharacterBody3D

var int_dir: Vector3
var fishing = false
var baiting = false
var fish_input = []
var fi_pointer = 0
var reward = false
var water_body = ""
@onready var fih_dih: Area3D = $fish_detector
@onready var inputer: HBoxContainer = $inputer
@onready var input: Button = $inputer/input
@onready var input_2: Button = $inputer/input2
@onready var input_3: Button = $inputer/input3
@onready var input_4: Button = $inputer/input4
@onready var input_5: Button = $inputer/Button5
@onready var pointer: TextureRect = $pointer


func bait():
	await get_tree().create_timer(0.2).timeout
	print("bleh1")
	if fishing == false:
		var f_chance = randi() % 5 + 1
		if f_chance == 1:
			fishing = true
			fish_rand()
			fish()
		else:
			await get_tree().create_timer(0.2).timeout
			print("bleh2")
			bait()

func fish_rand():
	fish_input = [randi() % 2, randi() % 2, randi() % 2, randi() % 2, randi() % 2, 2]
	print(fish_input)

func fish():
	if fish_input[fi_pointer] == 0 and Input.is_action_just_pressed("cast"):
		
			print("goober0")
			fi_pointer += 1
	elif fish_input[fi_pointer] == 1 and Input.is_action_just_pressed("secondary"):
		
			print("goober1")
			fi_pointer += 1
	elif fish_input[fi_pointer] == 2:
		get_tree().get_first_node_in_group("player").water_body = water_body
		fishing = false
		baiting = false
		reward = true
		await get_tree().create_timer(0.02).timeout
		get_tree().get_first_node_in_group("player").casted = false
		get_tree().get_first_node_in_group("bobber").queue_free()
	
	if fi_pointer == 0:
		pointer.position.x = inputer.position.x - 11
	elif fi_pointer > 0:
		pointer.position.x = inputer.position.x + (fi_pointer * 22) - 11

func _physics_process(delta: float) -> void:
	if is_on_floor() == true:
		velocity.y = velocity.z * velocity.x * 0.1
	
	if position.y >= 0 and get_tree().get_first_node_in_group("player").paused == false and get_tree().get_first_node_in_group("player").speaking == false:
		velocity += get_gravity() * delta
		velocity = velocity.move_toward(Vector3(0, velocity.y, 0), 0.1)
	elif len(fih_dih.get_overlapping_areas()) > 0:
		for body in fih_dih.get_overlapping_areas():
			if body.name.find("water"):
				velocity = velocity.move_toward(Vector3.ZERO, 200)
				water_body = body.name.get_slice("_", 0)
				if baiting == false:
					bait()
					baiting = true
	
	if fishing == true:
		fish()
		inputer.visible = true
		pointer.visible = true
		input.text = str(fish_input[0])
		input_2.text = str(fish_input[1])
		input_3.text = str(fish_input[2])
		input_4.text = str(fish_input[3])
		input_5.text = str(fish_input[4])
	else:
		inputer.visible = false
		pointer.visible = false
	
	
	
	if Input.is_action_just_pressed("cast") and get_tree().get_first_node_in_group("player").paused == false and get_tree().get_first_node_in_group("player").speaking == false and fishing == false:
		get_tree().get_first_node_in_group("player").casted = false
		get_tree().get_first_node_in_group("bobber").queue_free()
	move_and_slide()
