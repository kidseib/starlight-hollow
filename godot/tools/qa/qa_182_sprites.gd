extends "res://tools/qa/qa_base.gd"

## Piece 182: the per-sprite first-draw cost. Every authored Sprite3D is drawn
## once, alone, in front of the child, one frame at a time, with a control frame
## before it, so the first sprite's program build is separated from the rest of
## the billboard draws.

func _time_frame() -> float:
	var last := Time.get_ticks_usec()
	await RenderingServer.frame_post_draw
	return float(Time.get_ticks_usec() - last) / 1000.0


func _scenario() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var waited := 0
	while waited < 1600 and not (is_instance_valid(explorer) and explorer.active):
		await physics_frame
		waited += 1
	_check(is_instance_valid(explorer) and explorer.active, "Control arrives")
	await _frames(4)
	var sources: Array[Sprite3D] = []
	for node: Node in game.find_children("*", "Sprite3D", true, false):
		var sprite := node as Sprite3D
		if sprite != null and sprite.texture != null:
			sources.append(sprite)
	print("SPR182 count=%d" % sources.size())
	_check(not sources.is_empty(), "The world carries Sprite3D nodes")
	var total := 0.0
	for source: Sprite3D in sources:
		var copy := Sprite3D.new()
		copy.texture = source.texture
		copy.shaded = source.shaded
		copy.billboard = source.billboard
		copy.alpha_cut = source.alpha_cut
		copy.transparent = source.transparent
		copy.no_depth_test = source.no_depth_test
		copy.double_sided = source.double_sided
		copy.texture_filter = source.texture_filter
		copy.render_priority = source.render_priority
		copy.modulate = source.modulate
		copy.pixel_size = source.pixel_size
		copy.hframes = source.hframes
		copy.vframes = source.vframes
		copy.frame = source.frame
		await RenderingServer.frame_post_draw
		var base := await _time_frame()
		root.add_child(copy)
		copy.global_position = explorer.camera.global_position - explorer.camera.global_basis.z * 3.0
		await RenderingServer.frame_post_draw
		var with_sprite := await _time_frame()
		copy.queue_free()
		var cost := with_sprite - base
		print("SPR182_COST node=%s tex=%s cut=%d shaded=%s cost=%.1f base=%.1f" % [
			source.name, source.texture.resource_path.get_file(), source.alpha_cut, str(source.shaded), cost, base,
		])
		total += maxf(cost, 0.0)
	print("SPR182_TOTAL sprites=%d sum_cost=%.1f" % [sources.size(), total])
