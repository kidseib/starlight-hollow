extends "res://tools/qa/qa_base.gd"

## Piece 695b: prove the fixed Grove stand geometry and take lit stills.
## Checks the ring cost, material and glow unchanged; the tube above the
## 0.14 m rail top (unlit and lit); the seated stone clearance; the capsule
## gap at the hold ring on all four sides (arithmetic and live placement);
## a real W push to the seat (child ends on the hold ring, lit state); and
## saves stills with the child on the hold ring, lit, at noon, dusk and night.
## Prints lines tagged CLEAR695B.
## Env: STARLIGHT_QA_695B_STILLS = stills folder (empty = no stills).

const HOURS := ["green-noon", "dusk", "night"]
const RAIL_TOP := 0.14

var stand = null
var stills_dir := ""
var hold_gap := 1.20
var rail_dy := 0.0


func _scenario() -> void:
	stills_dir = OS.get_environment("STARLIGHT_QA_695B_STILLS")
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
	var mc: Dictionary = stand.mesh_cost()
	var mats: int = _mats()
	var lights: int = _lights_in(stand)
	print("CLEAR695B stand draws=%d tris=%d materials=%d lights=%d" % [int(mc.draws), int(mc.tris), mats, lights])
	_check(int(mc.draws) == 8 and int(mc.tris) == 1308 and mats == 3 and lights == 1,
		"Stand cost unchanged: %d draws, %d tris, %d materials, %d light" % [int(mc.draws), int(mc.tris), mats, lights])
	var tm: TorusMesh = stand.ring_mesh.mesh
	print("CLEAR695B ring inner_r=%.3f outer_r=%.3f rings=%d segs=%d ring_y_local=%.3f scale=%.2f" % [
		float(tm.inner_radius), float(tm.outer_radius), tm.rings, tm.ring_segments,
		stand.ring_mesh.position.y, stand.ring_mesh.scale.x])
	var mat = stand.gold_mat
	_check(mat is StandardMaterial3D and mat.albedo_color.to_html(false) == "efdfb4" and not mat.emission_enabled and stand.ring_mesh.scale.x <= 1.001,
		"Unlit ring: same pale champagne #efdfb4, no emission, unscaled (scale %.2f)" % stand.ring_mesh.scale.x)
	var glow := stand.ring_node.get_node_or_null("RingGlow") as OmniLight3D
	_check(glow != null, "RingGlow OmniLight3D is a child of ring_node (lights in stand %d)" % lights)
	if glow != null:
		print("CLEAR695B glow name=%s parent=%s color=%s energy=%.3f range=%.2f atten=%.2f shadow=%s pos=%s" % [
			glow.name, glow.get_parent().name, glow.light_color.to_html(false), glow.light_energy, glow.omni_range,
			glow.omni_attenuation, str(glow.shadow_enabled), str(glow.position)])
		_check(glow.light_color.to_html(false) == "efdfb4" and is_equal_approx(glow.light_energy, 0.30)
			and is_equal_approx(glow.omni_range, 5.0) and is_equal_approx(glow.omni_attenuation, 1.6)
			and not glow.shadow_enabled and glow.position.is_equal_approx(Vector3(0.0, 0.45, 0.0)),
			"RingGlow unchanged: #efdfb4, 0.30, 5 m, 1.6, no shadow, at (0, 0.45, 0)")
	hold_gap = float(stand.BALL_R) + float(stand.CHILD_R) + float(stand.PUSH_EXTRA) + float(stand.HOLD_EXTRA)
	var touch_gap: float = hold_gap + float(stand.TOUCH_BAND)
	rail_dy = float(stand.ring_at.y) - float(stand.from_at.y)
	print("CLEAR695B ground from_at_y=%.3f ring_at_y=%.3f dy=%.3f hold=%.3f touch=%.3f capsule_r=%.2f" % [
		float(stand.from_at.y), float(stand.ring_at.y), rail_dy, hold_gap, touch_gap, float(stand.CHILD_R)])

	_geometry("unlit", 1.0)
	_sides("unlit", 1.0)

	# Real W push to the seat: the child ends on the hold ring in the lit state.
	game.island.hour.apply_hour("green-noon", false)
	await _seconds(0.4)
	if not bool(stand.homed):
		var start: Vector3 = stand.ball_pos() - stand.dir * (hold_gap + 0.15)
		await _place_explorer(start.x, start.z, atan2(-stand.dir.x, -stand.dir.z), -0.10)
		await _seconds(0.4)
		var t0 := Time.get_ticks_msec()
		_key(KEY_W, true)
		while not bool(stand.lit) and Time.get_ticks_msec() - t0 < 10000:
			await physics_frame
		_key(KEY_W, false)
		await _seconds(0.6)
	_check(bool(stand.homed) and bool(stand.lit), "Real W push seats the stone and lights the ring")
	var lit_sc: float = stand.ring_mesh.scale.x
	_check(absf(lit_sc - 1.22) < 0.001, "Lit ring scale is unchanged at %.2f" % lit_sc)
	var lit_mat = stand.gold_mat
	_check(lit_mat is StandardMaterial3D and lit_mat.emission_enabled and lit_mat.emission_energy_multiplier >= 1.0,
		"Lit ring is emissive on the same gold material (energy %.2f)" % lit_mat.emission_energy_multiplier)
	_geometry("lit", lit_sc)
	_sides("lit", lit_sc)

	# Live placement on all four sides at the hold ring in the lit state.
	var side_e := Vector3(-stand.dir.z, 0.0, stand.dir.x)
	var sides: Array = [["back", -stand.dir], ["front", stand.dir], ["left", side_e], ["right", -side_e]]
	for entry in sides:
		var sv: Vector3 = entry[1]
		var flat: float = await _place_side(sv)
		var outer: float = float(tm.outer_radius) * stand.ring_mesh.scale.x
		var gap: float = flat - float(stand.CHILD_R) - outer
		print("CLEAR695B live side=%s lit=true flat=%.3f ring_dist=%.3f capsule_gap=%.3f hold=%.3f outer=%.3f" % [
			String(entry[0]), flat, flat, gap, hold_gap, outer])
		_check(absf(flat - hold_gap) <= 0.03 and gap >= 0.03,
			"Live %s side at the hold ring: %.3f m from the ball, capsule gap %.3f m (>= 0.03)" % [String(entry[0]), flat, gap])

	# Stills: child on the hold ring, lit, noon / dusk / night (back and side).
	if not stills_dir.is_empty() and DisplayServer.get_name() != "headless":
		await _stills_lit()
	_complete()


func _geometry(tag: String, sc: float) -> void:
	var tm: TorusMesh = stand.ring_mesh.mesh
	var major: float = (float(tm.inner_radius) + float(tm.outer_radius)) * 0.5 * sc
	var tube: float = (float(tm.outer_radius) - float(tm.inner_radius)) * 0.5 * sc
	var outer: float = major + tube
	var hole: float = major - tube
	var y: float = stand.ring_mesh.position.y
	var low_local: float = y - tube
	var high_local: float = y + tube
	var low_world: float = rail_dy + low_local
	var rail_clear: float = low_world - RAIL_TOP
	var br: float = float(stand.BALL_R)
	var stone_r: float = sqrt(maxf(br * br - (br - y) * (br - y), 0.0))
	var d_stone: float = sqrt(major * major + (br - y) * (br - y))
	var need_stone: float = br + tube
	var stone_clear: float = d_stone - need_stone
	var hole_clear: float = hole - stone_r
	var cap_in: float = hold_gap - float(stand.CHILD_R)
	var gap: float = cap_in - outer
	print("CLEAR695B geom=%s scale=%.2f ring_y_local=%.3f major=%.3f tube_r=%.3f outer=%.3f hole=%.3f low_local=%.3f low_world=%.3f rail_top=%.3f rail_clear=%.3f | stone: d=%.3f need=%.3f clear=%.3f stone_r_at_y=%.3f hole_clear=%.3f | capsule: hold=%.3f cap_inner=%.3f outer=%.3f gap=%.3f" % [
		tag, sc, y, major, tube, outer, hole, low_local, low_world, RAIL_TOP, rail_clear,
		d_stone, need_stone, stone_clear, stone_r, hole_clear, hold_gap, cap_in, outer, gap])
	_check(low_world >= RAIL_TOP and rail_clear >= 0.0,
		"Ring tube lowest point (%s) is %.3f m above the stand origin, rail top %.2f, clear %.3f m" % [tag, low_world, RAIL_TOP, rail_clear])
	_check(stone_clear >= 0.005 and hole_clear >= 0.005,
		"Ring clears the seated stone (%s): tube distance %.3f vs need %.3f (clear %.3f m), hole clear %.3f m" % [tag, d_stone, need_stone, stone_clear, hole_clear])
	_check(gap >= 0.03, "Capsule gap at hold ring (%s): %.3f m clear (capsule inner %.3f, hoop outer %.3f)" % [tag, gap, cap_in, outer])


func _sides(tag: String, sc: float) -> void:
	var tm: TorusMesh = stand.ring_mesh.mesh
	var outer: float = float(tm.outer_radius) * sc
	var cap_in: float = hold_gap - float(stand.CHILD_R)
	var gap: float = cap_in - outer
	var side_e := Vector3(-stand.dir.z, 0.0, stand.dir.x)
	for entry in [["back", -stand.dir], ["front", stand.dir], ["left", side_e], ["right", -side_e]]:
		print("CLEAR695B side=%s state=%s hold=%.3f capsule_inner=%.3f hoop_outer=%.3f gap=%.3f" % [
			String(entry[0]), tag, hold_gap, cap_in, outer, gap])
		_check(gap >= 0.03, "Capsule gap %s side (%s): %.3f m" % [String(entry[0]), tag, gap])


func _place_side(vec: Vector3) -> float:
	var at: Vector3 = stand.ring_at + vec * hold_gap
	await _place_explorer(at.x, at.z, atan2(-(stand.ring_at.x - at.x), -(stand.ring_at.z - at.z)), -0.30)
	await _seconds(0.6)
	var bp: Vector3 = stand.ball_pos()
	return Vector2(explorer.global_position.x - bp.x, explorer.global_position.z - bp.z).length()


func _place_explorer(x: float, z: float, yaw: float, pitch: float) -> void:
	_force_play()
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(x, game.island._ground_at(x, z) + 0.06, z)
	explorer.rotation.y = yaw
	explorer.look_pitch = pitch
	explorer._chase_started = false
	for i in 14:
		await physics_frame


func _stills_lit() -> void:
	var side_e := Vector3(-stand.dir.z, 0.0, stand.dir.x)
	var back: Vector3 = stand.ring_at - stand.dir * hold_gap
	for hour in HOURS:
		game.island.hour.apply_hour(hour, false)
		await _seconds(0.5)
		# Back: where the real push leaves her, chase view toward the ring.
		await _place_explorer(back.x, back.z, atan2(-stand.dir.x, -stand.dir.z), -0.22)
		_aim_shot_at(stand.ring_at + Vector3(0.0, 0.30, 0.0))
		await _seconds(0.5)
		game.hud.visible = false
		await _still("695b-lit-%s-hold-back.png" % hour)
		# Side profile: a temporary camera east-north-east of the ring looks
		# across it at the child on the back hold point (facing the ring), so
		# the capsule-to-hoop gap shows side on.
		await _place_explorer(back.x, back.z, atan2(-stand.dir.x, -stand.dir.z), -0.12)
		await _seconds(0.4)
		var cam := Camera3D.new()
		cam.fov = 50.0
		cam.near = 0.1
		cam.far = 120.0
		root.add_child(cam)
		var cpos: Vector3 = stand.ring_at + Vector3(3.4, 0.0, -0.8)
		cpos.y = float(game.island._ground_at(cpos.x, cpos.z)) + 1.55
		cam.global_position = cpos
		var target: Vector3 = stand.ring_at + Vector3(0.0, 0.28, hold_gap * 0.45)
		cam.look_at(target, Vector3.UP)
		cam.make_current()
		for i in 4:
			await process_frame
		game.hud.visible = false
		await _still("695b-lit-%s-hold-side.png" % hour)
		explorer.camera.make_current()
		cam.queue_free()
		await _seconds(0.2)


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


func _force_play() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	if is_instance_valid(game.hud):
		game.hud.hide_menu()
		game.hud.visible = false
	paused = false
	explorer.set_active(true)


func _still(name_text: String) -> void:
	if stills_dir.is_empty() or DisplayServer.get_name() == "headless":
		return
	for i in 3:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	img.save_png(stills_dir.path_join(name_text))


func _lights_in(node: Node) -> int:
	return node.find_children("*", "Light3D", true, false).size()


func _mats() -> int:
	var seen: Array = []
	for n in stand.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		if not g.visible:
			continue
		var mat: Material = g.material_override
		if mat == null and g is MeshInstance3D and g.mesh != null and g.mesh.get_surface_count() > 0:
			mat = g.mesh.surface_get_material(0)
		if mat != null and not seen.has(mat):
			seen.append(mat)
	return seen.size()
