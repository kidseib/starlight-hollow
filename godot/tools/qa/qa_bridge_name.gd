extends "res://tools/qa/qa_base.gd"

## One-off: print every StaticBody3D within 2 m of (-7, 15), with its full path.

func _scenario() -> void:
	var waited := 0
	while not game.explorer.active and waited < 3600:
		await physics_frame
		waited += 1
	await _seconds(1.5)
	for body in root.find_children("*", "StaticBody3D", true, false):
		var b := body as StaticBody3D
		var at := Vector2(b.global_position.x, b.global_position.z)
		if at.distance_to(Vector2(-7.0, 15.0)) < 2.5:
			var shapes := ""
			for kid in b.get_children():
				var cs := kid as CollisionShape3D
				if cs and cs.shape:
					shapes += str(cs.shape.get_class())
			print("NAME %s at=%s shapes=%s" % [str(b.get_path()), str(b.global_position.round()), shapes])
	# And the visual nodes near there, so a tree trunk can be named too.
	for mesh in root.find_children("*", "MeshInstance3D", true, false):
		var m := mesh as MeshInstance3D
		var at2 := Vector2(m.global_position.x, m.global_position.z)
		if at2.distance_to(Vector2(-7.0, 15.0)) < 3.0:
			print("NAMEV %s at=%s" % [str(m.get_path()), str(m.global_position.round())])
	print("NAME done")
