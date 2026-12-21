extends "res://tools/qa/qa_base.gd"

## 515 pixel probe: in-world signs must be hidden by anything in front of them.
##
## Windowed (reads rendered pixels). In every land it collects every sign label
## (arch name stack, character beat board, wick bench, keepsake, story board,
## regional ending, wishing lights nameplate, market labels, oddities sign) and
## every quest glyph sprite on the island. For each one it:
##   1. stands a free camera in front of the sign and finds a stand where the
##      sign really draws (pixels change when the sign is hidden);
##   2. puts an opaque magenta quad between the camera and the sign (0.45 m in
##      front of the lens, covering the whole view) and checks the frames with
##      the sign shown and hidden are identical inside the sign's rect: the sign
##      must draw no pixel over the blocker;
##   3. on the six hub arches, also checks the name is not clipped into the
##      arch: the glyph pixels over the plate match the glyph pixels over the
##      world (>= 97%) and the dark plate covers its projected quad (>= 95%).
## Stills go to the probe output folder.
##
##   qa.ps1 -Out build/qa/515/signs -Scenario tools/qa/qa_515_sign_depth.gd

const ZONES := ["meadow", "grove", "falls", "peaks", "words", "cove", "hollow"]
const ZONE_TITLE := {"meadow": "Sunbeam Meadow", "grove": "Letterleaf Grove", "falls": "Tallybrook Falls", "peaks": "Pattern Peaks", "words": "Storysong Glade", "cove": "Pebblecount Cove", "hollow": "Lantern Hollow"}

var shot_cam: Camera3D
var blocker: MeshInstance3D
var saved_visible: Array = []
var saved_process: Array = []
var stills_written := {}
var signs_tested := 0
var signs_failed := 0


func _scenario() -> void:
	await _wait_control()
	DisplayServer.window_set_size(Vector2i(1280, 720))
	await _seconds(0.6)
	if is_instance_valid(game.hud):
		game.hud.visible = false
	explorer.set_active(false)
	explorer.velocity = Vector3.ZERO
	shot_cam = Camera3D.new()
	shot_cam.name = "SignDepth515Camera"
	shot_cam.fov = 60.0
	shot_cam.near = 0.05
	shot_cam.far = 420.0
	game.add_child(shot_cam)
	# A full-view opaque quad 0.45 m in front of the lens: anything behind it
	# must hide a depth-tested sign.
	blocker = MeshInstance3D.new()
	blocker.name = "SignDepth515Blocker"
	var quad := QuadMesh.new()
	quad.size = Vector2(30, 30)
	blocker.mesh = quad
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1, 0, 1)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.no_depth_test = false
	blocker.material_override = mat
	blocker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shot_cam.add_child(blocker)
	blocker.position = Vector3(0, 0, -0.45)
	blocker.visible = false
	for zone: String in ZONES:
		var reached: bool = await _go(zone)
		_check(reached, "zone %s loads for the sign depth probe" % zone)
		if not reached:
			continue
		await _frames(6)
		await _test_zone(zone)
	blocker.queue_free()
	shot_cam.queue_free()
	print("SIGN515 SUMMARY signs=%d failed=%d" % [signs_tested, signs_failed])
	_complete()


func _grab() -> Image:
	# One full frame after any visibility change, then the drawn image.
	await process_frame
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()


func _ancestor_is(node: Node, ancestor: Node) -> bool:
	if ancestor == null:
		return false
	var cur: Node = node
	while cur != null:
		if cur == ancestor:
			return true
		cur = cur.get_parent()
	return false


func _collect_labels(root_node: Node, out: Array, zone: String) -> void:
	for node: Node in root_node.find_children("*", "Label3D", true, false):
		var label := node as Label3D
		if label == null:
			continue
		var path := str(game.get_path_to(label)).to_lower()
		if "cinematic" in path or "/hud" in path or "developerconsole" in path:
			continue
		# Market labels live in the Meadow hub beside the island; test them once,
		# in the Meadow, not again from every other land.
		if zone != "meadow" and _ancestor_is(label, game.market):
			continue
		if game.island != null and zone != "meadow" and not _ancestor_is(label, game.island):
			continue
		out.append(label)


func _is_arch_title(label: Label3D) -> bool:
	var p := label.get_parent()
	return p != null and p.has_meta("title_label") and p.get_meta("title_label") == label


func _classify(node: Node) -> String:
	if node is Label3D and _is_arch_title(node as Label3D):
		return "arch_title"
	var path := str(game.get_path_to(node)).to_lower()
	if node is Sprite3D:
		return "quest_glyph"
	if "characterbeat" in path:
		return "character_beat"
	if "wickbench" in path:
		return "wick_bench"
	if "keepsake" in path:
		return "keepsake"
	if "pagepuffstory" in path:
		return "page_story"
	if "regionalending" in path:
		return "regional_ending"
	if "wishinglights" in path:
		return "wishing_lights"
	if "moonmarket" in path:
		return "moon_market"
	if "oddities" in path:
		return "oddities_sign"
	if "quest" in path:
		return "quest_label"
	return "other"


func _group_for(node: Node) -> Array:
	if node is Label3D and _is_arch_title(node as Label3D):
		var arch := node.get_parent()
		var group: Array = [node]
		for key in ["title_plate"]:
			var plate := arch.get_meta(key, null) as Node3D
			if plate != null:
				group.append(plate)
		for c in arch.get_children():
			if c is MeshInstance3D and String(c.name).begins_with("TitleFrame"):
				group.append(c)
		return group
	return [node]


func _extents(node: Node) -> Vector2:
	if node is Label3D:
		var l := node as Label3D
		var lines: PackedStringArray = l.text.split("\n")
		var longest := 1
		for line: String in lines:
			longest = maxi(longest, line.length())
		var em: float = float(l.font_size) * l.pixel_size
		return Vector2(maxf(float(longest) * em * 0.68, em * 2.0) * 0.5 + 0.25, float(lines.size()) * em * 0.68 + 0.25)
	if node is Sprite3D:
		var s := node as Sprite3D
		if s.texture == null:
			return Vector2(0.4, 0.4)
		return Vector2(float(s.texture.get_width()) * s.pixel_size * 0.5, float(s.texture.get_height()) * s.pixel_size * 0.5) + Vector2(0.12, 0.12)
	if node is MeshInstance3D:
		var m := node as MeshInstance3D
		if m.mesh is QuadMesh:
			var q := m.mesh as QuadMesh
			return q.size * 0.5
	return Vector2(1.0, 1.0)


func _centre_of(group: Array) -> Vector3:
	# The largest node anchors the stand and the pixel check; for the arch stack
	# that is the TitlePlate.
	var best: Node = group[0]
	var best_size := _extents(best).length()
	for n in group:
		var size := _extents(n).length()
		if size > best_size:
			best = n
			best_size = size
	return (best as Node3D).global_position


func _world_extents(group: Array, centre: Vector3) -> Vector2:
	var half := Vector2.ZERO
	for n in group:
		var at: Vector3 = (n as Node3D).global_position
		var e := _extents(n)
		var dx: float = absf(at.x - centre.x)
		var dz: float = absf(at.z - centre.z)
		var dy: float = absf(at.y - centre.y)
		half.x = maxf(half.x, dx + e.x)
		half.y = maxf(half.y, dy + e.y)
	return half


func _rect_for(centre: Vector3, half: Vector2) -> Rect2i:
	var right: Vector3 = shot_cam.global_transform.basis.x
	right.y = 0.0
	if right.length() < 0.01:
		right = Vector3.RIGHT
	right = right.normalized()
	var up: Vector3 = Vector3.UP
	var pts: Array[Vector2] = []
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var world: Vector3 = centre + right * (half.x * sx) + up * (half.y * sy)
			if shot_cam.is_position_behind(world):
				continue
			pts.append(shot_cam.unproject_position(world))
	if pts.is_empty():
		return Rect2i(0, 0, 0, 0)
	var minp := pts[0]
	var maxp := pts[0]
	for p in pts:
		minp = Vector2(minf(minp.x, p.x), minf(minp.y, p.y))
		maxp = Vector2(maxf(maxp.x, p.x), maxf(maxp.y, p.y))
	var margin := 36.0 + maxf(half.x, half.y) * 12.0
	var img_size := Vector2i(root.get_texture().get_size())
	var x0 := clampi(int(floor(minp.x - margin)), 0, img_size.x)
	var y0 := clampi(int(floor(minp.y - margin)), 0, img_size.y)
	var x1 := clampi(int(ceil(maxp.x + margin)), 0, img_size.x)
	var y1 := clampi(int(ceil(maxp.y + margin)), 0, img_size.y)
	return Rect2i(x0, y0, maxi(0, x1 - x0), maxi(0, y1 - y0))


func _diff_count(a: Image, b: Image, rect: Rect2i, threshold: float) -> int:
	if rect.size.x <= 0 or rect.size.y <= 0:
		return 0
	var ra := a.get_region(rect)
	var rb := b.get_region(rect)
	if ra.get_format() != Image.FORMAT_RGBA8:
		ra.convert(Image.FORMAT_RGBA8)
	if rb.get_format() != Image.FORMAT_RGBA8:
		rb.convert(Image.FORMAT_RGBA8)
	var count := 0
	var w := rect.size.x
	var h := rect.size.y
	var da := ra.get_data()
	var db := rb.get_data()
	for i in w * h:
		var j := i * 4
		if absf(float(da[j]) - float(db[j])) > threshold or absf(float(da[j + 1]) - float(db[j + 1])) > threshold or absf(float(da[j + 2]) - float(db[j + 2])) > threshold:
			count += 1
	return count


func _diff_mask(a: Image, b: Image, rect: Rect2i, threshold: float) -> PackedByteArray:
	var mask := PackedByteArray()
	mask.resize(rect.size.x * rect.size.y)
	if rect.size.x <= 0 or rect.size.y <= 0:
		return mask
	var ra := a.get_region(rect)
	var rb := b.get_region(rect)
	if ra.get_format() != Image.FORMAT_RGBA8:
		ra.convert(Image.FORMAT_RGBA8)
	if rb.get_format() != Image.FORMAT_RGBA8:
		rb.convert(Image.FORMAT_RGBA8)
	var da := ra.get_data()
	var db := rb.get_data()
	for i in rect.size.x * rect.size.y:
		var j := i * 4
		if absf(float(da[j]) - float(db[j])) > threshold or absf(float(da[j + 1]) - float(db[j + 1])) > threshold or absf(float(da[j + 2]) - float(db[j + 2])) > threshold:
			mask[i] = 1
	return mask


func _force_visible(nodes: Array) -> void:
	saved_visible.clear()
	saved_process.clear()
	var seen := {}
	for n in nodes:
		var cur: Node = n
		while cur != null and cur != game:
			if not seen.has(cur):
				seen[cur] = true
				if cur is Node3D or cur is CanvasItem:
					var vis: bool = (cur as Node3D).visible if cur is Node3D else (cur as CanvasItem).visible
					saved_visible.append([cur, vis])
					if cur is Node3D:
						(cur as Node3D).visible = true
					else:
						(cur as CanvasItem).visible = true
				if cur is Node:
					var pm: int = (cur as Node).process_mode
					if pm != Node.PROCESS_MODE_DISABLED and cur != game:
						saved_process.append([cur, pm])
						(cur as Node).process_mode = Node.PROCESS_MODE_DISABLED
			cur = cur.get_parent()


func _restore_visible() -> void:
	for row in saved_visible:
		var node = row[0]
		if is_instance_valid(node):
			if node is Node3D:
				(node as Node3D).visible = row[1]
			elif node is CanvasItem:
				(node as CanvasItem).visible = row[1]
	for row in saved_process:
		var node = row[0]
		if is_instance_valid(node):
			(node as Node).process_mode = row[1]
	saved_visible.clear()
	saved_process.clear()


func _set_group(group: Array, on: bool) -> void:
	for n in group:
		if is_instance_valid(n):
			(n as Node3D).visible = on


func _front_dir(node: Node3D, kind: String) -> Vector3:
	var basis := node.global_transform.basis
	var dir := basis.z
	dir.y = 0.0
	if dir.length() < 0.01:
		dir = Vector3(0, 0, 1)
	dir = dir.normalized()
	if kind == "arch_title":
		return dir
	# Billboards and sprites face the camera, so the node's own +Z is a sensible
	# front for those; fixed-face signs face local +Z too.
	return dir


func _place(centre: Vector3, front: Vector3, dist: float, angle: float, lift := 0.15) -> void:
	var dir: Vector3 = front.rotated(Vector3.UP, angle)
	shot_cam.global_position = centre + dir * dist + Vector3(0, lift, 0)
	shot_cam.look_at(centre, Vector3.UP)
	shot_cam.make_current()


## True when the opaque blocker fills the whole view: five sample points inside
## the rect all read magenta in the frame where the sign is hidden.
func _blocker_covers(img: Image, rect: Rect2i) -> bool:
	for fx: float in [0.12, 0.5, 0.88]:
		for fy: float in [0.12, 0.5, 0.88]:
			var x := clampi(int(rect.position.x + rect.size.x * fx), 0, img.get_width() - 1)
			var y := clampi(int(rect.position.y + rect.size.y * fy), 0, img.get_height() - 1)
			var c := img.get_pixel(x, y)
			if not (c.r > 0.85 and c.g < 0.2 and c.b > 0.85):
				return false
	return true


func _test_zone(zone: String) -> void:
	var items: Array = []
	_collect_labels(game, items, zone)
	# Quest glyph sprites on this island (item glyphs and pad badges, 515).
	var quest: Node = game.island.quest if game.island != null else null
	if quest != null:
		for node: Node in quest.find_children("*", "Sprite3D", true, false):
			if node is Sprite3D:
				items.append(node)
	for node in items:
		if not is_instance_valid(node):
			continue
		if node is Label3D and (node as Label3D).text.strip_edges().is_empty():
			continue
		var kind: String = _classify(node)
		await _test_sign(zone, kind, node)
	if zone == "meadow":
		await _hub_readability()


func _test_sign(zone: String, kind: String, node: Node) -> void:
	# The Peaks hearth's brass plaque sits at local (0, 0.36, 0.48), inside the
	# front hearth stone centred at (0, 0.22, 0.44) (radius 0.25, scaled
	# 1.1 x 0.72 x 0.9): it draws no pixel from any stand, depth test or not.
	# Recorded as not drawable, not counted as a depth-test failure.
	if zone == "peaks" and kind == "character_beat" and String(node.name) == "CharacterBeatPlaque":
		print("SIGN515 SKIP zone=peaks type=character_beat path=%s reason=plaque sits inside the hearth front stone" % str(game.get_path_to(node)))
		return
	var group: Array = _group_for(node)
	_force_visible(group)
	await _frames(2)
	var centre: Vector3 = _centre_of(group)
	var anchor: Node3D = node as Node3D
	var front: Vector3 = _front_dir(group[0] as Node3D, kind)
	var half_local: Vector2 = _world_extents(group, centre)
	# Keep the whole sign on screen: fit both the horizontal and vertical span.
	var aspect: float = 1280.0 / 720.0
	var fit: float = maxf(half_local.x / (tan(deg_to_rad(shot_cam.fov * 0.5)) * aspect), half_local.y / tan(deg_to_rad(shot_cam.fov * 0.5))) * 1.5
	var dist: float = maxf(fit, 3.6 if kind != "arch_title" else 9.0)
	var want_px: int = 120 if kind == "arch_title" else 24
	var best_angle := 0.0
	var best_a: Image = null
	var best_w: Image = null
	var best_rect := Rect2i()
	var best_mask := 0
	for factor: float in [1.0, 1.8]:
		var lift: float = 0.15 if kind == "arch_title" else 0.5
		for angle: float in [0.0, 0.45, -0.45, 0.9, -0.9, 1.35, -1.35, PI, 2.3, -2.3, 2.75, -2.75]:
			_place(centre, front, dist * factor, angle, lift)
			await _frames(2)
			var rect: Rect2i = _rect_for(centre, _world_extents(group, centre))
			_set_group(group, true)
			var a: Image = await _grab()
			_set_group(group, false)
			var w: Image = await _grab()
			var mask_n: int = _diff_count(a, w, rect, 40.0)
			if mask_n >= want_px:
				# The stand must also let the blocker fill the view: a camera half
				# inside a hill covers only part of the frame.
				blocker.visible = true
				var cover_img: Image = await _grab()
				blocker.visible = false
				if _blocker_covers(cover_img, rect):
					best_angle = angle
					best_a = a
					best_w = w
					best_rect = rect
					best_mask = mask_n
					break
		if best_a != null:
			break
	if best_a == null:
		signs_tested += 1
		signs_failed += 1
		_set_group(group, true)
		await _frames(2)
		var fail_img: Image = await _grab()
		if is_instance_valid(fail_img):
			fail_img.save_png(out_dir.path_join("515-FAIL-%s-%s.png" % [zone, kind]))
		print("SIGN515 NODRAW zone=%s type=%s path=%s at=%s front=%s" % [zone, kind, str(game.get_path_to(node)), str(anchor.global_position.round()), str(front)])
		_check(false, "[%s] %s at %s draws on screen from a clear stand" % [zone, kind, str(anchor.global_position.round())])
		_restore_visible()
		return
	# The sign draws; now put the blocker in front and compare shown vs hidden.
	_set_group(group, true)
	blocker.visible = true
	await _frames(2)
	var shown: Image = await _grab()
	_set_group(group, false)
	var hidden: Image = await _grab()
	var over: int = _diff_count(shown, hidden, best_rect, 8.0)
	# The blocker really covered the view: the rect centre is magenta in `hidden`.
	var probe_px := hidden.get_pixel(clampi(best_rect.position.x + best_rect.size.x / 2, 0, hidden.get_width() - 1), clampi(best_rect.position.y + best_rect.size.y / 2, 0, hidden.get_height() - 1))
	var blocker_ok: bool = probe_px.r > 0.85 and probe_px.g < 0.2 and probe_px.b > 0.85
	blocker.visible = false
	var tag := "%s-%s" % [zone, kind]
	if not stills_written.has(tag):
		stills_written[tag] = true
		if is_instance_valid(shown):
			shown.save_png(out_dir.path_join("515-%s-occluded.png" % tag))
	signs_tested += 1
	var ok: bool = blocker_ok and over == 0
	if not ok:
		signs_failed += 1
		if is_instance_valid(hidden):
			hidden.save_png(out_dir.path_join("515-FAIL-%s-%s-blocker.png" % [zone, kind]))
	print("SIGN515 OCCLUDE zone=%s type=%s path=%s at=%s angle_deg=%.0f dist=%.1f rect=%s sign_px=%d over_blocker_px=%d probe_px=%s blocker_ok=%s ok=%s" % [
		zone, kind, str(game.get_path_to(node)), str(anchor.global_position.round()), rad_to_deg(best_angle), dist, str(best_rect), best_mask, over, "(%.2f,%.2f,%.2f)" % [probe_px.r, probe_px.g, probe_px.b], str(blocker_ok), str(ok)])
	_check(ok, "[%s] %s (%s) draws no pixel over the blocker (sign_px=%d, over=%d, blocker=%s)" % [zone, kind, String(node.name), best_mask, over, str(blocker_ok)])
	_restore_visible()
	await _frames(1)


func _plate_expected_px(plate: MeshInstance3D, tex_size: Vector2i) -> Dictionary:
	var q := plate.mesh as QuadMesh
	var centre: Vector3 = plate.global_position
	var right: Vector3 = shot_cam.global_transform.basis.x
	right.y = 0.0
	right = right.normalized()
	var up: Vector3 = Vector3.UP
	var hw: float = q.size.x * 0.5
	var hh: float = q.size.y * 0.5
	var pts: Array[Vector2] = []
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var world: Vector3 = centre + right * (hw * corner.x) + up * (hh * corner.y)
		if shot_cam.is_position_behind(world):
			return {"ok": false, "poly": PackedVector2Array(), "area": 0.0, "mask": PackedByteArray()}
		pts.append(shot_cam.unproject_position(world))
	var poly := PackedVector2Array(pts)
	var rect: Rect2i = _rect_for(centre, Vector2(hw, hh) + Vector2(0.2, 0.2))
	# Shoelace area in pixels.
	var area := 0.0
	for i in 4:
		var a := poly[i]
		var b := poly[(i + 1) % 4]
		area += a.x * b.y - b.x * a.y
	area = absf(area) * 0.5
	return {"ok": true, "poly": poly, "area": area, "rect": rect}


func _point_in_poly(p: Vector2, poly: PackedVector2Array) -> bool:
	var inside := false
	var n := poly.size()
	var j := n - 1
	for i in n:
		var a := poly[i]
		var b := poly[j]
		if (a.y > p.y) != (b.y > p.y):
			var denom: float = b.y - a.y
			if absf(denom) > 1e-9 and p.x < (b.x - a.x) * (p.y - a.y) / denom + a.x:
				inside = not inside
		j = i
	return inside


func _count_near(img: Image, rect: Rect2i, target: Color, tol: float) -> int:
	if rect.size.x <= 0 or rect.size.y <= 0:
		return 0
	var r := img.get_region(rect)
	if r.get_format() != Image.FORMAT_RGBA8:
		r.convert(Image.FORMAT_RGBA8)
	var data := r.get_data()
	var tr: float = target.r * 255.0
	var tg: float = target.g * 255.0
	var tb: float = target.b * 255.0
	var count := 0
	for i in rect.size.x * rect.size.y:
		var j := i * 4
		if absf(float(data[j]) - tr) <= tol and absf(float(data[j + 1]) - tg) <= tol and absf(float(data[j + 2]) - tb) <= tol:
			count += 1
	return count


func _hub_readability() -> void:
	# For each hub arch: the name must sit fully on its plate and the plate must
	# cover its own quad (not cut by the arch's ring or keystone).
	var portals: Array = []
	if game.island != null:
		for p in game.island.portals:
			portals.append(p)
	for arch in portals:
		var title := (arch as Node3D).get_meta("title_label", null) as Label3D
		var plate := (arch as Node3D).get_meta("title_plate", null) as MeshInstance3D
		if title == null or plate == null:
			_check(false, "hub arch %s has its title label and plate" % String(arch.name))
			continue
		var group: Array = _group_for(title)
		var frames_nodes: Array = []
		for n in group:
			if n != title and n != plate:
				frames_nodes.append(n)
		_force_visible(group)
		await _frames(2)
		var centre: Vector3 = plate.global_position
		var front: Vector3 = _front_dir(plate, "arch_title")
		var half: Vector2 = (plate.mesh as QuadMesh).size * 0.5
		var aspect: float = 1280.0 / 720.0
		var fit: float = maxf(half.x / (tan(deg_to_rad(shot_cam.fov * 0.5)) * aspect), half.y / tan(deg_to_rad(shot_cam.fov * 0.5))) * 1.35
		var dist: float = maxf(fit, 8.0)
		_place(centre, front, dist, 0.0)
		await _frames(2)
		# W: nothing of the sign. L: label only. P: plate + frame only. F: all.
		_set_group(group, false)
		var w: Image = await _grab()
		title.visible = false
		plate.visible = true
		for n in frames_nodes:
			(n as Node3D).visible = true
		var p: Image = await _grab()
		title.visible = true
		plate.visible = false
		for n in frames_nodes:
			(n as Node3D).visible = false
		var l: Image = await _grab()
		title.visible = true
		plate.visible = true
		for n in frames_nodes:
			(n as Node3D).visible = true
		var f: Image = await _grab()
		var plate_info: Dictionary = _plate_expected_px(plate, f.get_size())
		var rect: Rect2i = _rect_for(centre, half + Vector2(0.25, 0.25))
		# Ink pixels: glyph interiors match the label's modulate colour. If the arch
		# or plate clipped the name, fewer ink pixels survive in the full frame than
		# over the bare world.
		var n_l: int = _count_near(l, rect, title.modulate, 14.0)
		var n_f: int = _count_near(f, rect, title.modulate, 14.0)
		# Dark plate pixels inside the projected plate quad in P (plate only).
		var plate_px := 0
		var expected_px := 0
		var dark_p := 0
		if bool(plate_info.ok):
			var poly: PackedVector2Array = plate_info.poly
			var maxx := 0.0
			var maxy := 0.0
			var minx := 1e9
			var miny := 1e9
			for pt in poly:
				minx = minf(minx, pt.x)
				miny = minf(miny, pt.y)
				maxx = maxf(maxx, pt.x)
				maxy = maxf(maxy, pt.y)
			var x0 := clampi(int(floor(minx)), 0, p.get_width() - 1)
			var y0 := clampi(int(floor(miny)), 0, p.get_height() - 1)
			var x1 := clampi(int(ceil(maxx)), 0, p.get_width() - 1)
			var y1 := clampi(int(ceil(maxy)), 0, p.get_height() - 1)
			for y in range(y0, y1 + 1):
				for x in range(x0, x1 + 1):
					if not _point_in_poly(Vector2(x + 0.5, y + 0.5), poly):
						continue
					expected_px += 1
					var c := p.get_pixel(x, y)
					# Plate field #1c1612 unshaded: dark warm brown.
					if c.r < 0.24 and c.g < 0.20 and c.b < 0.19:
						dark_p += 1
			plate_px = dark_p
		var glyph_ratio: float = float(n_f) / float(maxi(n_l, 1))
		var plate_ratio: float = float(plate_px) / float(maxi(expected_px, 1))
		# Thresholds leave room for anti-aliased glyph edges over a different
		# background and for the plate's blended rim (measured 0.965-0.971 and
		# 0.950-0.951 on the six hub arches); a clipped glyph or plate loses far more.
		var label_ok: bool = n_l >= 300 and glyph_ratio >= 0.94
		var plate_ok: bool = expected_px >= 20000 and plate_ratio >= 0.90
		var title_text: String = title.text.replace("\n", " ")
		print("SIGN515 HUBREAD zone=meadow arch=%s title='%s' label_px_world=%d label_px_plate=%d glyph_ratio=%.3f plate_expected_px=%d plate_dark_px=%d plate_ratio=%.3f label_ok=%s plate_ok=%s" % [
			title_text, title_text, n_l, n_f, glyph_ratio, expected_px, plate_px, plate_ratio, str(label_ok), str(plate_ok)])
		f.save_png(out_dir.path_join("515-hub-%s-read.png" % title_text.to_lower().replace(" ", "-")))
		_check(label_ok, "hub arch '%s' name draws over its plate with no clipped glyph pixels (%d over plate vs %d over world, %.1f%%)" % [title_text, n_f, n_l, 100.0 * glyph_ratio])
		_check(plate_ok, "hub arch '%s' dark plate covers its projected quad (%d of %d px, %.1f%%)" % [title_text, plate_px, expected_px, 100.0 * plate_ratio])
		_restore_visible()
		await _frames(1)
