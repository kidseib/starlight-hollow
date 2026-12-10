extends "res://tools/qa/qa_base.gd"

## Two probes read 0.228 and 0.852 at the same spawn stand and aim, so they are not
## photographing the same picture. This probe runs both camera paths in ONE window,
## saves an image per path, and diffs them byte for byte. The first path is the
## `qa_look._shot` sequence; the second is the sequence `qa_lantern_children.gd`
## used. Nothing is changed but the camera and the capture order, so any pixel
## difference is the bug the user asked to find.

const EYE := 1.45
const LOOK := Vector3(-5.0, -1.0, 21.0)
const GROUND_RECT := Rect2(0.20, 0.88, 0.60, 0.10)


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		capture_enabled = false
	var waited := 0
	while waited < 3600:
		var veil_up: bool = is_instance_valid(game) and is_instance_valid(game.hud) and game.hud.get_node_or_null("FirstViewWarmupVeil") != null
		if is_instance_valid(explorer) and explorer.active and not veil_up:
			break
		await physics_frame
		waited += 1
	await _seconds(2.0)
	_check(explorer.active, "The world is playing (waited %d frames)" % waited)
	var stand: Vector3 = explorer.global_position
	print("PARITY spawn=%s ground_at=%.3f" % [str(stand), game.island._ground_at(stand.x, stand.z)])

	# Path A: exactly the `qa_look._shot` order.
	var a := await _path_look(stand)
	# Path B: exactly the order the child probe used.
	var b := await _path_child(stand)
	# Path C: the same as B but with the long settle the look path has.
	var c := await _path_child_long(stand)
	# Control: run path A again. If A1 and A2 differ, the renderer drifts by
	# itself and a byte diff cannot blame a camera path.
	var a2 := await _path_look(stand)
	_diff("A-look-vs-B-child", a, b)
	_diff("A-look-vs-C-child-long", a, c)
	_diff("B-child-vs-C-child-long", b, c)
	_diff("control-A1-vs-A2", a, a2)
	print("PARITY_TRANSFORM A=%s fov=%.2f" % [str(a.get_meta("transform", "-")), 0.0])


func _capture_to(name: String) -> Image:
	var camera: Camera3D = explorer.camera
	print("PARITY_CAMERA %s pos=%s rot=%s fov=%.2f eye=%.3f" % [
		name, str(camera.global_position), str(camera.global_rotation), camera.fov, camera.global_position.y])
	var png := out_dir.path_join(name + ".png")
	DirAccess.remove_absolute(png)
	var image: Image = root.get_texture().get_image()
	image.save_png(png)
	print("PARITY shot=%s size=%dx%d bytes=%d ground=%.3f mean=%.3f file=%s" % [
		name, image.get_width(), image.get_height(), image.get_data().size(),
		_region(image, GROUND_RECT), _mean(image), png.get_file()])
	return image


func _path_look(stand: Vector3) -> Image:
	var ground: float = game.island._ground_at(stand.x, stand.z)
	explorer.global_position = Vector3(stand.x, ground + 0.05, stand.z)
	explorer.velocity = Vector3.ZERO
	_aim_at(LOOK)
	explorer.camera.global_position = Vector3(stand.x, ground + EYE, stand.z)
	explorer.camera.look_at(LOOK, Vector3.UP)
	explorer.camera.make_current()
	await _frames(20)
	for i in 10:
		await RenderingServer.frame_post_draw
	_ensure_playing()
	for i in 3:
		await RenderingServer.frame_post_draw
	return _capture_to("parity-A-look")


func _path_child(stand: Vector3) -> Image:
	var ground: float = game.island._ground_at(stand.x, stand.z)
	explorer.camera.global_position = Vector3(stand.x, ground + EYE, stand.z)
	explorer.camera.look_at(LOOK, Vector3.UP)
	explorer.camera.make_current()
	await _frames(20)
	for i in 6:
		await RenderingServer.frame_post_draw
	return _capture_to("parity-B-child")


func _path_child_long(stand: Vector3) -> Image:
	var ground: float = game.island._ground_at(stand.x, stand.z)
	explorer.camera.global_position = Vector3(stand.x, ground + EYE, stand.z)
	explorer.camera.look_at(LOOK, Vector3.UP)
	explorer.camera.make_current()
	await _frames(20)
	for i in 10:
		await RenderingServer.frame_post_draw
	_ensure_playing()
	for i in 3:
		await RenderingServer.frame_post_draw
	return _capture_to("parity-C-child-long")


## Byte diff: size, count of differing bytes, the first differing pixel and both
## colours. A pass is an exact match, which is the only proof the two paths agree.
func _diff(label: String, a: Image, b: Image) -> void:
	if a == null or b == null:
		return
	var da := a.get_data()
	var db := b.get_data()
	if da.size() != db.size():
		print("PARITY_DIFF %s SIZE %d vs %d" % [label, da.size(), db.size()])
		_check(false, "%s: the two captures have the same size" % label)
		return
	var differing := 0
	var first := -1
	for i in da.size():
		if da[i] != db[i]:
			differing += 1
			if first < 0:
				first = i
	var w := a.get_width()
	print("PARITY_DIFF %s bytes=%d differing=%d first_byte=%d first_pixel=(%d,%d) cropA=%s cropB=%s" % [
		label, da.size(), differing, first, (first / 4) % w if first >= 0 else -1,
		(first / 4) / w if first >= 0 else -1,
		str(a.get_pixel((first / 4) % w, (first / 4) / w)) if first >= 0 else "-",
		str(b.get_pixel((first / 4) % w, (first / 4) / w)) if first >= 0 else "-"])
	if differing == 0:
		_note("%s: byte-for-byte identical" % label)
	else:
		_note("%s: %d differing bytes (see PARITY_DIFF)" % [label, differing])


func _mean(image: Image) -> float:
	var data := image.get_data()
	var total := 0.0
	var count := 0
	for i in range(0, data.size(), 4):
		total += 0.2126 * data[i] / 255.0 + 0.7152 * data[i + 1] / 255.0 + 0.0722 * data[i + 2] / 255.0
		count += 1
	return total / maxf(count, 1)


func _region(image: Image, rect: Rect2) -> float:
	var w := image.get_width()
	var h := image.get_height()
	var total := 0.0
	var count := 0
	for y in 10:
		for x in 12:
			var u := rect.position.x + rect.size.x * (float(x) + 0.5) / 12.0
			var v := rect.position.y + rect.size.y * (float(y) + 0.5) / 10.0
			var c := image.get_pixel(int(u * w) % w, int(v * h) % h)
			total += 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			count += 1
	return total / maxf(count, 1)
