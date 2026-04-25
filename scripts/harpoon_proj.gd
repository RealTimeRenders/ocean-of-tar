extends CharacterBody3D

var int_dir: Vector3
var reward = false

func _physics_process(delta: float) -> void:
	if is_on_floor() == true:
		velocity.y = velocity.z * velocity.x * 0.1
	
	if position.y >= 0 and get_tree().get_first_node_in_group("player").paused == false:
		velocity += get_gravity() * delta
		velocity = velocity.move_toward(Vector3(0, velocity.y, 0), 0.0001)
	elif position.y < 0:
		velocity = velocity.move_toward(Vector3.ZERO, 100)
	
	if Input.is_action_just_pressed("cast") and get_tree().get_first_node_in_group("player").paused == false:
		get_tree().get_first_node_in_group("player").casted = false
		get_tree().get_first_node_in_group("bobber").queue_free()
	move_and_slide()
