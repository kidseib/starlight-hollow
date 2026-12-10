extends "res://tools/qa/qa_base.gd"

## The wash at the spawn is unshaded, flat and has no triangles a mesh ray can
## see. The lantern's halo and shaft are Sprite3D billboards with `shaded=false`
## and a 0.15/0.19 m pixel size, so each quad is tens of metres wide. This probe
## reads the near ground once with them, once without, and names every sprite.
## Measurement only.

const LOOK := Vector3(-5.0, -1.0, 21.0)
const RECT := Rect2(0.20, 0.88, 0.60, 0.10)


func _scenario() -> void:
	var waited := 0
	while waited < 3600:
		var veil_up: bool = is_instance_valid(game.hud) and game.hud.get_node_or_null("FirstViewWarmupVeil") != null
		if is_instance_valid(explorer) and explorer.active and not veil_up:
			break
		await physics_frame
		waited += 1
	await _seconds(2.0)
	_place()
	var before := await _read("glow-00-all")
	var sprites := root.find_children("*", "Sprite3D", true, false)
	print("GLOW sprites=%d" % sprites.size())
	for node: Node in sprites:
		var sprite := node as Sprite3D
		var size := Vector2.ZERO
		if sprite.texture != null:
			size = Vector2(sprite.texture.get_width(), sprite.texture.get_height()) * sprite.pixel_size
		print("GLOW sprite path=%s size=%.1fx%.1f m visible=%s shaded=%s modulate=%s distance=%.2f" % [
			str(sprite.get_path()) if sprite.get_path() != NodePath() else "?",
			size.x, size.y, str(sprite.is_visible_in_tree()), str(sprite.shaded), str(sprite.modulate),
			sprite.global_position.distance_to(explorer.camera.global_position)])
	for node: Node in sprites:
		(node as Node3D).visible = false
	await _frames(4)
	var after := await _read("glow-01-no-sprites")
	print("GLOW_RESULT before=%.3f after=%.3f fall=%.3f" % [before, after, before - after])
	_check(before - after > 0.02, "Hiding the Sprite3D glows changes the near ground (fall %.3f)" % (before - after))


func _place() -> void:
	var at: Vector3 = explorer.global_position
	var ground: float = game.island._ground_at(at.x, at.z)
	explorer.global_position = Vector3(at.x, ground + 0.05, at.z)
	explorer.camera.global_position = Vector3(at.x, ground + 1.45, at.z)
	explorer.camera.look_at(LOOK, Vector3.UP)
	explorer.camera.make_current()
	await _frames(20)


func _read(name: String) -> float:
	# `qa_look._shot` calls this before its capture; without it the same stand
	# reads 0.232 instead of 0.852, and that gap is the thing to settle.
	_ensure_playing()
	await _frames(20)
	for i in 10:
		await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	image.save_png(out_dir.path_join(name + ".png"))
	var w := image.get_width()
	var h := image.get_height()
	var total := 0.0
	var count := 0
	for y in 10:
		for x in 12:
			var u := RECT.position.x + RECT.size.x * (float(x) + 0.5) / 12.0
			var v := RECT.position.y + RECT.size.y * (float(y) + 0.5) / 10.0
			var c := image.get_pixel(int(u * w) % w, int(v * h) % h)
			total += 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			count += 1
	var value := total / maxf(count, 1)
	print("GLOW %s near=%.3f file=%s" % [name, value, name + ".png"])
	return value
