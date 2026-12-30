extends "res://tools/qa/qa_base.gd"

## Piece 696 audit probe (read-only on game code). Checks the 695 stand polish:
## ring geometry vs the seated stone, the trough rails, the end stop and the
## child capsule; the RingGlow light (hour values, hidden with the stand, no
## duplicate after a zone round trip and a rebuild); and takes stills of the
## lit seated stand with the child at the push hold ring.
## Prints lines tagged AUD696. Env STARLIGHT_QA_696_STILLS = stills folder.

var stand = null
var glow: OmniLight3D = null
var stills_dir := ""


func _scenario() -> void:
	stills_dir = OS.get_environment("STARLIGHT_QA_696_STILLS")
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
	var tm: TorusMesh = stand.ring_mesh.mesh
	print("AUD696 stand draws=%d tris=%d materials=%d lights=%d ring inner_r=%.3f outer_r=%.3f rings=%d segs=%d ring_y=%.2f scale=%.2f" % [
		int(mc.draws), int(mc.tris), _mats(), _lights_in(stand), float(tm.inner_radius), float(tm.outer_radius),
		tm.rings, tm.ring_segments, stand.ring_mesh.position.y, stand.ring_mesh.scale.x])
	print("AUD696 ring_mat albedo=%s emission=%s energy=%.2f" % [
		stand.gold_mat.albedo_color.to_html(false), str(stand.gold_mat.emission_enabled), stand.gold_mat.emission_energy_multiplier])
	for l in stand.find_children("*", "Light3D", true, false):
		var o := l as OmniLight3D
		print("AUD696 light name=%s parent=%s class=%s color=%s energy=%.3f range=%.2f atten=%.2f shadow=%s pos=%s visible_in_tree=%s" % [
			o.name, o.get_parent().name, o.get_class(), o.light_color.to_html(false), o.light_energy, o.omni_range,
			o.omni_attenuation, str(o.shadow_enabled), str(o.position), str(o.is_visible_in_tree())])
	glow = stand.ring_node.get_node_or_null("RingGlow") as OmniLight3D
	_check(glow != null, "Exactly one RingGlow OmniLight3D under ring_node (lights in stand %d)" % _lights_in(stand))
	_geometry("unlit", float(tm.inner_radius), float(tm.outer_radius), stand.ring_mesh.position.y, 1.0)

	# Hours before the seat: the glow is the same light at every hour.
	for hour in ["green-noon", "dusk", "night"]:
		game.island.hour.apply_hour(hour, false)
		await _seconds(0.5)
		var spec: Dictionary = game.island.hour.catalog.hours[hour]
		print("AUD696 hour=%s lamp_cfg=%.2f ambient=%.3f glow_energy=%.3f glow_visible=%s ring_scale=%.2f" % [
			hour, float(spec.get("lamp", 0.0)), game.island.hour.environment.ambient_light_energy,
			glow.light_energy if glow != null else -1.0, str(glow.is_visible_in_tree()) if glow != null else "n/a", stand.ring_mesh.scale.x])
	stand.visible = false
	await _frames(2)
	print("AUD696 stand_hidden glow_visible_in_tree=%s stand_visible=%s" % [
		str(glow.is_visible_in_tree()) if glow != null else "n/a", str(stand.visible)])
	stand.visible = true
	await _frames(2)

	# Seat through the real seat method, check the lit geometry, put the child on
	# the hold ring where she stands when the stone seats, take stills.
	game.island.hour.apply_hour("green-noon", false)
	stand._seat()
	await _seconds(0.5)
	_geometry("lit", float(tm.inner_radius), float(tm.outer_radius), stand.ring_mesh.position.y, stand.ring_mesh.scale.x)
	var hold: float = stand.BALL_R + stand.CHILD_R + stand.PUSH_EXTRA + stand.HOLD_EXTRA
	var to_ring: Vector3 = Vector3(stand.ring_at.x, 0.0, stand.ring_at.z)
	var spot: Vector3 = stand.ring_at - stand.dir * hold
	_force_play()
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(spot.x, game.island._ground_at(spot.x, spot.z) + 0.06, spot.z)
	explorer.rotation.y = atan2(-stand.dir.x, -stand.dir.z)
	explorer.look_pitch = -0.22
	explorer._chase_started = false
	await _seconds(0.8)
	var bp: Vector3 = stand.ball_pos()
	var flat: float = Vector2(explorer.global_position.x - bp.x, explorer.global_position.z - bp.z).length()
	print("AUD696 child_at_hold pos=(%.2f,%.2f) flat_to_ball=%.3f dist_to_ring_centre=%.3f hold=%.3f capsule_r=%.2f" % [
		explorer.global_position.x, explorer.global_position.z, flat,
		Vector2(explorer.global_position.x - to_ring.x, explorer.global_position.z - to_ring.z).length(), hold, stand.CHILD_R])
	game.hud.visible = false
	await _still("696-lit-green-noon-child-hold.png")
	# The real push view: child behind the ball on the trough line, looking at the ring.
	spot = stand.ring_at - stand.dir * hold
	explorer.global_position = Vector3(spot.x, game.island._ground_at(spot.x, spot.z) + 0.06, spot.z)
	_aim_shot_at(stand.ring_at + Vector3(0.0, 0.30, 0.0))
	explorer._chase_started = false
	await _seconds(0.6)
	game.hud.visible = false
	await _still("696-lit-green-noon-child-trough.png")
	# Side view: child at the hold radius on the trail side of the ring, facing the stone.
	var side: Vector3 = Vector3.UP.cross(stand.dir).normalized()
	spot = stand.ring_at + side * hold
	explorer.global_position = Vector3(spot.x, game.island._ground_at(spot.x, spot.z) + 0.06, spot.z)
	explorer.rotation.y = atan2(-(stand.ring_at.x - spot.x), -(stand.ring_at.z - spot.z))
	explorer.look_pitch = -0.30
	explorer._chase_started = false
	await _seconds(0.6)
	game.hud.visible = false
	await _still("696-lit-green-noon-child-side.png")
	# Night look of the lit stand with the child at the side.
	game.island.hour.apply_hour("night", false)
	await _seconds(0.6)
	game.hud.visible = false
	await _still("696-lit-night-child-side.png")
	# Dusk look of the lit stand from the trail spot, no child in the ring.
	game.island.hour.apply_hour("dusk", false)
	explorer.global_position = Vector3(29.0, game.island._ground_at(29.0, 7.0) + 0.06, 7.0)
	explorer.rotation.y = atan2(-(stand.ring_at.x - 29.0), -(stand.ring_at.z - 7.0))
	explorer.look_pitch = -0.12
	explorer._chase_started = false
	await _seconds(0.6)
	game.hud.visible = false
	await _still("696-lit-dusk-trail.png")

	# Zone round trip and rebuild: no second stand, no stray RingGlow.
	await _seconds(2.2)
	game._load_island("meadow")
	await _wait_island("meadow")
	await _seconds(0.5)
	print("AUD696 travel=meadow stands_in_tree=%d glow_nodes_in_tree=%d" % [
		root.get_tree().get_nodes_in_group("roll_stands").size(), root.find_children("RingGlow", "OmniLight3D", true, false).size()])
	game._load_island("grove")
	await _wait_island("grove")
	_force_play()
	await _seconds(0.8)
	var stands: Array = root.get_tree().get_nodes_in_group("roll_stands")
	var glows: Array = root.find_children("RingGlow", "OmniLight3D", true, false)
	var g2 = stands[0].ring_node.get_node_or_null("RingGlow") if stands.size() > 0 else null
	print("AUD696 back_in_grove stands_in_tree=%d glow_nodes_in_tree=%d stand_lit=%s ring_scale=%.2f glow_energy=%.3f glow_visible=%s" % [
		stands.size(), glows.size(), str(stands[0].lit) if stands.size() > 0 else "n/a",
		stands[0].ring_mesh.scale.x if stands.size() > 0 else -1.0,
		(g2 as OmniLight3D).light_energy if g2 != null else -1.0, str(g2.is_visible_in_tree()) if g2 != null else "n/a"])
	_check(stands.size() == 1 and glows.size() == 1, "After a zone round trip there is one stand and one RingGlow in the tree (%d, %d)" % [stands.size(), glows.size()])
	_complete()


func _geometry(tag: String, inner: float, outer: float, ring_y: float, sc: float) -> void:
	var major: float = (inner + outer) * 0.5 * sc
	var tube: float = (outer - inner) * 0.5 * sc
	var y: float = ring_y * sc
	var br: float = stand.BALL_R
	var d_stone: float = sqrt(major * major + (br - y) * (br - y))
	var hole: float = major - tube
	var stone_at_y: float = sqrt(maxf(br * br - (br - y) * (br - y), 0.0)) if y < 2.0 * br else 0.0
	print("AUD696 geom=%s major=%.3f tube=%.3f y=%.3f outer=%.3f hole=%.3f | stone: dist_to_tube_circle=%.3f need=%.3f clear=%s stone_r_at_ring_y=%.3f hole_minus_stone=%.3f" % [
		tag, major, tube, y, major + tube, hole, d_stone, br + tube, str(d_stone > br + tube), stone_at_y, hole - stone_at_y])
	# Trough rails: boxes x 0.75..0.91, top y 0.14 (rail centre x 0.83).
	var rail_c := 0.83
	var dr: float = absf(rail_c - major)
	var low_at_rail: float = y - sqrt(maxf(tube * tube - dr * dr, 0.0)) if dr <= tube else 99.0
	var rails_overlap: float = 0.14 - low_at_rail
	# End stop: z 0.17..0.39 beyond the ring centre, top 0.20, x +-0.83.
	var dr_e: float = absf(0.28 - major)
	var low_at_endstop_r: float = y - sqrt(maxf(tube * tube - dr_e * dr_e, 0.0)) if dr_e <= tube else 99.0
	# Child at the hold ring: centre radius 1.00, capsule r 0.33, nearest surface 0.67.
	var hold: float = br + stand.CHILD_R + stand.PUSH_EXTRA + stand.HOLD_EXTRA
	var cap_in: float = hold - stand.CHILD_R
	var cap_overlap: float = (major + tube) - cap_in
	var dr_c: float = absf(hold - major)
	var low_at_hold: float = y - sqrt(maxf(tube * tube - dr_c * dr_c, 0.0)) if dr_c <= tube else 99.0
	var high_at_hold: float = y + sqrt(maxf(tube * tube - dr_c * dr_c, 0.0)) if dr_c <= tube else -99.0
	print("AUD696 geom=%s rails: outer_over_inner_face=%.3f outer_over_rail_centre=%.3f ring_y_low_at_rail_x=%.3f rail_top=0.14 overlap=%.3f | endstop: ring_y_low_at_z0.28=%.3f endstop_top=0.20 overlap=%.3f | capsule: hold=%.3f cap_inner=%.3f ring_outer=%.3f radial_overlap=%.3f ring_y_at_hold=%.3f..%.3f" % [
		tag, (major + tube) - 0.75, (major + tube) - rail_c, low_at_rail, rails_overlap,
		low_at_endstop_r, 0.20 - low_at_endstop_r, hold, cap_in, major + tube, cap_overlap, low_at_hold, high_at_hold])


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
