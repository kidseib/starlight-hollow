extends "res://tools/qa/qa_base.gd"

## 318: the arch name, sized and measured, and the market flags turned.
##
## One 1280x720 still from 288's own stand (the Falls, looking back at the Meadow
## arch), shot four times in the same frame:
##   318-sign-after      the shipped 318 label: dark ink, cream rim, two lines
##   318-sign-after-bg   the same frame with the label hidden
##   318-sign-before     11.61's label: cream ink, dark rim, one line
##   318-sign-before-bg  the same frame with that label hidden
## The label's own pixels are the difference between a shot and its bg, so the
## glyph height and the contrast come from the still's own pixels, not from a
## nominal sky colour.
##
## Then the market from the path: the flags' face normal, their bottom height and
## the cord's sag, read off the built scene, plus the two stills 316 shot.
##
##   qa.ps1 -Out build/qa/318/stills -Scenario tools/qa/qa_318_sign.gd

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
	print("SIGN318 stand child=" + str(explorer.global_position.round())
		+ " cam=" + str(shot_cam.global_position.round())
		+ " label_at=" + str(label.global_position.round())
		+ " distance=%.2f m" % shot_cam.global_position.distance_to(label.global_position)
		+ " text=" + label.text.replace("\n", " / ")
		+ " font=%.0f" % label.font_size + " pixel=%.4f" % label.pixel_size
		+ " em=%.3f m" % (label.font_size * label.pixel_size)
		+ " ink=" + label.modulate.to_html(false)
		+ " rim=" + label.outline_modulate.to_html(false)
		+ " outline=%d" % label.outline_size)
	await _measure("318-sign-after", "after", label.modulate, label.outline_size, label.outline_modulate)
	# 11.61's own label, on the same node in the same frame: the pair differs only
	# in the sign.
	label.text = "Sunbeam Meadow"
	label.pixel_size = 0.013
	label.modulate = Color("#fff3d9")
	label.outline_modulate = Color(0, 0, 0)
	label.outline_size = 11
	await _frames(4)
	await _measure("318-sign-before", "before", label.modulate, label.outline_size, label.outline_modulate)
	# Put the shipped label back before the market shots.
	label.text = "Sunbeam\nMeadow"
	label.pixel_size = 0.026
	label.modulate = Color("#3b2f26")
	label.outline_modulate = Color("#fdf3dc")
	label.outline_size = 15
	await _frames(2)
	shot_cam.queue_free()
	if is_instance_valid(explorer.camera):
		explorer.camera.make_current()
	await _frames(2)


## One shot, one shot with the label hidden, and the difference between them: the
## label's own pixels. Height is the rows it covers, contrast is the ink against
## the sky the still actually has behind it.
func _measure(name: String, tag: String, ink: Color, outline: int, rim: Color) -> void:
	await _capture(name)
	# The label's own pixels, taken unambiguously: the same frame with the ink set
	# to a colour nothing in this world is, and the outline off, so the magenta
	# mask is the bare glyphs. Diffing two frames does not work here — the clouds
	# and the grass move between them.
	label.modulate = Color(1, 0, 1)
	label.outline_modulate = Color(1, 0, 1)
	label.outline_size = 0
	await _frames(3)
	await _capture(name + "-mask")
	label.modulate = ink
	label.outline_modulate = rim
	label.outline_size = outline
	await _frames(3)
	var shot := Image.load_from_file(out_dir.path_join(name + ".png"))
	var mask := Image.load_from_file(out_dir.path_join(name + "-mask.png"))
	if shot == null or mask == null:
		_check(false, name + " was written")
		return
	_check(shot.get_width() == 1280 and shot.get_height() == 720, name + " is 1280x720")
	var centre := shot_cam.unproject_position(label.global_position)
	var box := Rect2i(int(centre.x) - 260, int(centre.y) - 100, 520, 200)
	box = box.intersection(Rect2i(Vector2i.ZERO, shot.get_size()))
	var min_x := 100000
	var min_y := 100000
	var max_x := -1
	var max_y := -1
	var glyph_px := 0
	var rows := {}
	var lo := 1.0
	var hi := 0.0
	for y in range(box.position.y, box.end.y):
		for x in range(box.position.x, box.end.x):
			if not _magenta(mask.get_pixel(x, y)):
				continue
			glyph_px += 1
			rows[y] = true
			min_x = mini(min_x, x)
			max_x = maxi(max_x, x)
			min_y = mini(min_y, y)
			max_y = maxi(max_y, y)
			var c0 := shot.get_pixel(x, y)
			var lum := 0.2126 * c0.r + 0.7152 * c0.g + 0.0722 * c0.b
			lo = minf(lo, lum)
			hi = maxf(hi, lum)
	if glyph_px == 0:
		_check(false, name + " has no glyph pixels in the box")
		return
	# One line's height: the longest run of rows that carry a glyph pixel. A
	# two-line label is two runs, one line each, so this is the height of a
	# letter and not of the block.
	var run := 0
	var line_h := 0
	var lines := 0
	for y in range(box.position.y, box.end.y):
		if rows.has(y):
			if run == 0:
				lines += 1
			run += 1
			line_h = maxi(line_h, run)
		else:
			run = 0
	# The sky behind the sign, from this still: everything in the box that is not
	# a glyph pixel. The median is the sky, measured, not a nominal colour.
	var rs: Array[float] = []
	var gs: Array[float] = []
	var bs: Array[float] = []
	for y in range(box.position.y, box.end.y):
		for x in range(box.position.x, box.end.x):
			if _magenta(mask.get_pixel(x, y)):
				continue
			var c := shot.get_pixel(x, y)
			rs.append(c.r)
			gs.append(c.g)
			bs.append(c.b)
	rs.sort()
	gs.sort()
	bs.sort()
	var mid := rs.size() / 2
	var sky := Color(rs[mid], gs[mid], bs[mid])
	var sky_rel := _rel(sky)
	var ink_rel := _rel(ink)
	var rim_rel := _rel(rim)
	var ink_ratio := _ratio(ink_rel, sky_rel)
	var rim_ratio := _ratio(rim_rel, sky_rel)
	_view(shot, name)
	print("SIGN318 state=" + tag + (" size=%dx%d" % [shot.get_width(), shot.get_height()])
		+ " ink=" + ink.to_html(false) + " outline=%d" % outline + " rim=" + rim.to_html(false)
		+ " screen=" + str(centre.round())
		+ " glyph=%dx%d" % [max_x - min_x + 1, max_y - min_y + 1]
		+ " glyph_px=%d" % glyph_px + " line_h=%d" % line_h + " lines=%d" % lines
		+ " box=" + str(box.position)
		+ " ink_lo=%.3f" % lo + " ink_hi=%.3f" % hi
		+ " sky=" + sky.to_html(false) + " sky_rel=%.4f" % sky_rel
		+ " ink_rel=%.4f" % ink_rel + " ink_ratio=%.2f" % ink_ratio
		+ " rim_rel=%.4f" % rim_rel + " rim_ratio=%.2f" % rim_ratio)
	if tag == "after":
		_check(line_h >= 24, "a letter of the name is at least 24 px tall in the still (%d px)" % line_h)
		_check(lines == 2, "the name is set on two lines (%d)" % lines)
		_check(ink_ratio >= 4.5, "the ink reads against the sky the still has (%.2f:1)" % ink_ratio)


func _magenta(c: Color) -> bool:
	return c.r > 0.5 and c.b > 0.5 and (minf(c.r, c.b) - c.g) > 0.25


## WCAG 2 relative luminance of a colour.
func _rel(c: Color) -> float:
	return 0.2126 * _lin(c.r) + 0.7152 * _lin(c.g) + 0.0722 * _lin(c.b)


func _lin(v: float) -> float:
	return v / 12.92 if v <= 0.03928 else pow((v + 0.055) / 1.055, 2.4)


func _ratio(a: float, b: float) -> float:
	return (maxf(a, b) + 0.05) / (minf(a, b) + 0.05)


## 288's own stand and camera for the market: the walk in from the path, and the
## close frame 308 judged its band in. The flags are read off the built scene
## first, so "they face the path" is a number and not an impression.
func _market_shots() -> void:
	var flags: Array[Node] = []
	for node: Node in game.find_children("MarketFlag*", "MeshInstance3D", true, false):
		flags.append(node)
	flags.sort_custom(func(a: Node, b: Node) -> bool: return (a as Node3D).global_position.x < (b as Node3D).global_position.x)
	var facing := 0
	var lowest := 1000.0
	var highest := -1000.0
	for node: Node in flags:
		var flag := node as MeshInstance3D
		var normal := flag.global_basis.z.normalized()
		var along := absf(normal.dot(Vector3(0.0, 0.0, 1.0)))
		if along > 0.95:
			facing += 1
		var bottom := flag.global_position.y - 0.15
		lowest = minf(lowest, bottom)
		highest = maxf(highest, bottom)
		print("FLAG318 at=" + str(flag.global_position.round())
			+ " face_z=%.3f" % along + " bottom=%.2f m" % bottom)
	print("FLAG318 count=%d face_the_path=%d lowest_bottom=%.2f m highest_bottom=%.2f m" % [
		flags.size(), facing, lowest, highest])
	_check(flags.size() == 12, "twelve flags hang on the cord (%d)" % flags.size())
	_check(flags.size() > 0 and facing == flags.size(), "every flag shows its face to the path (%d of %d)" % [facing, flags.size()])
	_check(lowest > 1.6, "the lowest flag edge is above a child's head (%.2f m)" % lowest)
	var cords: Array[Node] = []
	for node: Node in game.find_children("MarketCord*", "MeshInstance3D", true, false):
		cords.append(node)
	cords.sort_custom(func(a: Node, b: Node) -> bool: return (a as Node3D).global_position.x < (b as Node3D).global_position.x)
	var cord_mid := 0.0
	var cord_end := 0.0
	for i in cords.size():
		var y := (cords[i] as Node3D).global_position.y
		print("CORD318 s=%d at=" % i + str((cords[i] as Node3D).global_position.round()) + " y=%.2f m" % y)
		if i == cords.size() / 2:
			cord_mid = y
		if i == 0:
			cord_end = y
	print("CORD318 count=%d end=%.2f m mid=%.2f m sag=%.2f m" % [cords.size(), cord_end, cord_mid, cord_end - cord_mid])
	_check(cords.size() == 5, "the cord is built from five sagging segments (%d)" % cords.size())
	_check(cord_end - cord_mid > 0.15, "the cord sags between the posts (%.2f m)" % (cord_end - cord_mid))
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
	await _capture("318-market-path")
	var cam := Camera3D.new()
	cam.fov = 66.0
	cam.far = 310.0
	game.add_child(cam)
	cam.global_position = Vector3(4.6, float(game.island._ground_at(4.6, 9.0)) + 2.2, 9.0)
	cam.look_at(Vector3(8.6, float(game.island._ground_at(8.6, 4.6)) + 1.2, 4.6), Vector3.UP)
	cam.make_current()
	await _frames(8)
	await _capture("318-market-close")
	cam.queue_free()
	if is_instance_valid(explorer.camera):
		explorer.camera.make_current()
	await _frames(2)
	for name: String in ["318-market-path", "318-market-close"]:
		var img := Image.load_from_file(out_dir.path_join(name + ".png"))
		if img != null:
			print("SHOT318 name=" + name + (" size=%dx%d" % [img.get_width(), img.get_height()]))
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
		print("LABEL318 text=" + l.text.replace("\n", " / ")
			+ " screen=" + str(p.round()) + (" m=%.1f" % d))
		if l.text.replace("\n", " ").strip_edges().to_lower() == "sunbeam meadow":
			return l
		if p.x >= 0.0 and p.x <= 1280.0 and p.y >= 0.0 and p.y <= 720.0 and d < 40.0 and p.y < best_y:
			best_y = p.y
			best = l
	return best
