extends "res://tools/qa/qa_base.gd"

## Piece 376: seven fixed 1152x648 stills of the Far gate zone, before and
## after the Far gate look pass. Same stands both times:
##   376-far-arrival    on path 4, 12 m before the bridge centre, aiming at the gate
##   376-far-approach   on path 4, 8.6 m before the bridge centre, aiming at the gate
##   376-far-mid        standing on the deck crown, looking at the far gate
##   376-far-far        on the far bank 6.5 m beyond the gate, looking back at the crest
##   376-far-through    on the far-bank path 4.2 m beyond the gate, looking down the path
##   376-far-side-pond  free side camera over the pond water, looking at the bridge
##   376-far-side-far   free side camera on the far-bank side, looking along the path
## Each still is measured with the 32x18 structure / colour metric used by the
## other zone look passes.
##
##   qa.ps1 -Out build/qa/376-views-before -Scenario tools/qa/qa_376_far_views.gd
##   qa.ps1 -Out build/qa/376-views        -Scenario tools/qa/qa_376_far_views.gd

const BRIDGE := PondBridgeFrame.CENTRE
const ALONG := PondBridgeFrame.ALONG
const WIDTH := 1152
const HEIGHT := 648
const GRID := Vector2i(32, 18)
const NEAR_RECT := Rect2(0.20, 0.88, 0.60, 0.10)
const NEW_NODES := ["FarGateWaystars"]
const SHOTS := [
	"376-far-arrival", "376-far-approach", "376-far-mid", "376-far-far",
	"376-far-through", "376-far-side-pond", "376-far-side-far",
]


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(WIDTH, HEIGHT)
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.8)
	_ensure_playing()
	if is_instance_valid(game.hud):
		game.hud.visible = false
	var island: Node3D = game.island
	_check(island.id == "meadow", "the probe starts in the Meadow hub (island=%s)" % island.id)
	var world: MeadowWorld = game.world as MeadowWorld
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
	for nm: String in NEW_NODES:
		var node: Node = world.find_child(nm, true, false)
		if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
			print("AUD376_READ name=%s instances=%d" % [nm, (node as MultiMeshInstance3D).multimesh.instance_count])
		elif node != null:
			print("AUD376_READ name=%s class=%s" % [nm, node.get_class()])
		else:
			print("AUD376_READ name=%s missing=true" % nm)

	var along := Vector3(ALONG.x, 0.0, ALONG.y)
	var across := Vector3(along.z, 0.0, -along.x)
	var arch: Vector3 = world.arch_point()
	var gate_ground: float = world.height_at(arch.x, arch.z)
	var look_gate := Vector3(arch.x, gate_ground + 2.35, arch.z)
	var look_crest := Vector3(arch.x, gate_ground + 5.6, arch.z)
	explorer.third_person = true

	# 1. arrival: on path 4, 12 m before the bridge centre.
	var arrival := BRIDGE + along * 12.0
	var ag: float = world.height_at(arrival.x, arrival.z)
	await _play_shot(Vector3(arrival.x, ag + 0.12, arrival.z), look_gate, "376-far-arrival")
	# 2. bridge approach: 8.6 m before the centre, at the threshold mouth.
	var approach := BRIDGE + along * 8.6
	var pg: float = world.height_at(approach.x, approach.z)
	await _play_shot(Vector3(approach.x, pg + 0.12, approach.z), look_gate, "376-far-approach")
	# 3. mid-span: on the deck crown, looking at the far gate.
	await _play_shot(Vector3(BRIDGE.x, PondBridgeFrame.DECK_TOP + 0.12, BRIDGE.z), look_gate, "376-far-mid")
	# 4. far side looking back: 6.5 m beyond the gate line at the gate crest.
	var far_stand: Vector3 = BRIDGE - along * (PondBridgeFrame.DECK_HALF + 0.4 + 2.6 + 6.5)
	var fg: float = world.height_at(far_stand.x, far_stand.z)
	await _play_shot(Vector3(far_stand.x, fg + 0.12, far_stand.z), look_crest, "376-far-far")
	# 5. through the gate: on the far-bank path 4.2 m beyond the gate, looking
	# down path 3 where the waystars stand.
	var through: Vector3 = arch - along * 4.2
	var tg: float = world.height_at(through.x, through.z)
	var fwd := Vector3(-0.5812, 0.0, -0.8137)
	var look_through := through + fwd * 8.0
	look_through.y = world.height_at(look_through.x, look_through.z) + 1.0
	await _play_shot(Vector3(through.x, tg + 0.12, through.z), look_through, "376-far-through")

	# 6-7: free side cameras, so the gate and onward path are judged from outside.
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.far = 310.0
	game.add_child(cam)
	var pond_eye := Vector3(-20.8, PondBridgeFrame.WATER + 3.2, 10.6)
	await _shoot_free(cam, pond_eye, BRIDGE + Vector3(0.0, 0.5, 0.0), "376-far-side-pond")
	var side_eye := Vector3(-21.5, float(world.height_at(-21.5, 5.5)) + 2.8, 5.5)
	var side_look := Vector3(-20.4, float(world.height_at(-20.4, -2.5)) + 1.1, -2.5)
	await _shoot_free(cam, side_eye, side_look, "376-far-side-far")
	cam.queue_free()
	if is_instance_valid(explorer.camera):
		explorer.camera.make_current()
	await _frames(3)

	for tag: String in SHOTS:
		var png := out_dir.path_join(tag + ".png")
		_check(FileAccess.file_exists(png), tag + " still was written")
		var img := Image.load_from_file(png)
		_check(img != null and img.get_width() == WIDTH and img.get_height() == HEIGHT,
			tag + " is %dx%d (%s)" % [WIDTH, HEIGHT, "missing" if img == null else "%dx%d" % [img.get_width(), img.get_height()]])
		if img != null:
			var got := _measure(img)
			print("AUD376_VIEWMEASURE %s mean=%.3f structure=%.3f colours=%d near=%.3f" % [
				tag, got.mean, got.structure, got.colours, got.near,
			])
	print("AUD376_VIEWS_DONE stills=%d bridge_arch=%d threshold=%d" % [
		SHOTS.size(), game.get_tree().get_nodes_in_group("bridge_arch").size(), threshold.size(),
	])
	_complete()


func _play_shot(at: Vector3, look: Vector3, tag: String) -> void:
	explorer.set_active(true)
	explorer.global_position = at
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	_aim_at(look)
	await _seconds(0.7)
	explorer.camera.make_current()
	await _frames(12)
	await _capture(tag)
	var cam: Camera3D = explorer.camera
	print("AUD376_STILL %s child=%s cam=%s look=%s draws=%d prims=%d" % [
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
	print("AUD376_STILL %s eye=%s look=%s draws=%d prims=%d" % [
		tag, str(eye.round()), str(look.round()),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
	])


func _measure(image: Image) -> Dictionary:
	var w := image.get_width()
	var h := image.get_height()
	var total := 0.0
	var seen := {}
	for y in GRID.y:
		for x in GRID.x:
			var c := image.get_pixel(clampi(int((float(x) + 0.5) / GRID.x * w), 0, w - 1), clampi(int((float(y) + 0.5) / GRID.y * h), 0, h - 1))
			var lum := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			total += lum
			seen[Vector3i(int(c.r * 15.0), int(c.g * 15.0), int(c.b * 15.0))] = true
	var n := float(GRID.x * GRID.y)
	var mean := total / n
	var structure := 0.0
	var steps := 0
	for y in GRID.y:
		for x in GRID.x:
			var c := image.get_pixel(clampi(int((float(x) + 0.5) / GRID.x * w), 0, w - 1), clampi(int((float(y) + 0.5) / GRID.y * h), 0, h - 1))
			var lum := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			if x + 1 < GRID.x:
				var c2 := image.get_pixel(clampi(int((float(x) + 1.5) / GRID.x * w), 0, w - 1), clampi(int((float(y) + 0.5) / GRID.y * h), 0, h - 1))
				structure += absf(lum - (0.2126 * c2.r + 0.7152 * c2.g + 0.0722 * c2.b))
				steps += 1
			if y + 1 < GRID.y:
				var c3 := image.get_pixel(clampi(int((float(x) + 0.5) / GRID.x * w), 0, w - 1), clampi(int((float(y) + 1.5) / GRID.y * h), 0, h - 1))
				structure += absf(lum - (0.2126 * c3.r + 0.7152 * c3.g + 0.0722 * c3.b))
				steps += 1
	var near_total := 0.0
	var near_n := 0
	var x0 := int(NEAR_RECT.position.x * w)
	var x1 := int(NEAR_RECT.end.x * w)
	var y0 := int(NEAR_RECT.position.y * h)
	var y1 := int(NEAR_RECT.end.y * h)
	for y in range(y0, mini(y1, h)):
		for x in range(x0, mini(x1, w)):
			var c := image.get_pixel(x, y)
			near_total += 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			near_n += 1
	return {
		"mean": mean,
		"structure": structure / maxf(float(steps), 1.0),
		"colours": seen.size(),
		"near": near_total / maxf(float(near_n), 1.0),
	}
