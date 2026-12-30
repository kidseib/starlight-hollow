extends "res://tools/qa/qa_base.gd"

## Piece 695b (same probe as 695, 695b still prefix): measure how the Grove push-roll stand and its ring read from the
## path. Windowed. For each view and each hour it prints the ring's on-screen
## size (projected pixel bbox of the torus), the stand's projected bbox, the
## visible stand pixels (frame with the stand shown minus the same frame with
## the stand hidden), the visible ring pixels, and the ring's brightness on the
## shown frame. If STARLIGHT_QA_695_STILLS=1 it saves the shown frame per view.
## Env:
##   STARLIGHT_QA_695_TAG    before | after (still/AAR name only)
##   STARLIGHT_QA_695_STILLS 1 to save stills
## Prints lines tagged ROLL695.

const ELBOW := Vector3(18.0, 0.0, 12.0)
const TRAIL_SPOT := Vector3(29.0, 0.0, 7.0)
const HOURS := ["green-noon", "dusk", "night"]

var tag := "cur"
var want_stills := false
var stand = null


func _scenario() -> void:
	tag = OS.get_environment("STARLIGHT_QA_695_TAG")
	if tag.is_empty():
		tag = "cur"
	want_stills = OS.get_environment("STARLIGHT_QA_695_STILLS") == "1"
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_force_play()
		await _frames(2)
	_force_play()
	await _seconds(0.5)
	game._load_island("grove")
	await _seconds(0.4)
	var until := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.island) and game.island.id == "grove" and explorer.active \
				and not bool(game.warmup_running) and not bool(game.travel_queued) \
				and (DisplayServer.get_name() == "headless" or bool(game.get("warmup_done"))) \
				and game.find_child("LoadingSplash", true, false) == null:
			break
		await process_frame
	await _seconds(1.0)
	_force_play()
	game.hud.visible = false
	stand = root.get_tree().get_first_node_in_group("roll_stands")
	if stand == null:
		_check(false, "Grove roll stand present")
		_complete()
		return
	var mc: Dictionary = stand.mesh_cost()
	print("ROLL695 stand draws=%d tris=%d materials=%d lights=%d" % [int(mc.draws), int(mc.tris), _material_count(), _light_count()])

	# 1. The real arrival: the pose the game gives the child on arriving in the Grove.
	var arrival_pos: Vector3 = explorer.global_position
	var arrival_yaw: float = explorer.rotation.y
	await _settle_cam()
	for hour in HOURS:
		game.island.hour.apply_hour(hour, false)
		await _seconds(0.6)
		await _measure(hour, "arrival", arrival_yaw, Vector3.INF, hour in ["green-noon", "dusk"])
	# Same arrival spot, turned to look at the stand.
	await _place_xy(arrival_pos.x, arrival_pos.z, arrival_yaw)
	_aim_shot_at(_stand_mid(0.4))
	await _settle_cam()
	for hour in HOURS:
		game.island.hour.apply_hour(hour, false)
		await _seconds(0.6)
		await _measure(hour, "spawn_look", 0.0, _stand_mid(0.4), false)

	# 2. Walk in from the spawn along the real trail toward the elbow, as a child does.
	await _place_xy(arrival_pos.x, arrival_pos.z, arrival_yaw)
	await _secs(0.3)
	await _stroll_to(ELBOW, 8.0)
	await _seconds(0.4)
	var elbow_pos: Vector3 = explorer.global_position
	var walk_dir: Vector3 = Vector3(elbow_pos.x - arrival_pos.x, 0.0, elbow_pos.z - arrival_pos.z).normalized()
	var walk_yaw := atan2(-walk_dir.x, -walk_dir.z)
	# The view a child has while walking the trail past the elbow (not turned to the stand).
	_face_yaw(walk_yaw, 0.0)
	await _settle_cam()
	for hour in HOURS:
		game.island.hour.apply_hour(hour, false)
		await _seconds(0.6)
		await _measure(hour, "elbow_walk", walk_yaw, Vector3.INF, false)
	# The stand 21.8 m away from the elbow, looking at it.
	_aim_shot_at(_stand_mid(0.4))
	await _settle_cam()
	for hour in HOURS:
		game.island.hour.apply_hour(hour, false)
		await _seconds(0.6)
		await _measure(hour, "elbow_look", walk_yaw, _stand_mid(0.4), true)
	# 3. Eye level at the elbow (21.8 m from the stand mid, ~22 m from the ring):
	# the real first-person view a child gets standing there.
	await _place_xy(elbow_pos.x, elbow_pos.z, walk_yaw)
	explorer.toggle_view()
	await _frames(4)
	_aim_at(stand.ring_mesh.global_position + Vector3(0.0, 0.10, 0.0))
	await _settle_cam()
	_aim_at(stand.ring_mesh.global_position + Vector3(0.0, 0.10, 0.0))
	await _frames(6)
	for hour in HOURS:
		game.island.hour.apply_hour(hour, false)
		await _seconds(0.6)
		await _measure(hour, "elbow_eye", walk_yaw, stand.ring_mesh.global_position, true)
	explorer.toggle_view()
	await _frames(6)
	# 4. The 9 m trail spot (same view as 690a still 01).
	await _place_xy(TRAIL_SPOT.x, TRAIL_SPOT.z, 0.0)
	_aim_shot_at(_stand_mid(0.35))
	await _settle_cam()
	for hour in ["green-noon", "dusk"]:
		game.island.hour.apply_hour(hour, false)
		await _seconds(0.6)
		await _measure(hour, "trail_spot", 0.0, _stand_mid(0.35), true)
	_complete()


func _force_play() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	if is_instance_valid(game.hud):
		game.hud.hide_menu()
		game.hud.visible = false
	paused = false
	explorer.set_active(true)


func _material_count() -> int:
	var seen: Array = []
	for n in stand.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		var mat: Material = g.material_override
		if mat == null and g is MeshInstance3D and g.mesh != null and g.mesh.get_surface_count() > 0:
			mat = g.mesh.surface_get_material(0)
		if mat != null and not seen.has(mat):
			seen.append(mat)
	return seen.size()


func _light_count() -> int:
	var n := 0
	for c in stand.find_children("*", "Light3D", true, false):
		n += 1
	return n


func _light_info() -> String:
	for c in stand.find_children("*", "Light3D", true, false):
		if c is OmniLight3D:
			return "omni energy=%.2f range=%.1f color=%s" % [c.light_energy, c.omni_range, c.light_color.to_html(false)]
		if c is Light3D:
			return "light energy=%.2f color=%s" % [c.light_energy, c.light_color.to_html(false)]
	return "none"


func _stand_mid(up: float) -> Vector3:
	return stand.from_at.lerp(stand.ring_at, 0.5) + Vector3(0.0, up, 0.0)


func _place_xy(x: float, z: float, yaw: float) -> void:
	_force_play()
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(x, game.island._ground_at(x, z) + 0.06, z)
	explorer.rotation.y = yaw
	explorer.look_pitch = -0.10
	explorer._chase_started = false
	await _frames(14)


func _face_yaw(yaw: float, pitch: float) -> void:
	explorer.rotation.y = yaw
	explorer.look_pitch = clampf(pitch, -explorer.LOOK_PITCH_LIMIT, explorer.LOOK_PITCH_LIMIT)
	explorer._chase_started = false


func _settle_cam() -> void:
	for i in 34:
		await physics_frame


func _secs(amount: float) -> void:
	await _seconds(amount)


func _stroll_to(target: Vector3, seconds: float) -> void:
	var until := Time.get_ticks_msec() + int(seconds * 1000.0)
	_key(KEY_W, true)
	while Time.get_ticks_msec() < until:
		await physics_frame
		var p: Vector3 = explorer.global_position
		if Vector2(p.x - target.x, p.z - target.z).length() < 0.35:
			break
		explorer.rotation.y = atan2(-(target.x - p.x), -(target.z - p.z))
	_key(KEY_W, false)
	await _seconds(0.3)


func _grab() -> Image:
	for i in 2:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	return img


func _measure(hour: String, view: String, _yaw: float, _aim: Vector3, save_still: bool) -> void:
	var cam: Camera3D = explorer.camera
	game.hud.visible = false
	var img_on: Image = await _grab()
	# unproject_position returns the logical viewport (project stretch), not the
	# captured window pixels: scale by the ratio between the two.
	var vps: Vector2 = root.get_visible_rect().size
	var pscale := Vector2(float(img_on.get_width()) / vps.x, float(img_on.get_height()) / vps.y)
	if want_stills and save_still and DisplayServer.get_name() != "headless":
		var png := out_dir.path_join("695b-%s-%s-%s.png" % [tag, hour, view])
		img_on.save_png(png)
	# Ring torus: sample the real surface (major x minor) and project it.
	var tm: TorusMesh = stand.ring_mesh.mesh
	var sc: float = stand.ring_mesh.scale.x
	var major: float = (tm.inner_radius + tm.outer_radius) * 0.5 * sc
	var tube: float = (tm.outer_radius - tm.inner_radius) * 0.5 * sc
	var xt: Transform3D = stand.ring_mesh.global_transform
	var rmin := Vector2(99999, 99999)
	var rmax := Vector2(-99999, -99999)
	var behind := false
	for i in 16:
		var th := TAU * float(i) / 16.0
		for j in 8:
			var ph := TAU * float(j) / 8.0
			var lp := Vector3((major + tube * cos(ph)) * cos(th), tube * sin(ph), (major + tube * cos(th)) * sin(th))
			var wp: Vector3 = xt * lp
			if cam.is_position_behind(wp):
				behind = true
				continue
			var sp: Vector2 = cam.unproject_position(wp) * pscale
			rmin = Vector2(minf(rmin.x, sp.x), minf(rmin.y, sp.y))
			rmax = Vector2(maxf(rmax.x, sp.x), maxf(rmax.y, sp.y))
	var ring_w := rmax.x - rmin.x if not behind else -1.0
	var ring_h := rmax.y - rmin.y if not behind else -1.0
	# Stand silhouette bbox (all of the stand's geometry).
	var smin := Vector2(99999, 99999)
	var smax := Vector2(-99999, -99999)
	for n in stand.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		if not g.visible:
			continue
		var bb: AABB = g.get_aabb()
		for k in 8:
			var wp2: Vector3 = g.global_transform * bb.get_endpoint(k)
			if cam.is_position_behind(wp2):
				continue
			var sp2: Vector2 = cam.unproject_position(wp2) * pscale
			smin = Vector2(minf(smin.x, sp2.x), minf(smin.y, sp2.y))
			smax = Vector2(maxf(smax.x, sp2.x), maxf(smax.y, sp2.y))
	# Hide the stand (and any child glow light) and grab the same frame again.
	stand.visible = false
	var img_off: Image = await _grab()
	stand.visible = true
	for i in 2:
		await process_frame
	var w := img_on.get_width()
	var h := img_on.get_height()
	var a := img_on.get_data()
	var b := img_off.get_data()
	var margin := 48
	# Region to scan: stand bbox + ring bbox + glow margin.
	var gx0 := int(floor(minf(smin.x, rmin.x) - margin))
	var gy0 := int(floor(minf(smin.y, rmin.y) - margin))
	var gx1 := int(ceil(maxf(smax.x, rmax.x) + margin))
	var gy1 := int(ceil(maxf(smax.y, rmax.y) + margin))
	var stand_px := 0
	var ring_px := 0
	var ring_region := 0
	var ring_region_lit := 0
	var sum_r := 0.0
	var sum_g := 0.0
	var sum_b := 0.0
	var max_lum := 0.0
	var lum_sum := 0.0
	var bright := 0
	var rx0 := int(floor(rmin.x)) - 2
	var ry0 := int(floor(rmin.y)) - 2
	var rx1 := int(ceil(rmax.x)) + 2
	var ry1 := int(ceil(rmax.y)) + 2
	for y in range(clampi(gy0, 0, h), clampi(gy1, 0, h)):
		for x in range(clampi(gx0, 0, w), clampi(gx1, 0, w)):
			var o := (y * w + x) * 3
			var dr := absi(int(a[o]) - int(b[o]))
			var dg := absi(int(a[o + 1]) - int(b[o + 1]))
			var db := absi(int(a[o + 2]) - int(b[o + 2]))
			if maxi(dr, maxi(dg, db)) < 10:
				continue
			stand_px += 1
			if x >= rx0 and x <= rx1 and y >= ry0 and y <= ry1:
				ring_px += 1
				var r := float(a[o])
				var gg := float(a[o + 1])
				var bb2 := float(a[o + 2])
				var lum := 0.299 * r + 0.587 * gg + 0.114 * bb2
				max_lum = maxf(max_lum, lum)
				lum_sum += lum
				sum_r += r
				sum_g += gg
				sum_b += bb2
				bright += 1
	for y in range(clampi(ry0, 0, h), clampi(ry1, 0, h)):
		for x in range(clampi(rx0, 0, w), clampi(rx1, 0, w)):
			ring_region += 1
			var o2 := (y * w + x) * 3
			var dr2 := absi(int(a[o2]) - int(b[o2]))
			var dg2 := absi(int(a[o2 + 1]) - int(b[o2 + 1]))
			var db2 := absi(int(a[o2 + 2]) - int(b[o2 + 2]))
			if maxi(dr2, maxi(dg2, db2)) >= 10:
				ring_region_lit += 1
	var dist_ring: float = cam.global_position.distance_to(stand.ring_mesh.global_position)
	if OS.get_environment("STARLIGHT_QA_695_DIFF") == "1" and view == "trail_spot":
		var dbg := img_on.duplicate()
		for y in range(clampi(gy0, 0, h), clampi(gy1, 0, h)):
			for x in range(clampi(gx0, 0, w), clampi(gx1, 0, w)):
				var od := (y * w + x) * 3
				var dd := maxi(absi(int(a[od]) - int(b[od])), maxi(absi(int(a[od + 1]) - int(b[od + 1])), absi(int(a[od + 2]) - int(b[od + 2]))))
				if dd >= 10:
					dbg.set_pixel(x, y, Color(1, 0, 0))
		for y in range(clampi(ry0, 0, h), clampi(ry1, 0, h)):
			for x in [clampi(rx0, 0, w - 1), clampi(rx1, 0, w - 1)]:
				dbg.set_pixel(x, y, Color(0, 1, 1))
		for x in range(clampi(rx0, 0, w), clampi(rx1, 0, w)):
			for y in [clampi(ry0, 0, h - 1), clampi(ry1, 0, h - 1)]:
				dbg.set_pixel(x, y, Color(0, 1, 1))
		dbg.save_png(out_dir.path_join("695-debug-diff-%s-%s.png" % [tag, view]))
	var mean_rgb := "0,0,0"
	var mean_lum := 0.0
	if bright > 0:
		mean_rgb = "%.0f,%.0f,%.0f" % [sum_r / float(bright), sum_g / float(bright), sum_b / float(bright)]
		mean_lum = lum_sum / float(bright)
	print("ROLL695 tag=%s hour=%s view=%s img=%dx%d vis=%.0fx%.0f child=(%.1f,%.1f) cam=(%.1f,%.1f,%.1f) fov=%.1f dist_ring=%.1f ring_outer_r=%.2f ring_tube=%.2f ring_px_w=%.1f ring_px_h=%.1f ring_bbox=(%.0f,%.0f)-(%.0f,%.0f) stand_bbox=(%.0f,%.0f)-(%.0f,%.0f) ring_region_px=%d ring_visible_px=%d ring_max_lum=%.1f ring_mean_lum=%.1f ring_rgb=(%s) stand_px=%d/%d behind_cam=%s light=[%s]" % [
		tag, hour, view, w, h, vps.x, vps.y, explorer.global_position.x, explorer.global_position.z,
		cam.global_position.x, cam.global_position.y, cam.global_position.z, cam.fov,
		dist_ring, float(tm.outer_radius) * sc, tube * 2.0, ring_w, ring_h,
		rmin.x, rmin.y, rmax.x, rmax.y, smin.x, smin.y, smax.x, smax.y,
		ring_region, ring_px, max_lum, mean_lum, mean_rgb,
		stand_px, (clampi(gy1, 0, h) - clampi(gy0, 0, h)) * (clampi(gx1, 0, w) - clampi(gx0, 0, w)), str(behind), _light_info()])
