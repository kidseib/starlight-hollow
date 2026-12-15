extends "res://tools/qa/qa_base.gd"

## 316, two stills at 1280x720:
##
##   1. the arch name over the Meadow's way in, from the child's own stand — shot
##      twice in the same frame, once with the shipped 316 ink and once with
##      11.61's, so the pair differs only in the sign. Each shot carries the
##      darkest and brightest luminance inside the sign's own box, which is the
##      contrast the change is for.
##   2. the market from the approach (the path) and close, to judge what it needs
##      to read as a market and whether the bunting line this piece adds helps.
##
##   qa.ps1 -Out build/qa/316/stills -Scenario tools/qa/qa_316_sign.gd

var label: Label3D
var shot_cam: Camera3D


func _scenario() -> void:
	await _wait_control()
	# The still has to be 1280x720 whatever the runner's window starts at.
	DisplayServer.window_set_size(Vector2i(1280, 720))
	await _seconds(0.6)
	if is_instance_valid(game.hud):
		game.hud.visible = false
	# 288's stand for this frame is in the Falls, looking back at the Meadow arch,
	# whose title is the sign in question.
	await _go("falls")
	await _sign_shots()
	await _go("meadow")
	await _market_shots()


func _sign_shots() -> void:
	var ground := float(game.island._ground_at(8.2, 20.6))
	explorer.global_position = Vector3(8.2, ground + 0.12, 20.6)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer.rotation.y = atan2(-(7.0 - 8.2), -(21.6 - 20.6))
	explorer.look_pitch = -0.04
	await _seconds(0.5)
	shot_cam = Camera3D.new()
	shot_cam.fov = 64.0
	shot_cam.far = 310.0
	game.add_child(shot_cam)
	shot_cam.global_position = Vector3(12.0, float(game.island._ground_at(12.0, 18.0)) + 2.0, 18.0)
	shot_cam.look_at(Vector3(7.0, float(game.island._ground_at(7.0, 21.6)) + 0.9, 21.6), Vector3.UP)
	shot_cam.make_current()
	await _frames(10)
	label = _arch_title()
	_check(is_instance_valid(label), "the arch's own name label is in this frame")
	if not is_instance_valid(label):
		return
	print("SIGN316 stand child=" + str(explorer.global_position.round())
		+ " cam=" + str(shot_cam.global_position.round())
		+ (" label_at=%s" % str(label.global_position.round()))
		+ " distance=%.2f m" % shot_cam.global_position.distance_to(label.global_position))
	await _sign_state("316-sign-after", "after", label.modulate, label.outline_size, label.outline_modulate)
	# 11.61's own values, set on the same label in the same frame: the pair
	# differs only in the sign.
	label.modulate = Color("#fff3d9")
	label.outline_modulate = Color(0, 0, 0)
	label.outline_size = 11
	await _frames(4)
	await _sign_state("316-sign-before", "before", label.modulate, label.outline_size, label.outline_modulate)
	label.modulate = Color("#3b2f26")
	label.outline_modulate = Color("#fdf3dc")
	label.outline_size = 15
	await _frames(2)
	shot_cam.queue_free()
	if is_instance_valid(explorer.camera):
		explorer.camera.make_current()
	await _frames(2)


func _sign_state(name: String, tag: String, ink: Color, outline: int, rim: Color) -> void:
	await _capture(name)
	var png := out_dir.path_join(name + ".png")
	var img := Image.load_from_file(png)
	if img == null:
		_check(false, name + " was written")
		return
	var centre := shot_cam.unproject_position(label.global_position)
	var box := Rect2i(int(centre.x) - 110, int(centre.y) - 14, 220, 28)
	box = box.intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	_view(img, name)
	var lo := 1.0
	var hi := 0.0
	var bright := 0
	for y in range(box.position.y, box.end.y):
		for x in range(box.position.x, box.end.x):
			var c := img.get_pixel(x, y)
			var lum := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			lo = minf(lo, lum)
			hi = maxf(hi, lum)
			if lum > 0.82:
				bright += 1
	var ratio := (hi + 0.05) / (lo + 0.05)
	print("SIGN316 state=" + tag + (" size=%dx%d" % [img.get_width(), img.get_height()])
		+ " ink=" + ink.to_html(false) + " outline=%d" % outline + " rim=" + rim.to_html(false)
		+ " screen=" + str(centre.round())
		+ " lo=%.3f" % lo + " hi=%.3f" % hi + " ratio=%.2f" % ratio
		+ " bright_px=%d" % bright)
	_check(img.get_width() == 1280 and img.get_height() == 720, name + " is 1280x720")


## 288's own stand and camera for the market: the walk in from the path, and the
## close frame 308 judged its band in.
func _market_shots() -> void:
	var stand := Vector3(6.9, 0.0, 0.2)
	var look := Vector3(7.4, 1.4, 6.6)
	var spot := Vector3(stand.x, float(game.island._ground_at(stand.x, stand.z)) + 0.12, stand.z)
	explorer.global_position = spot
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer.rotation.y = atan2(-(look.x - spot.x), -(look.z - spot.z))
	explorer.look_pitch = -0.05
	await _seconds(0.6)
	if is_instance_valid(explorer.camera):
		explorer.camera.make_current()
	await _frames(6)
	await _capture("316-market-path")
	var cam := Camera3D.new()
	cam.fov = 66.0
	cam.far = 310.0
	game.add_child(cam)
	cam.global_position = Vector3(4.6, float(game.island._ground_at(4.6, 9.0)) + 2.2, 9.0)
	cam.look_at(Vector3(8.6, float(game.island._ground_at(8.6, 4.6)) + 1.2, 4.6), Vector3.UP)
	cam.make_current()
	await _frames(8)
	await _capture("316-market-close")
	cam.queue_free()
	if is_instance_valid(explorer.camera):
		explorer.camera.make_current()
	await _frames(2)
	for name: String in ["316-market-path", "316-market-close"]:
		var img := Image.load_from_file(out_dir.path_join(name + ".png"))
		if img != null:
			print("SHOT316 name=" + name + (" size=%dx%d" % [img.get_width(), img.get_height()]))
			_view(img, name)


## A small copy beside each still, so it can be looked at without a resizer.
func _view(img: Image, name: String) -> void:
	var small := img.duplicate() as Image
	small.resize(800, 450, Image.INTERPOLATE_BILINEAR)
	small.save_png(out_dir.path_join(name + "-view.png"))


## The arch's name is whichever visible label nearest the camera sits highest in
## the frame. Every candidate is printed, so the choice can be read afterwards
## instead of trusted.
func _arch_title() -> Label3D:
	var best: Label3D = null
	var best_y := 1.0e9
	for node: Node in game.find_children("*", "Label3D", true, false):
		var l := node as Label3D
		if l == null or l.text.strip_edges().is_empty() or not l.is_visible_in_tree():
			continue
		var p := shot_cam.unproject_position(l.global_position)
		var d := shot_cam.global_position.distance_to(l.global_position)
		print("LABEL316 text=" + l.text.replace("\n", " ")
			+ " screen=" + str(p.round()) + (" m=%.1f" % d))
		if l.text.strip_edges().to_lower() == "sunbeam meadow":
			return l
		if p.x >= 0.0 and p.x <= 1280.0 and p.y >= 0.0 and p.y <= 720.0 and d < 40.0 and p.y < best_y:
			best_y = p.y
			best = l
	return best
