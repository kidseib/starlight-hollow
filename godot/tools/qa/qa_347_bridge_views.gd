extends "res://tools/qa/qa_base.gd"

## Piece 347: the bridge as a crossing, judged from the child's own third-person
## camera at 1280x720. Five stands:
##   347-near-bank     on path 4, 9 m before the bridge centre, looking at the gate
##   347-mid-span      standing on the crown, looking at the far gate
##   347-looking-back   standing on the crown, looking back to the near bank
##   347-far-gate      on the far bank beyond the gate, looking back up at the gate crest
##   347-side          a free side camera on the near bank, to see the arch and water
## The packed 170 framing is shot separately by qa_346_packed.gd.
##
##   qa.ps1 -Out build/qa/347-before-views -Scenario tools/qa/qa_347_bridge_views.gd
##   qa.ps1 -Out build/qa/347-after-views  -Scenario tools/qa/qa_347_bridge_views.gd

const EYE := 1.45
const BRIDGE := PondBridgeFrame.CENTRE
const ALONG := PondBridgeFrame.ALONG
const SHOTS := ["347-near-bank", "347-mid-span", "347-looking-back", "347-far-gate", "347-side"]


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	if is_instance_valid(game.hud):
		game.hud.visible = false
	var found := root.find_children("*", "MeadowWorld", true, false)
	var world: MeadowWorld = found[0] as MeadowWorld if found.size() > 0 else null
	if world == null:
		_check(false, "The Meadow world exists")
		return

	var bridge := world.get_node_or_null("PondBridge") as Node3D
	_check(bridge != null, "The Meadow scene carries PondBridge")
	if bridge == null:
		return
	var visible := 0
	var surfaces := 0
	for node in bridge.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item.mesh != null and item.is_visible_in_tree():
			visible += 1
			surfaces = maxi(surfaces, item.mesh.get_surface_count())
	_check(visible >= 1, "The authored bridge body is visible (%d mesh)" % visible)
	_check(surfaces >= 7, "The authored bridge keeps its seven surfaces (%d)" % surfaces)

	var threshold := game.get_tree().get_nodes_in_group("bridge_threshold")
	_check(threshold.size() >= 10, "The near bank carries a threshold mouth (%d pieces)" % threshold.size())
	var crest := world.find_child("BridgeCrestOrb", true, false) as Node3D
	_check(crest != null, "The far gate carries a named crest orb")
	var gate_beam := world.find_child("BridgeGateBeam", true, false) as Node3D
	_check(gate_beam != null, "The far gate carries a named gate beam")
	var arch: Vector3 = world.arch_point()
	var gate_ground: float = world.height_at(arch.x, arch.z)
	if crest != null:
		print("BRIDGE347 crest=%s ground=%.2f above=%.2f" % [
			str(crest.global_position.round()), gate_ground,
			crest.global_position.y - gate_ground,
		])
		_check(crest.global_position.y - gate_ground >= 5.5,
			"The crest orb stands at least 5.5 m above the far bank (%.2f m)" % (crest.global_position.y - gate_ground))
	if gate_beam != null:
		print("BRIDGE347 gate_beam=%s above=%.2f" % [
			str(gate_beam.global_position.round()), gate_beam.global_position.y - gate_ground,
		])
		_check(gate_beam.global_position.y - gate_ground >= 4.0,
			"The gate beam stands at least 4.0 m above the far bank (%.2f m)" % (gate_beam.global_position.y - gate_ground))

	var deck := world.get_node_or_null("PondBridgeDeck") as StaticBody3D
	var deck_shape := deck.get_child(0) as CollisionShape3D if deck != null and deck.get_child_count() > 0 else null
	var deck_box := deck_shape.shape as BoxShape3D if deck_shape != null else null
	_check(deck_box != null and deck_box.size.is_equal_approx(Vector3(8.2, 0.18, 3.36)),
		"The deck collider footprint is unchanged (8.2 x 0.18 x 3.36)")
	_check(deck != null and deck.position.is_equal_approx(PondBridgeFrame.CENTRE + Vector3(0.0, -0.08, 0.0)),
		"The deck collider position is unchanged")

	var along := Vector3(ALONG.x, 0.0, ALONG.y)
	var across := Vector3(along.z, 0.0, -along.x)
	var look_gate := Vector3(arch.x, gate_ground + 2.35, arch.z)
	var near_stand := BRIDGE + along * 9.0
	var near_eye := Vector3(near_stand.x, world.height_at(near_stand.x, near_stand.z) + EYE, near_stand.z)
	var look_back := Vector3(near_stand.x, world.height_at(near_stand.x, near_stand.z) + 1.35, near_stand.z)

	# 1-4: the child's own chase camera. Put the child on the stand, aim, wait for
	# the camera to settle, then capture the play view.
	explorer.third_person = true
	await _play_shot(Vector3(near_stand.x, world.height_at(near_stand.x, near_stand.z) + 0.12, near_stand.z), look_gate, "347-near-bank")
	await _play_shot(Vector3(BRIDGE.x, PondBridgeFrame.DECK_TOP + 0.12, BRIDGE.z), look_gate, "347-mid-span")
	await _play_shot(Vector3(BRIDGE.x, PondBridgeFrame.DECK_TOP + 0.12, BRIDGE.z), look_back, "347-looking-back")
	# 349: the old stand sat at the far ramp foot, under the banner, so the
	# crest was out of frame. Stand 6.5 m beyond the gate on the far path and
	# aim at the crest mast so the still shows the gate as a destination.
	var gate_stand: Vector3 = BRIDGE - along * (PondBridgeFrame.DECK_HALF + 0.4 + 2.6 + 6.5)
	var gate_stand_ground: float = world.height_at(gate_stand.x, gate_stand.z)
	var look_crest := Vector3(arch.x, gate_ground + 5.6, arch.z)
	await _play_shot(Vector3(gate_stand.x, gate_stand_ground + 0.12, gate_stand.z), look_crest, "347-far-gate")

	# 5: a free side camera, so the arch, the open rail and the water below are
	# judged from outside the deck as well as from on it.
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.far = 310.0
	game.add_child(cam)
	var side_eye := BRIDGE + along * 7.0 - across * 5.0
	side_eye.y = world.height_at(side_eye.x, side_eye.z) + 2.2
	await _shoot_free(cam, side_eye, BRIDGE + Vector3(0.0, 0.45, 0.0), "347-side")
	cam.queue_free()
	if is_instance_valid(explorer.camera):
		explorer.camera.make_current()
	await _frames(3)

	for tag: String in SHOTS:
		var png := out_dir.path_join(tag + ".png")
		_check(FileAccess.file_exists(png), tag + " still was written")
		var img := Image.load_from_file(png)
		_check(img != null and img.get_width() == 1280 and img.get_height() == 720,
			tag + " is 1280x720 (%s)" % ("missing" if img == null else "%dx%d" % [img.get_width(), img.get_height()]))
	print("BRIDGE347_DONE stills=%d bridge_arch=%d threshold=%d crest=%s" % [
		SHOTS.size(), game.get_tree().get_nodes_in_group("bridge_arch").size(),
		threshold.size(), str(crest.global_position.round()) if crest != null else "none",
	])


func _play_shot(at: Vector3, look: Vector3, tag: String) -> void:
	explorer.set_active(true)
	explorer.global_position = at
	explorer.velocity = Vector3.ZERO
	_aim_at(look)
	await _seconds(0.7)
	explorer.camera.make_current()
	await _frames(12)
	await _capture(tag)
	var cam: Camera3D = explorer.camera
	print("BRIDGE347_STILL %s child=%s cam=%s look=%s draws=%d prims=%d" % [
		tag, str(explorer.global_position.round()), str(cam.global_position.round()),
		str(look.round()),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
	])


func _shoot_free(cam: Camera3D, eye: Vector3, look: Vector3, tag: String) -> void:
	cam.global_position = eye
	cam.look_at(look, Vector3.UP)
	cam.make_current()
	await _frames(12)
	await _capture(tag)
	print("BRIDGE347_STILL %s eye=%s look=%s draws=%d prims=%d" % [
		tag, str(eye.round()), str(look.round()),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
	])
