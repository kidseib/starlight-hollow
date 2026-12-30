extends "res://tools/qa/qa_base.gd"

## Piece 703 probe: stand lit hoop night look (peak, shape) before/after.
## Loads Grove at the fresh arrival pose (no teleport), measures the ring at the
## arrival camera and at the 21.8 m path eye view (noon + night, unlit + lit),
## plus a side view and the chase view with stills. The lit column is produced
## with the stand's own _seat() while the child is back at the arrival pose.
## Prints QA703 lines. Args: <still_dir> [tag]. Env: STARLIGHT_QA_703_TAG.

const HOURS_SHOW := ["green-noon", "night"]
const ELBOW := Vector3(18.0, 0.0, 12.0)

var stand = null
var still_dir := ""
var tag := "run"
var arrival_pos := Vector3.ZERO
var arrival_yaw := 0.0
var arrival_pitch := 0.0
var fresh_cam := Vector3.ZERO
var side_cam: Camera3D = null


func _scenario() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		still_dir = args[0]
	tag = OS.get_environment("STARLIGHT_QA_703_TAG")
	if tag.is_empty():
		tag = "run"
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_force_play()
		await _frames(2)
	_force_play()
	await _seconds(0.5)
	game._load_island("grove")
	await _wait_island("grove")
	_force_play()
	game.hud.visible = false
	stand = root.get_tree().get_first_node_in_group("roll_stands")
	if stand == null:
		_check(false, "Grove roll stand present")
		_complete()
		return
	var vps: Vector2 = root.get_visible_rect().size
	print("QA703 window tag=%s image=%dx%d logical_visible_rect=%.0fx%.0f display=%s" % [
		tag, root.get_texture().get_width(), root.get_texture().get_height(), vps.x, vps.y, DisplayServer.get_name()])
	await _settle_cam()
	arrival_pos = explorer.global_position
	arrival_yaw = explorer.rotation.y
	arrival_pitch = explorer.look_pitch
	fresh_cam = explorer.camera.global_position
	print("QA703 fresh_arrival child=(%.3f,%.3f,%.3f) yaw=%.4f pitch=%.4f cam=(%.3f,%.3f,%.3f) cam_dist_ring=%.2f" % [
		arrival_pos.x, arrival_pos.y, arrival_pos.z, arrival_yaw, arrival_pitch,
		fresh_cam.x, fresh_cam.y, fresh_cam.z, fresh_cam.distance_to(stand.ring_mesh.global_position)])
	# --- unlit arrival at the fresh camera (no teleport)
	for hour in HOURS_SHOW:
		game.island.hour.apply_hour(hour, false)
		await _seconds(0.6)
		await _measure("arrival", hour, "unlit", true)
	# --- unlit path 21.8 m eye and side view
	for hour in HOURS_SHOW:
		game.island.hour.apply_hour(hour, false)
		await _seconds(0.5)
		await _measure("path21_8", hour, "unlit", true)
		await _measure("side", hour, "unlit", true)
	# --- back to the arrival pose (third person), then seat with the stand's own _seat()
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	await _place(arrival_pos.x, arrival_pos.z, arrival_yaw, arrival_pitch)
	await _settle_cam()
	var now_cam: Vector3 = explorer.camera.global_position
	print("QA703 restore_arrival cam=(%.3f,%.3f,%.3f) cam_delta=%.4f" % [
		now_cam.x, now_cam.y, now_cam.z, now_cam.distance_to(fresh_cam)])
	_check(now_cam.distance_to(fresh_cam) < 0.05 and explorer.third_person,
		"Restored arrival camera matches the fresh arrival camera (delta %.4f m)" % now_cam.distance_to(fresh_cam))
	game.island.hour.apply_hour("green-noon", false)
	await _seconds(0.3)
	if not bool(stand.homed):
		stand._seat()
	await _seconds(1.4)
	_check(bool(stand.lit) and bool(stand.homed), "Stone seated and ring lit while the child stays at arrival")
	_facts()
	# --- lit arrival at the same camera
	for hour in HOURS_SHOW:
		game.island.hour.apply_hour(hour, false)
		await _seconds(0.6)
		await _measure("arrival", hour, "lit", true)
	# --- lit path 21.8 m eye, side view, chase view
	for hour in HOURS_SHOW:
		game.island.hour.apply_hour(hour, false)
		await _seconds(0.5)
		await _measure("path21_8", hour, "lit", true)
		await _measure("side", hour, "lit", true)
		await _measure("chase", hour, "lit", true)
	_facts()
	_complete()


func _settle_cam() -> void:
	for i in 34:
		await physics_frame


func _force_play() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	if is_instance_valid(game.hud):
		game.hud.hide_menu()
		game.hud.visible = false
	paused = false
	explorer.set_active(true)


func _wait_island(id: String) -> void:
	var until := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.island) and game.island.id == id and explorer.active \
				and not bool(game.warmup_running) and not bool(game.travel_queued) \
				and (DisplayServer.get_name() == "headless" or bool(game.get("warmup_done"))) \
				and game.find_child("LoadingSplash", true, false) == null:
			break
		await process_frame
	await _seconds(1.0)
	_force_play()
	game.hud.visible = false


func _place(x: float, z: float, yaw: float, pitch: float = -0.10) -> void:
	_force_play()
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(x, game.island._ground_at(x, z) + 0.06, z)
	explorer.rotation.y = yaw
	explorer.look_pitch = pitch
	explorer._chase_started = false
	await _frames(14)


func _grab() -> Image:
	for i in 2:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	return img


func _still(name_text: String) -> void:
	if still_dir.is_empty() or DisplayServer.get_name() == "headless":
		return
	for i in 3:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	img.save_png(still_dir.path_join(name_text))


func _ring_box(cam: Camera3D, pscale: Vector2, n: int, m: int) -> Array:
	var mi: MeshInstance3D = stand.ring_mesh
	var tm: TorusMesh = mi.mesh as TorusMesh
	var major: float = (float(tm.inner_radius) + float(tm.outer_radius)) * 0.5
	var tube: float = (float(tm.outer_radius) - float(tm.inner_radius)) * 0.5
	var xt: Transform3D = mi.global_transform
	var rmin := Vector2(99999, 99999)
	var rmax := Vector2(-99999, -99999)
	for i in n:
		var th := TAU * float(i) / float(n)
		for j in m:
			var ph := TAU * float(j) / float(m)
			var radius := major + tube * cos(ph)
			var wp: Vector3 = xt * Vector3(radius * cos(th), tube * sin(ph), radius * sin(th))
			if cam.is_position_behind(wp):
				continue
			var sp: Vector2 = cam.unproject_position(wp) * pscale
			rmin = Vector2(minf(rmin.x, sp.x), minf(rmin.y, sp.y))
			rmax = Vector2(maxf(rmax.x, sp.x), maxf(rmax.y, sp.y))
	return [rmin, rmax]


func _vis(img_on: Image, img_off: Image, x0: int, y0: int, x1: int, y1: int) -> Dictionary:
	var w := img_on.get_width()
	var h := img_on.get_height()
	var a := img_on.get_data()
	var b := img_off.get_data()
	var lums: Array = []
	var max_ch := 0.0
	var clip := 0
	var sum_r := 0.0
	var sum_g := 0.0
	var sum_b := 0.0
	var top := []
	for y in range(clampi(y0, 0, h), clampi(y1, 0, h)):
		for x in range(clampi(x0, 0, w), clampi(x1, 0, w)):
			var o := (y * w + x) * 3
			var dr := absi(int(a[o]) - int(b[o]))
			var dg := absi(int(a[o + 1]) - int(b[o + 1]))
			var db := absi(int(a[o + 2]) - int(b[o + 2]))
			if maxi(dr, maxi(dg, db)) < 10:
				continue
			var r := float(a[o])
			var gg := float(a[o + 1])
			var bb := float(a[o + 2])
			var mc := maxf(r, maxf(gg, bb))
			max_ch = maxf(max_ch, mc)
			if mc >= 250.0:
				clip += 1
			if top.size() < 6 or mc > float(top[top.size() - 1][0]):
				top.append([mc, x, y, int(r), int(gg), int(bb)])
				top.sort_custom(func(p, q): return float(p[0]) > float(q[0]))
				if top.size() > 6:
					top.resize(6)
			lums.append(0.299 * r + 0.587 * gg + 0.114 * bb)
			sum_r += r
			sum_g += gg
			sum_b += bb
	var top_txt := ""
	for tp in top:
		top_txt += "%d:(%d,%d)=%d,%d,%d " % [int(tp[0]), int(tp[1]), int(tp[2]), int(tp[3]), int(tp[4]), int(tp[5])]
	var d := {"n": lums.size(), "max_lum": 0.0, "mean_lum": 0.0, "p90_lum": 0.0, "max_ch": max_ch,
		"clip_px": clip, "rgb": "0,0,0", "top": top_txt}
	if lums.size() > 0:
		lums.sort()
		d.max_lum = float(lums[lums.size() - 1])
		d.p90_lum = float(lums[int(floor(float(lums.size() - 1) * 0.9))])
		var s := 0.0
		for v in lums:
			s += float(v)
		d.mean_lum = s / float(lums.size())
		d.rgb = "%.0f,%.0f,%.0f" % [sum_r / float(lums.size()), sum_g / float(lums.size()), sum_b / float(lums.size())]
	return d


func _measure(view: String, hour: String, state: String, save_still: bool) -> void:
	game.hud.visible = false
	var back: Vector3 = stand.ring_at - stand.dir * 1.20
	var yaw := atan2(-stand.dir.x, -stand.dir.z)
	if view == "arrival":
		pass
	elif view == "path21_8":
		if explorer.third_person:
			explorer.toggle_view()
		var to_elbow := Vector2(ELBOW.x - stand.ring_at.x, ELBOW.z - stand.ring_at.z).normalized()
		var px := float(stand.ring_at.x) + to_elbow.x * 21.8
		var pz := float(stand.ring_at.z) + to_elbow.y * 21.8
		await _place(px, pz, atan2(-(stand.ring_at.x - px), -(stand.ring_at.z - pz)), -0.10)
		_aim_at(stand.ring_mesh.global_position)
		await _settle_cam()
		_aim_at(stand.ring_mesh.global_position)
		await _frames(6)
	elif view == "chase":
		if not explorer.third_person:
			explorer.toggle_view()
			await _frames(6)
		await _place(back.x, back.z, yaw, -0.12)
		_aim_shot_at(stand.ring_mesh.global_position)
		await _seconds(0.5)
	elif view == "side":
		await _place(back.x, back.z, yaw, -0.12)
		game.hud.visible = false
		if side_cam == null:
			side_cam = Camera3D.new()
			side_cam.fov = 50.0
			side_cam.near = 0.1
			side_cam.far = 120.0
			root.add_child(side_cam)
		var cpos: Vector3 = stand.ring_at + Vector3(3.4, 0.0, -0.8)
		cpos.y = float(game.island._ground_at(cpos.x, cpos.z)) + 1.55
		side_cam.global_position = cpos
		side_cam.look_at(stand.ring_at + Vector3(0.0, 1.2, 1.20 * 0.45), Vector3.UP)
		side_cam.make_current()
		for i in 4:
			await process_frame
		game.hud.visible = false
	var cam: Camera3D = root.get_viewport().get_camera_3d()
	var img_on: Image = await _grab()
	if save_still and DisplayServer.get_name() != "headless":
		img_on.save_png(still_dir.path_join("703-%s-%s-%s-%s.png" % [tag, view, state, hour]))
	var vps: Vector2 = root.get_visible_rect().size
	var pscale := Vector2(float(img_on.get_width()) / vps.x, float(img_on.get_height()) / vps.y)
	var box: Array = _ring_box(cam, pscale, 96, 32)
	var rmin: Vector2 = box[0]
	var rmax: Vector2 = box[1]
	var x0 := int(floor(rmin.x)) - 2
	var y0 := int(floor(rmin.y)) - 2
	var x1 := int(ceil(rmax.x)) + 2
	var y1 := int(ceil(rmax.y)) + 2
	stand.ring_mesh.visible = false
	var img_off: Image = await _grab()
	stand.ring_mesh.visible = true
	await _frames(2)
	var stats: Dictionary = _vis(img_on, img_off, x0, y0, x1, y1)
	# Core = strictly inside the hoop's geometric projected box (no 2 px pad),
	# so bright background pixels on the padded border are not counted.
	var core: Dictionary = _vis(img_on, img_off, int(ceil(rmin.x)), int(ceil(rmin.y)), int(floor(rmax.x)) + 1, int(floor(rmax.y)) + 1)
	var cam_d: float = cam.global_position.distance_to(stand.ring_mesh.global_position)
	print("QA703 tag=%s view=%s state=%s hour=%s img=%dx%d pscale=%.2f cam=(%.2f,%.2f,%.2f) fov=%.1f cam_dist_ring=%.2f bbox=(%.0f,%.0f)-(%.0f,%.0f) px=%.1fx%.1f visible_px=%d max_lum=%.1f p90_lum=%.1f mean_lum=%.1f max_ch=%.0f clip_px=%d rgb=(%s) top=[%s]" % [
		tag, view, state, hour, img_on.get_width(), img_on.get_height(), pscale.x,
		cam.global_position.x, cam.global_position.y, cam.global_position.z, cam.fov, cam_d,
		rmin.x, rmin.y, rmax.x, rmax.y, rmax.x - rmin.x, rmax.y - rmin.y,
		int(stats.n), float(stats.max_lum), float(stats.p90_lum), float(stats.mean_lum),
		float(stats.max_ch), int(stats.clip_px), String(stats.rgb), String(stats.top)])
	print("QA703 core tag=%s view=%s state=%s hour=%s px=%d max_lum=%.1f p90_lum=%.1f mean_lum=%.1f max_ch=%.0f clip_px=%d rgb=(%s)" % [
		tag, view, state, hour, int(core.n), float(core.max_lum), float(core.p90_lum), float(core.mean_lum),
		float(core.max_ch), int(core.clip_px), String(core.rgb)])
	if view == "side":
		explorer.camera.make_current()
		await _frames(2)


func _facts() -> void:
	var mat = stand.ring_mesh.material_override
	var em_color := "-"
	var em_energy := 0.0
	var em_tex := "-"
	if mat is StandardMaterial3D:
		em_color = (mat as StandardMaterial3D).emission.to_html(false) if (mat as StandardMaterial3D).emission_enabled else "off"
		em_energy = (mat as StandardMaterial3D).emission_energy_multiplier
		em_tex = "yes" if (mat as StandardMaterial3D).emission_texture != null else "no"
	var mc: Dictionary = stand.mesh_cost()
	var seen: Array = []
	for n in stand.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		var m: Material = g.material_override
		if m == null and g is MeshInstance3D and g.mesh != null and g.mesh.get_surface_count() > 0:
			m = g.mesh.surface_get_material(0)
		if m != null and not seen.has(m):
			seen.append(m)
	var lights: int = stand.find_children("*", "Light3D", true, false).size()
	var base = stand.ring_node.get_node_or_null("BaseRing")
	var base_txt := "absent"
	if base is MeshInstance3D:
		var bt: TorusMesh = (base as MeshInstance3D).mesh as TorusMesh
		var stone_node = stand.find_child("StandStone", true, false)
		var stone_mat = stone_node.material_override if stone_node != null else null
		var base_mat := (base as MeshInstance3D).material_override
		var base_kind := "other"
		if base_mat == stand.nook_gold.material_override:
			base_kind = "shared_gold"
		elif stone_mat != null and base_mat == stone_mat:
			base_kind = "shared_stone"
		base_txt = "pos=%s inner=%.3f outer=%.3f rings=%d seg=%d faces=%d mat=%s" % [
			str((base as MeshInstance3D).position), float(bt.inner_radius), float(bt.outer_radius),
			bt.rings, bt.ring_segments, bt.get_faces().size() / 3, base_kind]
	if mat is StandardMaterial3D and (mat as StandardMaterial3D).emission_texture is GradientTexture2D:
		var gt := (mat as StandardMaterial3D).emission_texture as GradientTexture2D
		print("QA703 ring_shade tex=%dx%d stops=%s inner=%.2f ridge=%.2f outer=%.2f under=%.2f" % [
			gt.width, gt.height, str(gt.gradient.offsets), gt.gradient.sample(0.0).r,
			gt.gradient.sample(0.25).r, gt.gradient.sample(0.5).r, gt.gradient.sample(0.75).r])
	print("QA703 facts lit=%s scale=%.3f mat_class=%s emission=%s energy=%.3f albedo=%s em_tex=%s draws=%d tris=%d materials=%d lights=%d base_ring=%s" % [
		str(stand.lit), float(stand.ring_mesh.scale.x), mat.get_class() if mat != null else "null",
		em_color, em_energy, (mat as StandardMaterial3D).albedo_color.to_html(false) if mat is StandardMaterial3D else "-",
		em_tex, int(mc.draws), int(mc.tris), seen.size(), lights, base_txt])
