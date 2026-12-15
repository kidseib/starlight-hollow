extends "res://tools/qa/qa_base.gd"

## 320: the arch name measured letter by letter from the still's own pixels.
##
## Three 1280x720 stills:
##   320-sign-start  288's own stand: child (8.2, 20.6), camera (12, ground+2,
##                   18), fov 64, looking at (7, ground+0.9, 21.6).
##   320-sign-left   the child's stand 3 m to her left of the start stand,
##                   perpendicular to the line from that stand to the arch
##                   (0, 46); she faces the arch and the camera sits 4.58 m
##                   behind her on that line, 0.44 m to her left, at ground+2.
##   320-sign-right  the same, 3 m to her right.
## Each stand also writes -mask (bare glyphs as magenta, plate and wind column
## hidden) and -bg (label hidden, plate shown). The stills are retaken until no
## wind-column leaf crosses the real plate, so a moving leaf is not measured as
## ink.
##
## From each still:
##   * the glyphs are the magenta mask, split into connected letters and mapped
##     to the characters of the label's own text;
##   * a letter's ink is its bare glyph pixels in the still, its field is the
##     plate pixels around it in the same frame's -bg shot (label hidden);
##   * the letter's ratio is WCAG contrast between the median glyph pixel and
##     that field. Every letter of both words must stand at 7.0:1 or better.
##   * the plate is the real dark plate read from the label-hidden still (the
##     connected dark region under the glyphs, not a box drawn round them):
##     every glyph must sit inside it with at least 6 px margin on each side,
##     the field behind the glyphs must be 98% plate, and no foreign pixel
##     (arch, veil or leaf) may lie anywhere on the plate in the full still.
##   * a line of the name must be at least 24 px tall in the still (323).
##
## Then the market from the path: the flags' face normal, their bottom height and
## the cord's sag, read off the built scene, plus the two stills 316 shot.
##
##   qa.ps1 -Out build/qa/320/stills -Scenario tools/qa/qa_318_sign.gd

var label: Label3D
var plate: MeshInstance3D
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
	var base_child := Vector2(8.2, 20.6)
	var arch_at := Vector2(0.0, 46.0)
	var to_arch := (arch_at - base_child).normalized()
	var side := Vector2(-to_arch.y, to_arch.x)
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	explorer.look_pitch = -0.04
	shot_cam = Camera3D.new()
	shot_cam.fov = 64.0
	shot_cam.far = 310.0
	game.add_child(shot_cam)
	for spec in [["start", 0.0], ["left", -3.0], ["right", 3.0]]:
		var tag: String = spec[0]
		var lateral: float = spec[1]
		var child_at := base_child
		var cam_at := Vector2(12.0, 18.0)
		var look_at_point := Vector2(7.0, 21.6)
		if lateral != 0.0:
			child_at = base_child + side * lateral
			cam_at = child_at - to_arch * 4.58 - side * 0.44
			look_at_point = child_at + to_arch * 1.56
		var ground := float(game.island._ground_at(child_at.x, child_at.y))
		explorer.global_position = Vector3(child_at.x, ground + 0.12, child_at.y)
		explorer.rotation.y = atan2(-(look_at_point.x - child_at.x), -(look_at_point.y - child_at.y))
		await _seconds(0.5)
		shot_cam.global_position = Vector3(cam_at.x, float(game.island._ground_at(cam_at.x, cam_at.y)) + 2.0, cam_at.y)
		shot_cam.look_at(Vector3(look_at_point.x, float(game.island._ground_at(look_at_point.x, look_at_point.y)) + 0.9, look_at_point.y), Vector3.UP)
		shot_cam.make_current()
		await _frames(10)
		label = _arch_title()
		plate = _title_plate(label)
		_check(is_instance_valid(label), tag + ": the arch's own name label is in this frame")
		_check(is_instance_valid(plate), tag + ": the name's plate is beside the label")
		if not is_instance_valid(label) or not is_instance_valid(plate):
			return
		print("SIGN320 stand=" + tag + " lateral=%.1f m" % lateral
			+ " child=" + str(explorer.global_position.round())
			+ " cam=" + str(shot_cam.global_position.round())
			+ " label_at=" + str(label.global_position.round())
			+ " distance=%.2f m" % shot_cam.global_position.distance_to(label.global_position)
			+ " text=" + label.text.replace("\n", " / ")
			+ " font=%.0f" % label.font_size + " pixel=%.4f" % label.pixel_size
			+ " em=%.3f m" % (label.font_size * label.pixel_size)
			+ " ink=" + label.modulate.to_html(false)
			+ " rim=" + label.outline_modulate.to_html(false)
			+ " outline=%d" % label.outline_size
			+ " priority=%d" % label.render_priority
			+ " plate=" + str(plate.position.round())
			+ " plate_priority=%d" % plate.material_override.render_priority
			+ " plate_colour=" + (plate.material_override as StandardMaterial3D).albedo_color.to_html(false))
		await _measure(tag)
	shot_cam.queue_free()
	if is_instance_valid(explorer.camera):
		explorer.camera.make_current()
	await _frames(2)


func _title_plate(at: Label3D) -> MeshInstance3D:
	if not is_instance_valid(at):
		return null
	var arch := at.get_parent()
	if arch == null:
		return null
	return arch.get_node_or_null("TitlePlate") as MeshInstance3D


## One stand: the bare glyph mask (plate and wind column hidden), the label-hidden
## shot (plate only) and the full still. The bg and full stills are retaken until
## no wind-column leaf is inside the plate box, so a moving leaf is not measured.
func _measure(tag: String) -> void:
	var name := "320-sign-" + tag
	var ink := label.modulate
	var rim := label.outline_modulate
	var outline := label.outline_size
	var wind := game.island.get_node_or_null("WindColumn") as Node3D
	# The bare glyphs, with nothing else of the sign or the wind column in front.
	plate.visible = false
	if is_instance_valid(wind):
		wind.visible = false
	label.modulate = Color(1, 0, 1)
	label.outline_modulate = Color(1, 0, 1)
	label.outline_size = 0
	await _frames(3)
	await _capture(name + "-mask")
	label.modulate = ink
	label.outline_modulate = rim
	label.outline_size = outline
	plate.visible = true
	if is_instance_valid(wind):
		wind.visible = true
	await _frames(2)
	var mask := Image.load_from_file(out_dir.path_join(name + "-mask.png"))
	if mask == null:
		_check(false, name + ": the mask still was written")
		return
	var centre := shot_cam.unproject_position(label.global_position)
	var box := Rect2i(int(centre.x) - 220, int(centre.y) - 180, 440, 360)
	box = box.intersection(Rect2i(Vector2i.ZERO, mask.get_size()))
	# The bare glyph pixels.
	var glyph_list: Array[Vector2i] = []
	var g_min_x := 100000
	var g_min_y := 100000
	var g_max_x := -1
	var g_max_y := -1
	for y in range(box.position.y, box.end.y):
		for x in range(box.position.x, box.end.x):
			if not _magenta(mask.get_pixel(x, y)):
				continue
			glyph_list.append(Vector2i(x, y))
			g_min_x = mini(g_min_x, x)
			g_max_x = maxi(g_max_x, x)
			g_min_y = mini(g_min_y, y)
			g_max_y = maxi(g_max_y, y)
	if glyph_list.is_empty():
		_check(false, tag + ": the mask has glyph pixels in the box")
		return
	# The full still (as the child sees it) and the label-hidden still (plate
	# only), retaken together while a wind-column leaf is on the real plate, so
	# a moving leaf is not measured as ink. In each attempt the full still is
	# taken before the label is hidden (hiding and showing the label can change
	# the sign's own draw order).
	var shot: Image = null
	var bg: Image = null
	var plate_info := {}
	var plate_rect := Rect2i()
	var shot_tries := 0
	var bg_tries := 0
	for attempt in 12:
		shot_tries = attempt + 1
		await _frames(3)
		await _capture(name)
		shot = Image.load_from_file(out_dir.path_join(name + ".png"))
		label.visible = false
		bg_tries = attempt + 1
		await _frames(3)
		await _capture(name + "-bg")
		bg = Image.load_from_file(out_dir.path_join(name + "-bg.png"))
		label.visible = true
		if shot == null or bg == null:
			continue
		plate_info = _plate_component(bg, Rect2i(g_min_x, g_min_y, g_max_x - g_min_x + 1, g_max_y - g_min_y + 1))
		if plate_info.is_empty():
			continue
		plate_rect = plate_info.rect
		var green := 0
		for point: Vector2i in plate_info.pixels:
			var c := shot.get_pixel(point.x, point.y)
			if c.g > c.r + 0.05 and c.g > c.b + 0.05:
				green += 1
		if green == 0:
			break
	if shot == null or bg == null:
		_check(false, name + ": the stills were written")
		return
	_check(shot.get_width() == 1280 and shot.get_height() == 720 and bg.get_width() == 1280 and mask.get_width() == 1280,
		tag + ": the stills are 1280x720")
	_view(shot, name)
	# Line bands: runs of rows that carry a glyph pixel.
	var rows := {}
	for point in glyph_list:
		rows[point.y] = true
	var bands: Array = []
	var row := box.position.y
	while row < box.end.y:
		if not rows.has(row):
			row += 1
			continue
		var first := row
		while row < box.end.y and rows.has(row):
			row += 1
		bands.append([first, row - 1])
	var line_h := 0
	for band in bands:
		line_h = maxi(line_h, int(band[1]) - int(band[0]) + 1)
	# The real plate from the label-hidden shot: the connected dark region under
	# the glyphs, not a box drawn round the glyphs. Its bbox gives the true
	# margins; every one of its pixels is dark in the label-hidden shot.
	if plate_info.is_empty():
		_check(false, tag + ": the plate is a dark field in the still")
		return
	var plate_pixels: Array = plate_info.pixels
	var plate_frac := float(plate_pixels.size()) / float(plate_rect.size.x * plate_rect.size.y)
	var m_left := g_min_x - plate_rect.position.x
	var m_right := plate_rect.end.x - 1 - g_max_x
	var m_top := g_min_y - plate_rect.position.y
	var m_bottom := plate_rect.end.y - 1 - g_max_y
	# Foreign pixels on the real plate in the full still: anything bright that is
	# not a glyph pixel or a glyph's 2 px anti-aliasing fringe. An arch ring,
	# keystone, veil or leaf on the plate or on a letter lands here.
	var near_glyph := {}
	for point in glyph_list:
		for dy in range(-2, 3):
			for dx in range(-2, 3):
				near_glyph[Vector2i(point.x + dx, point.y + dy)] = true
	var foreign := 0
	for point: Vector2i in plate_pixels:
		if near_glyph.has(point):
			continue
		if _rel(shot.get_pixel(point.x, point.y)) >= 0.15:
			foreign += 1
	# The field the letters themselves stand on: the glyph block plus 6 px. A
	# wind-column ring may cross the plate's outer margin from a side stand; what
	# must be clean is this area, so the letters are not measured on a pale thing.
	var glyph_area := Rect2i(g_min_x - 6, g_min_y - 6, g_max_x - g_min_x + 13, g_max_y - g_min_y + 13)
	glyph_area = glyph_area.intersection(plate_rect)
	var glyph_dark := 0
	var glyph_foreign := 0
	var glyph_total := 0
	for y in range(glyph_area.position.y, glyph_area.end.y):
		for x in range(glyph_area.position.x, glyph_area.end.x):
			if near_glyph.has(Vector2i(x, y)):
				continue
			glyph_total += 1
			if _rel(shot.get_pixel(x, y)) >= 0.15:
				glyph_foreign += 1
			else:
				glyph_dark += 1
	var glyph_frac := float(glyph_dark) / float(maxi(glyph_total, 1))
	# Letters: connected components of the bare glyph pixels inside each line
	# band, left to right, mapped to the characters of the label's own text.
	var text_lines := label.text.split("\n")
	var letter_total := 0
	var letters_match := bands.size() == text_lines.size()
	var worst_med := 1000.0
	var worst_med_desc := ""
	var worst_core := 1000.0
	var worst_core_desc := ""
	for b in bands.size():
		var y0: int = bands[b][0]
		var y1: int = bands[b][1]
		var band_points := {}
		for point in glyph_list:
			if point.y >= y0 and point.y <= y1:
				band_points[point] = true
		var components: Array = []
		for point in band_points.keys():
			if not band_points.has(point):
				continue
			var comp: Array[Vector2i] = []
			var stack: Array[Vector2i] = [point]
			band_points.erase(point)
			while not stack.is_empty():
				var cur: Vector2i = stack.pop_back()
				comp.append(cur)
				for dy in range(-1, 2):
					for dx in range(-1, 2):
						var next := Vector2i(cur.x + dx, cur.y + dy)
						if band_points.has(next):
							band_points.erase(next)
							stack.append(next)
			components.append(comp)
		components.sort_custom(func(a: Array, b2: Array) -> bool:
			return _min_x(a) < _min_x(b2))
		var line_str: String = text_lines[b] if b < text_lines.size() else ""
		if components.size() != line_str.length():
			letters_match = false
		for i in components.size():
			var comp: Array = components[i]
			letter_total += 1
			var ch: String = line_str.substr(i, 1) if i < line_str.length() else "?"
			var rels: Array[float] = []
			var c_min_x := 100000
			var c_max_x := -1
			var c_min_y := 100000
			var c_max_y := -1
			for point: Vector2i in comp:
				rels.append(_rel(shot.get_pixel(point.x, point.y)))
				c_min_x = mini(c_min_x, point.x)
				c_max_x = maxi(c_max_x, point.x)
				c_min_y = mini(c_min_y, point.y)
				c_max_y = maxi(c_max_y, point.y)
			rels.sort()
			var n := rels.size()
			var rel_med := rels[n / 2]
			var rel_core := rels[int(n * 0.75)]
			var rel_peak := rels[n - 1]
			var field_box := Rect2i(c_min_x - 4, c_min_y - 4, c_max_x - c_min_x + 9, c_max_y - c_min_y + 9)
			field_box = field_box.intersection(plate_rect)
			var field_col := _median_colour(bg, field_box)
			var field_rel := _rel(field_col)
			var ratio_med := _ratio(rel_med, field_rel)
			var ratio_core := _ratio(rel_core, field_rel)
			var ratio_peak := _ratio(rel_peak, field_rel)
			var desc := "'" + ch + "'" + (" (line %d, letter %d)" % [b + 1, i + 1])
			print("LETTER320 stand=" + tag + " " + desc
				+ " glyph_px=" + str(n) + " x=" + str(c_min_x) + ".." + str(c_max_x)
				+ " y=" + str(c_min_y) + ".." + str(c_max_y)
				+ " rel_med=%.4f" % rel_med + " rel_core=%.4f" % rel_core + " rel_peak=%.4f" % rel_peak
				+ " field=" + field_col.to_html(false) + " field_rel=%.4f" % field_rel
				+ " ratio_med=%.2f" % ratio_med + " ratio_core=%.2f" % ratio_core + " ratio_peak=%.2f" % ratio_peak)
			if ratio_med < worst_med:
				worst_med = ratio_med
				worst_med_desc = desc
			if ratio_core < worst_core:
				worst_core = ratio_core
				worst_core_desc = desc
	_check(bands.size() == 2, tag + ": the name is set on two lines (%d)" % bands.size())
	_check(line_h >= 24, tag + ": a letter of the name is at least 24 px tall in the still (%d px)" % line_h)
	_check(letters_match and letter_total == 13, tag + ": both words split into their 13 letters (%d)" % letter_total)
	_check(worst_med >= 7.0, tag + ": every letter stands at 7:1 or better in the still (worst %.2f:1, %s)" % [worst_med, worst_med_desc])
	_check(glyph_frac >= 0.98 and m_left >= 6 and m_right >= 6 and m_top >= 6 and m_bottom >= 6 and glyph_foreign == 0 and foreign == 0,
		tag + ": the real plate is a clean dark field around every glyph (%.0f%% of the %dx%d glyph area, margins L%d R%d T%d B%d, plate bbox %dx%d fill %.0f%%, foreign %d px on plate)" % [
			glyph_frac * 100.0, glyph_area.size.x, glyph_area.size.y, m_left, m_right, m_top, m_bottom,
			plate_rect.size.x, plate_rect.size.y, plate_frac * 100.0, foreign])
	print("SIGN320 stand=" + tag + " plate_box=" + str(plate_rect.position) + " %dx%d" % [plate_rect.size.x, plate_rect.size.y]
		+ " plate_px=" + str(plate_pixels.size())
		+ " glyph_box=(" + str(g_min_x) + "," + str(g_min_y) + ") %dx%d" % [g_max_x - g_min_x + 1, g_max_y - g_min_y + 1]
		+ " glyph_px=" + str(glyph_list.size()) + " line_h=%d" % line_h + " lines=%d" % bands.size()
		+ " plate_fill=%.3f" % plate_frac
		+ " glyph_fill=%.3f" % glyph_frac
		+ " margins=L%d/R%d/T%d/B%d" % [m_left, m_right, m_top, m_bottom]
		+ " foreign_px=%d" % foreign
		+ " glyph_foreign_px=%d" % glyph_foreign
		+ " bg_tries=%d" % bg_tries + " shot_tries=%d" % shot_tries
		+ " worst_med=%.2f %s" % [worst_med, worst_med_desc]
		+ " worst_core=%.2f %s" % [worst_core, worst_core_desc])


## The real plate: the connected dark region under the glyphs in the
## label-hidden still (dark = WCAG relative luminance < 0.15, the same threshold
## the glyph+18 box used for "dark"). Bounded search: the glyph block plus
## 140 px each way. Returns {"rect": Rect2i, "pixels": Array[Vector2i]} or {}.
func _plate_component(img: Image, glyph_rect: Rect2i) -> Dictionary:
	var search := Rect2i(glyph_rect.position.x - 140, glyph_rect.position.y - 140,
		glyph_rect.size.x + 280, glyph_rect.size.y + 280)
	search = search.intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	var seed := Vector2i(-1, -1)
	var cx := glyph_rect.position.x + glyph_rect.size.x / 2
	var cy := glyph_rect.position.y + glyph_rect.size.y / 2
	var best := 1.0e9
	for y in range(glyph_rect.position.y, glyph_rect.end.y):
		for x in range(glyph_rect.position.x, glyph_rect.end.x):
			if _rel(img.get_pixel(x, y)) >= 0.15:
				continue
			var d := Vector2(x - cx, y - cy).length_squared()
			if d < best:
				best = d
				seed = Vector2i(x, y)
	if seed.x < 0:
		return {}
	var seen := {seed: true}
	var stack: Array[Vector2i] = [seed]
	var pixels: Array = []
	var min_x := seed.x
	var max_x := seed.x
	var min_y := seed.y
	var max_y := seed.y
	while not stack.is_empty():
		var cur: Vector2i = stack.pop_back()
		pixels.append(cur)
		min_x = mini(min_x, cur.x)
		max_x = maxi(max_x, cur.x)
		min_y = mini(min_y, cur.y)
		max_y = maxi(max_y, cur.y)
		for step in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var next: Vector2i = cur + step
			if next.x < search.position.x or next.y < search.position.y or next.x >= search.end.x or next.y >= search.end.y:
				continue
			if seen.has(next):
				continue
			if _rel(img.get_pixel(next.x, next.y)) >= 0.15:
				continue
			seen[next] = true
			stack.append(next)
	return {"rect": Rect2i(min_x, min_y, max_x - min_x + 1, max_y - min_y + 1), "pixels": pixels}


func _min_x(comp: Array) -> int:
	var result := 100000
	for point: Vector2i in comp:
		result = mini(result, point.x)
	return result


func _median_colour(img: Image, rect: Rect2i) -> Color:
	var rs: Array[float] = []
	var gs: Array[float] = []
	var bs: Array[float] = []
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			var c := img.get_pixel(x, y)
			rs.append(c.r)
			gs.append(c.g)
			bs.append(c.b)
	if rs.is_empty():
		return Color(0, 0, 0)
	rs.sort()
	gs.sort()
	bs.sort()
	var mid := rs.size() / 2
	return Color(rs[mid], gs[mid], bs[mid])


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
		print("LABEL320 text=" + l.text.replace("\n", " / ")
			+ " screen=" + str(p.round()) + (" m=%.1f" % d))
		if l.text.replace("\n", " ").strip_edges().to_lower() == "sunbeam meadow":
			return l
		if p.x >= 0.0 and p.x <= 1280.0 and p.y >= 0.0 and p.y <= 720.0 and d < 40.0 and p.y < best_y:
			best_y = p.y
			best = l
	return best
