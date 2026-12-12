extends "res://tools/qa/qa_base.gd"

## Piece 228: the market and the bridge from the boots of the child.
##
## Four stands, each judged the way a child judges it — third person, standing on
## the ground, looking forward, no free camera and no aerial:
##   market-far    the path 8 m short of the square, aimed at the special stall
##   market-near   the square at 5 m, the distance a child stops at
##   bridge-near   the near bank, aimed along the deck at the far bank
##   bridge-far    two metres past the crown, aimed at the far end
## Each stand saves one still and prints the same four look numbers `qa_look_play`
## prints (mean, structure, 4-bit colours, near band), plus the draws, primitives
## and objects in that frame and a 300-frame mean. `STARLIGHT_QA_TAG` names the
## files, so one code path makes the before and the after.
##
## It also says what a child can touch there: the bell's own trigger centre and
## the far-bank pieces that exist as real nodes, not as paint.

const FRAMES := 300
const FLOOR_MS := 1000.0 / 45.0
const GRID := Vector2i(32, 18)
const NEAR_RECT := Rect2(0.20, 0.88, 0.60, 0.10)
const BELL_CENTRE := Vector3(8.0, 5.6, 0.0)

var tag := "run"


func _scenario() -> void:
	tag = OS.get_environment("STARLIGHT_QA_TAG")
	if tag.is_empty():
		tag = "run"
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _wait_control()
	if game.island.id != "meadow" and not await _go("meadow"):
		_check(false, "The probe reached the Meadow")
		return
	await _seconds(1.2)
	await _stand("market-far", Vector3(1.2, 0.0, 12.0), Vector3(7.6, 1.7, 5.2))
	await _stand("market-near", Vector3(2.7, 0.0, 10.4), Vector3(7.0, 1.4, 4.6))
	await _hide_and_compare("market-near", "market_read", Rect2(0.20, 0.18, 0.62, 0.52))
	var along := Vector3(PondBridgeFrame.ALONG.x, 0.0, PondBridgeFrame.ALONG.y)
	# The near bank at the foot of the ramp, which is where a child stands when
	# they decide whether to cross — not 9 m back on the grass.
	var near := PondBridgeFrame.CENTRE + along * 9.0
	var far := PondBridgeFrame.CENTRE - along * 9.0
	# Aimed at the far gate, not at a point in the grass: the question is whether
	# the near bank shows the child where to go.
	var gate: Vector3 = far + Vector3(0.0, 1.2, 0.0)
	if game.get("world") != null and game.world.has_method("arch_point"):
		gate = game.world.arch_point() + Vector3(0.0, 1.3, 0.0)
	await _stand("bridge-near", near, gate)
	await _hide_and_compare("bridge-near", "bridge_arch", Rect2(0.30, 0.05, 0.45, 0.35))
	await _stand("bridge-far", PondBridgeFrame.CENTRE - along * 2.0, far + Vector3(0.0, 0.9, 0.0))
	_affordances()


## What a child can reach and see there, named by node, not by opinion.
func _affordances() -> void:
	var stalls := root.get_tree().get_nodes_in_group("village_stall").size()
	var props := root.get_tree().get_nodes_in_group("village_prop").size()
	var lanterns := root.get_tree().get_nodes_in_group("paper_lantern").size()
	# The market's real way in: a stall offers a price when the child is close
	# enough, and `quote` is that offer. -1 means nothing to do here.
	var quote := -1
	var market_at := Vector3.ZERO
	if game.island.get("market") != null and is_instance_valid(game.island.market):
		quote = int(game.island.market.quote)
		market_at = game.island.market.global_position
	print("P228_AFFORD market_quote=%d market_at=%s child=%s gap=%.1f m" % [
		quote, str(market_at.round()), str(explorer.global_position.round()),
		explorer.global_position.distance_to(market_at),
	])
	# The far bank: every real node standing within 6 m of the far end of the deck.
	var along := Vector3(PondBridgeFrame.ALONG.x, 0.0, PondBridgeFrame.ALONG.y)
	var far := PondBridgeFrame.CENTRE - along * 9.0
	var near_far: Array[String] = []
	for node in root.find_children("*", "Node3D", true, false):
		if node.is_queued_for_deletion():
			continue
		var at: Vector3 = (node as Node3D).global_position
		if Vector2(at.x - far.x, at.z - far.z).length() > 6.0 or at.y < far.y - 3.0:
			continue
		var id := String(node.name)
		if id.contains("@") or id.is_empty():
			continue
		if id.contains("Bell") or id.contains("Lamp") or id.contains("Lantern") or id.contains("Post") or id.contains("Beacon") or id.contains("Crate") or id.contains("Arch") or id.contains("Shrine") or id.contains("Sign") or id.contains("Bench"):
			near_far.append("%s@%s" % [id, str(at.round())])
	print("P228_AFFORD bell_nodes=%d bell_centre=%s stalls=%d props=%d lanterns=%d far_nodes=%d [%s]" % [
		0, str(BELL_CENTRE.round()), stalls, props, lanterns, near_far.size(), ", ".join(near_far),
	])
	var gap := explorer.global_position.distance_to(BELL_CENTRE)
	print("P228_AFFORD bell_gap_from_last_stand=%.1f m" % gap)


## The proof that the piece is in the stand's frame at all: hide what this pass
## built, draw the same view again, and count the samples in the band the place
## occupies that changed. A shape the child cannot see changes no pixel.
func _hide_and_compare(stand: String, group: String, band: Rect2) -> void:
	var before := Image.load_from_file(out_dir.path_join("228-%s-%s.png" % [stand, tag]))
	if before == null:
		return
	var hidden: Array[Node] = []
	for node in root.find_children("*", "Node3D", true, false):
		if node.is_in_group(group) and node is Node3D:
			hidden.append(node)
			(node as Node3D).visible = false
	if hidden.is_empty():
		print("HIDE228 stand=%s group=%s nodes=0 (nothing to hide)" % [stand, group])
		return
	_ensure_playing()
	await _seconds(0.5)
	for i in 8:
		await RenderingServer.frame_post_draw
	var shot_name := "228-%s-no-%s-%s" % [stand, group, tag]
	root.get_texture().get_image().save_png(out_dir.path_join(shot_name + ".png"))
	var after := Image.load_from_file(out_dir.path_join(shot_name + ".png"))
	for node: Node in hidden:
		if is_instance_valid(node):
			(node as Node3D).visible = true
	if after == null:
		return
	var changed := 0
	var total := 0
	var delta := 0.0
	for y in 24:
		for x in 32:
			var u := band.position.x + band.size.x * (float(x) + 0.5) / 32.0
			var v := band.position.y + band.size.y * (float(y) + 0.5) / 24.0
			var a := _lum(before, u, v)
			var b := _lum(after, u, v)
			total += 1
			delta += absf(a - b)
			if absf(a - b) > 0.02:
				changed += 1
	print("HIDE228 stand=%s group=%s nodes=%d changed=%d/%d mean_abs=%.4f file=%s.png" % [
		stand, group, hidden.size(), changed, total, delta / float(total), shot_name,
	])
	_check(changed > 0, "%s sees the %s pieces (%d of %d samples change when hidden)" % [stand, group, changed, total])


func _lum(image: Image, u: float, v: float) -> float:
	var w := image.get_width()
	var h := image.get_height()
	var c := image.get_pixel(clampi(int(u * w), 0, w - 1), clampi(int(v * h), 0, h - 1))
	return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b


func _stand(name: String, at: Vector3, look: Vector3) -> void:
	at.y = float(game.island._ground_at(at.x, at.z)) + 0.12
	explorer.global_position = at
	explorer.velocity = Vector3.ZERO
	_aim_at(look)
	_ensure_playing()
	await _seconds(0.9)
	await _frames(12)
	await _capture("228-%s-%s" % [name, tag])
	var image := Image.load_from_file(out_dir.path_join("228-%s-%s.png" % [name, tag]))
	var look_numbers := {}
	look_numbers = _measure(image) if image != null else {"mean": 0.0, "structure": 0.0, "colours": 0, "near": 0.0}
	var frames: Array[float] = []
	var draws := 0.0
	var prims := 0.0
	var objects := 0.0
	var last := Time.get_ticks_usec()
	for i in FRAMES:
		await process_frame
		var now := Time.get_ticks_usec()
		frames.append(float(now - last) / 1000.0)
		last = now
		draws += float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		prims += float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		objects += float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME))
	var total := 0.0
	var worst := 0.0
	var over := 0
	for value: float in frames:
		total += value
		worst = maxf(worst, value)
		if value > FLOOR_MS:
			over += 1
	var n := float(frames.size())
	print("L228 stand=%s tag=%s draw=%.0f prims=%.0f objects=%.0f mean_ms=%.2f worst_ms=%.1f over22=%d fps=%.1f mean=%.3f structure=%.3f colours=%d near=%.3f at=%s" % [
		name, tag, draws / n, prims / n, objects / n, total / n, worst, over, 1000.0 / (total / n),
		float(look_numbers.get("mean", 0.0)), float(look_numbers.get("structure", 0.0)),
		int(look_numbers.get("colours", 0)), float(look_numbers.get("near", 0.0)),
		str(explorer.global_position.round()),
	])
	_check(image != null, "A still was saved for %s" % name)
	_check(total / n < 22.2, "%s keeps its mean frame under 22.2 ms (%.2f)" % [name, total / n])
	# The market's real way in: a stall offers a price when the child is close
	# enough, and `quote` is that offer. -1 means nothing to do from here.
	var quote := -1
	if game.island.get("market") != null and is_instance_valid(game.island.market):
		quote = int(game.island.market.quote)
	print("L228_AFFORD stand=%s market_quote=%d bell_gap=%.1f m" % [
		name, quote, explorer.global_position.distance_to(BELL_CENTRE),
	])


func _measure(image: Image) -> Dictionary:
	var w := image.get_width()
	var h := image.get_height()
	var total := 0.0
	var total_sq := 0.0
	var seen := {}
	for y in GRID.y:
		for x in GRID.x:
			var c := image.get_pixel(clampi(int((float(x) + 0.5) / GRID.x * w), 0, w - 1), clampi(int((float(y) + 0.5) / GRID.y * h), 0, h - 1))
			var lum := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			total += lum
			total_sq += lum * lum
			seen[Vector3i(int(c.r * 15.0), int(c.g * 15.0), int(c.b * 15.0))] = true
	var n := float(GRID.x * GRID.y)
	var mean := total / n
	return {
		"mean": mean,
		"structure": sqrt(maxf(0.0, total_sq / n - mean * mean)),
		"colours": seen.size(),
		"near": _region(image, NEAR_RECT),
	}


func _region(image: Image, rect: Rect2) -> float:
	var w := image.get_width()
	var h := image.get_height()
	var total := 0.0
	var count := 0
	for y in 10:
		for x in 12:
			var u := rect.position.x + rect.size.x * (float(x) + 0.5) / 12.0
			var v := rect.position.y + rect.size.y * (float(y) + 0.5) / 10.0
			var c := image.get_pixel(clampi(int(u * w), 0, w - 1), clampi(int(v * h), 0, h - 1))
			total += 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			count += 1
	return total / maxf(float(count), 1.0)
