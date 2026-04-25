extends Node3D


var nextscene

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		var currentscene = get_tree().current_scene.scene_file_path
		if currentscene == "res://scenes/b1.tscn":
			nextscene = "res://scenes/i1.tscn"
		elif currentscene == "res://scenes/i1.tscn":
			nextscene = "res://scenes/b1.tscn"
		get_tree().change_scene_to_file(nextscene)
