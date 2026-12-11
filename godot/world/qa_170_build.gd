extends Node

## Packaged proof for the 11.42 build (170). It runs inside the exported game,
## not the editor.
##
##   StarlightHollow.exe --qa-build-170 --qa-out=<folder> --data-root=<folder>
##       --qa-no-focus-pause --resolution 1920x1080 --audio-driver Dummy
##
## It proves the new content is in the shipped pack: both shelf pads stand at
## their merged spots, each one lands a child who touches nothing on the 3.19 m
## shelf top, the wind column still lifts, and the three dress passes are built
## and keep their beds clear. It also saves four stills through the game's own
## viewport. It writes no progress: point --data-root at a throwaway folder.
## `world/` is used, not `tools/`, because the export preset excludes tools/*
## and tests/*.

const BED_RADIUS := 1.6

var game: Node
var out_dir := ""
var stills: Array[String] = []
var checks := 0
var failures := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for arg in OS.get_cmdline_args():
		if arg.begins_with("--qa-out="):
			out_dir = arg.get_slice("=", 1)
	await get_tree().create_timer(0.8).timeout
	_run()


func _check(ok: bool, what: String) -> void:
	checks += 1
	if ok:
		print("PASS %s" % what)
	else:
		failures += 1
		print("FAIL %s" % what)


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _seconds(value: float) -> void:
	await get_tree().create_timer(value).timeout


func _run() -> void:
	print("BUILD170_EXPORT engine=%s version=%s renderer=%s adapter=%s window=%s data=%s" % [
		Engine.get_version_info().string,
		str(ProjectSettings.get_setting("application/config/version", "")),
		RenderingServer.get_current_rendering_method(),
		RenderingServer.get_video_adapter_name(),
		str(DisplayServer.window_get_size()),
		StoragePaths.root(),
	])
	_check(is_instance_valid(game), "the exported build boots its own game scene")
	if not is_instance_valid(game):
		print("BUILD170_EXPORT ok=false checks=%d failures=%d" % [checks, failures])
		get_tree().quit(1)
		return
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	await _seconds(0.8)
	if game.has_method("_begin_play"):
		game._begin_play()
	await _seconds(0.6)
	# A windowed boot finishes the cold open behind its veil, so wait for real
	# control before anything is measured or photographed.
	var deadline := Time.get_ticks_msec() + 60000
	while is_instance_valid(game.explorer) and not game.explorer.active and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	var in_control: bool = is_instance_valid(game.explorer) and game.explorer.active
	_check(in_control, "the exported build hands the child control (active=%s)" % str(in_control))
	if not in_control:
		print("BUILD170_EXPORT ok=false checks=%d failures=%d" % [checks, failures])
		get_tree().quit(1)
		return
	game.explorer.set_active(true)
	# The stills are of the place, not of the caption band: the HUD would cover the
	# pad in the ride frame and put an unrelated lesson line over every shot.
	if is_instance_valid(game.hud):
		game.hud.visible = false
	await _frames(30)
	# The Falls, timed: this is the world build of the island in the shipped pack.
	var started := Time.get_ticks_msec()
	game._travel("falls")
	var build_ms := Time.get_ticks_msec() - started
	await _seconds(1.0)
	var island = game.island
	_check(is_instance_valid(island) and island.id == "falls", "the exported build reaches Tallybrook Falls")
	if not is_instance_valid(island) or island.id != "falls":
		print("BUILD170_EXPORT ok=false checks=%d failures=%d" % [checks, failures])
		get_tree().quit(2)
		return
	print("BUILD170_EXPORT falls_build_ms=%d" % build_ms)
	var ex = game.explorer
	var shelf = island.ledge
	var top_y := float(shelf.top)
	var centre := Vector2(shelf.position.x, shelf.position.z)
	print("BUILD170_SHELF at=(%.2f, %.2f, %.2f) top=%.3f" % [shelf.position.x, shelf.position.y, shelf.position.z, top_y])
	# 1. Both shelf pads, and the trail pad, at their merged spots. A position is
	# compared, not a comment: 0.02 m is the print's own rounding.
	var pads: Array = island.bounce_pads
	_check(pads.size() == 3, "the shipped Falls carries three leaf pads (%d)" % pads.size())
	var south = _pad_named(island, "pad-shelf-south")
	var north = _pad_named(island, "pad-shelf-north")
	var trail = _pad_named(island, "pad-trail")
	_check(is_instance_valid(south) and is_instance_valid(north) and is_instance_valid(trail), "the shipped Falls names all three pads")
	if not (is_instance_valid(south) and is_instance_valid(north) and is_instance_valid(trail)):
		print("BUILD170_EXPORT ok=false checks=%d failures=%d" % [checks, failures])
		get_tree().quit(3)
		return
	for pair in [[south, "pad-shelf-south", 7.0, 24.0], [north, "pad-shelf-north", 7.0, 20.2], [trail, "pad-trail", 9.2, 28.4]]:
		var pad: Node3D = pair[0]
		var want_x := float(pair[2])
		var want_z := float(pair[3])
		var dx := absf(pad.position.x - want_x)
		var dz := absf(pad.position.z - want_z)
		print("BUILD170_PAD id=%s at=(%.3f, %.3f, %.3f) ground=%.3f aim=%s" % [
			String(pair[1]), pad.position.x, pad.position.y, pad.position.z, float(pad.ground), str(pad.aim),
		])
		_check(dx <= 0.02 and dz <= 0.02, "the shipped %s stands at (%.1f, %.1f) — off by (%.3f, %.3f) m" % [String(pair[1]), want_x, want_z, dx, dz])
	# Both shelf pads aim at the top's centre; the trail pad aims nowhere.
	for pad: Node3D in [south, north]:
		var aimed: bool = pad.aim != Vector3.INF and Vector2(pad.aim.x, pad.aim.z).distance_to(centre) <= 0.05 and absf(pad.aim.y - top_y) <= 0.05
		_check(aimed, "the shipped %s aims at the shelf top (aim %s, top centre (%.2f, %.2f, %.2f))" % [String(pad.id), str(pad.aim), centre.x, top_y, centre.y])
	_check(trail.aim == Vector3.INF, "the shipped trail pad still aims nowhere (straight up)")
	# 2. Scene order in the shipped pack: the pads are in the tree before the
	# Falls dress, because the dress reads its beds off the live pads.
	var dress_ok: bool = is_instance_valid(island.falls_dress)
	_check(dress_ok, "the shipped Falls builds its ground dress")
	if dress_ok:
		var order_ok: bool = south.get_index() < island.falls_dress.get_index() and north.get_index() < island.falls_dress.get_index()
		_check(order_ok, "the shipped pads stand in the tree before the Falls dress (pad %d, dress %d)" % [south.get_index(), island.falls_dress.get_index()])
		var beds: Array[Vector2] = []
		for pad: Node3D in pads:
			beds.append(Vector2(pad.position.x, pad.position.z))
		var facts := _dress_facts(island.falls_dress, beds)
		# The dummy renderer of a headless run keeps no readable instance
		# transforms, so a bed distance taken there is a number about nothing.
		# The test is spent only in a real window, and the log says so.
		var measurable: bool = DisplayServer.get_name() != "headless"
		print("BUILD170_DRESS id=falls nodes=%d instances=%d measured=%s min_bed=%.3f tall_in_bed=%d closest=%s at=(%.2f, %.2f, %.2f)" % [
			int(facts.nodes), int(facts.instances), str(measurable), float(facts.min_bed), int(facts.tall),
			String(facts.get("closest_node", "")), facts.closest_point.x, facts.closest_point.y, facts.closest_point.z,
		])
		_check(int(facts.instances) > 0, "the shipped Falls dress carries pieces (%d instances in %d nodes)" % [int(facts.instances), int(facts.nodes)])
		if measurable:
			_check(float(facts.min_bed) >= BED_RADIUS, "no Falls dress piece reaches into a pad bed (closest footprint %.3f m, bed %.1f m)" % [float(facts.min_bed), BED_RADIUS])
			_check(int(facts.tall) == 0, "no Falls dress piece reaches into a pad bed (%d)" % int(facts.tall))
		else:
			print("BUILD170_DRESS id=falls beds unmeasured reason=headless")
	# 3. The north pad from the chase camera, before anything is flown: she stands
	# 4.6 m east and 2.2 m south of it on the floor and faces the leaf bed, so the
	# frame is the real camera and her body does not sit on top of the pad.
	ex.third_person = true
	if ex.has_method("_apply_view"):
		ex._apply_view()
	var look_from := Vector3(north.position.x + 2.9, float(north.ground) + 0.12, north.position.z - 2.3)
	ex.global_position = look_from
	ex.velocity = Vector3.ZERO
	ex.rotation.y = atan2(-(north.position.x - look_from.x), -(north.position.z - look_from.z))
	await _seconds(0.7)
	ex.camera.make_current()
	await _frames(4)
	await _still("170-01-north-pad")
	print("BUILD170_PAD_VIEW pad=%s child=%s camera=%s" % [
		str(north.position), str(ex.global_position.round()), str(ex.camera.global_position.round()),
	])
	# 4. The south pad: a child stands on it, touches nothing, and comes down on
	# the top. A still is taken on the way up, so the same run shows the ride.
	await _no_input_landing(ex, south, top_y, centre, "south", "170-02-pad-ride")
	# 5. The north pad, the same way, no still.
	await _no_input_landing(ex, north, top_y, centre, "north", "")
	# 6. The wind still lifts from the shipped column.
	var column: Node3D = island.wind
	_check(is_instance_valid(column), "the shipped Falls carries the wind column")
	if is_instance_valid(column):
		var base_y := float(column.base_y)
		ex.third_person = true
		ex.velocity = Vector3(0, -1.35, 0)
		ex.global_position = Vector3(column.position.x, base_y + 1.4, column.position.z)
		ex.gliding = true
		ex.glide_time = 1.0
		ex.set_active(true)
		Input.action_press("jump")
		var ride_start: float = ex.global_position.y
		await _seconds(1.0)
		var after_one: float = ex.global_position.y
		var held_one: bool = ex.in_wind
		await _seconds(0.6)
		var ride_y: float = ex.global_position.y
		var held: bool = ex.in_wind
		print("BUILD170_WIND column=%s base=%.3f cap=%.3f start=%.3f one_s=%.3f ride=%.3f climb=%.3f caught=%d" % [
			str(column.position), base_y, float(column.cap_y), ride_start, after_one, ride_y,
			ride_y - ride_start, ex.wind_catches,
		])
		_check(held_one and held, "the shipped wind holds her inside the column")
		_check(ride_y - ride_start > 2.0, "the shipped wind still lifts her (%.2f m in 1.6 s)" % (ride_y - ride_start))
		var peak_y: float = ride_y
		for i in 90:
			await get_tree().physics_frame
			peak_y = maxf(peak_y, ex.global_position.y)
		_check(peak_y <= float(column.cap_y) + 0.10, "the shipped wind stops at its cap (peak %.2f, cap %.2f)" % [peak_y, float(column.cap_y)])
		Input.action_release("jump")
		await _frames(4)
	# 7. One wide Falls frame from a fixed camera, so the dress, both pads, the
	# shelf, the column and the perch are in one picture. She stands on the worn
	# way first: a wide shot of the place, with the child in it.
	ex.velocity = Vector3.ZERO
	ex.global_position = Vector3(3.0, float(island._ground_at(3.0, 27.6)) + 0.12, 27.6)
	ex.rotation.y = atan2(-(shelf.position.x - 3.0), -(shelf.position.z - 27.6))
	await _seconds(0.5)
	var wide := Camera3D.new()
	wide.fov = 70.0
	wide.far = 310.0
	game.add_child(wide)
	wide.global_position = Vector3(-2.0, float(shelf.position.y) + 7.5, 35.5)
	wide.look_at(Vector3(7.5, float(shelf.position.y) + 1.6, 22.5), Vector3.UP)
	wide.make_current()
	await _frames(8)
	await _still("170-03-falls-wide")
	wide.queue_free()
	ex.camera.make_current()
	# 8. The Words glade: travel there, prove its dress is in the pack too, and
	# shoot the real camera down the worn way.
	game._travel("words")
	await _seconds(1.0)
	var words = game.island
	_check(is_instance_valid(words) and words.id == "words", "the exported build reaches the Words glade")
	if is_instance_valid(words) and words.id == "words":
		var glade_ok: bool = is_instance_valid(words.words_dress)
		_check(glade_ok, "the shipped Words builds its ground dress")
		if glade_ok:
			var facts := _dress_facts(words.words_dress, [])
			print("BUILD170_DRESS id=words nodes=%d instances=%d first=%s at=(%.2f, %.2f, %.2f)" % [
				int(facts.nodes), int(facts.instances), String(facts.get("closest_node", "")),
				facts.closest_point.x, facts.closest_point.y, facts.closest_point.z,
			])
			_check(int(facts.instances) > 0, "the shipped Words dress carries pieces (%d instances in %d nodes)" % [int(facts.instances), int(facts.nodes)])
		var at := AdventureContent.vec(words.definition.get("spawn", words.definition.center))
		at.y = float(words._ground_at(at.x, at.z)) + 0.12
		var middle := AdventureContent.vec(words.definition.center)
		ex.set_active(true)
		ex.global_position = at
		ex.velocity = Vector3.ZERO
		ex.rotation.y = atan2(-(middle.x - at.x), -(middle.z - at.z))
		ex.third_person = true
		await _seconds(0.8)
		ex.camera.make_current()
		await _frames(4)
		await _still("170-04-words")
		print("BUILD170_WORDS_VIEW child=%s camera=%s middle=%s" % [
			str(ex.global_position.round()), str(ex.camera.global_position.round()), str(middle.round()),
		])
	print("BUILD170_EXPORT ok=%s checks=%d failures=%d stills=%s out=%s" % [
		str(failures == 0), checks, failures, str(stills), out_dir,
	])
	await _seconds(0.2)
	get_tree().quit(0 if failures == 0 else 4)


## A child stands on the pad and touches nothing until she lands. Every number
## below is the exported build's own: one launch, a rise above a jump, a landing
## on the top, a small miss and a soft descent.
func _no_input_landing(ex, pad: Node3D, top_y: float, centre: Vector2, tag: String, still_name: String) -> void:
	var launches_before: int = ex.pad_launches
	ex.velocity = Vector3.ZERO
	ex.global_position = Vector3(pad.position.x, float(pad.ground) + 0.12, pad.position.z)
	var start_y: float = ex.global_position.y
	var peak := start_y
	var fastest := 0.0
	var grabbed := 0
	var flew := false
	var landed_y := start_y
	var landed_at := centre
	for i in 150:
		await get_tree().physics_frame
		peak = maxf(peak, ex.global_position.y)
		grabbed = maxi(grabbed, int(ex.grab_state))
		if ex.spring_air:
			flew = true
			fastest = minf(fastest, ex.velocity.y)
		elif flew:
			landed_y = ex.global_position.y
			landed_at = Vector2(ex.global_position.x, ex.global_position.z)
			break
		if i == 40 and not still_name.is_empty():
			# The arc's own top, seen from the side so she is unmistakably in the
			# air over the pad. A still takes longer than a frame, so time stops
			# for the capture and the flight resumes straight after it.
			Engine.time_scale = 0.0
			var ride := Camera3D.new()
			ride.fov = 70.0
			ride.far = 310.0
			game.add_child(ride)
			ride.global_position = Vector3(pad.position.x + 3.2, float(pad.ground) + 3.4, pad.position.z + 5.2)
			ride.look_at(Vector3(pad.position.x, float(pad.ground) + 1.7, pad.position.z), Vector3.UP)
			ride.make_current()
			await _frames(2)
			await _still(still_name)
			print("BUILD170_RIDE_CAM pad=%s height=%.2f camera=%s" % [tag, ex.global_position.y - float(pad.ground), str(ride.global_position.round())])
			ride.queue_free()
			ex.camera.make_current()
			await _frames(1)
			Engine.time_scale = 1.0
	var launched: int = ex.pad_launches - launches_before
	var miss := landed_at.distance_to(centre)
	print("BUILD170_PAD_FLIGHT pad=%s rise=%.3f peak=%.3f landed=%.3f miss=%.3f descent=%.2f grabs=%d launches=%d" % [
		tag, peak - start_y, peak, landed_y, miss, fastest, grabbed, launched,
	])
	_check(launched == 1, "the shipped %s pad fires once on one landing (%d)" % [tag, launched])
	_check(flew, "the shipped %s pad throws her into the air" % tag)
	_check(peak - start_y > 3.0, "the shipped %s pad throws her above a jump (%.2f m)" % [tag, peak - start_y])
	_check(absf(landed_y - top_y) <= 0.20, "she comes down on the %.2f m shelf top (feet at %.2f m)" % [top_y, landed_y])
	_check(miss <= 0.60, "she comes down within 0.60 m of the top's centre (%.2f m)" % miss)
	_check(grabbed == 0, "she lands on the top without a grab (grab state %d)" % grabbed)
	# -7.0 m/s is the explorer's own hard-land line (`fall_speed < -7.0`), so this
	# is the game's line, not a number chosen for the probe.
	_check(fastest > -7.0, "the landing is soft, not a slam (descent %.2f m/s, hard line -7.0)" % fastest)


func _pad_named(island: Node, pad_name: String) -> Node3D:
	for pad in island.bounce_pads:
		if String(pad.id) == pad_name:
			return pad
	return null


## Counts the dress pieces and measures the closest one to any pad bed. `tall` is
## the number of pieces whose own centre sits inside BED_RADIUS of a bed, which
## is the rule the dress pass promises to keep.
func _dress_facts(root: Node, beds: Array[Vector2]) -> Dictionary:
	var nodes := 0
	var instances := 0
	var tall := 0
	var closest := 1.0e9
	var closest_node := ""
	var closest_point := Vector3.ZERO
	var first_node := ""
	var first_point := Vector3.ZERO
	var queue: Array[Node] = [root]
	while not queue.is_empty():
		var node: Node = queue.pop_back()
		for child in node.get_children():
			queue.append(child)
		if node == root:
			continue
		nodes += 1
		var points: Array[Vector3] = []
		var reaches: Array[float] = []
		# A piece is measured by its own footprint, not its centre: a boulder whose
		# middle stands 1.95 m out can still lean its shoulder into a 1.6 m bed.
		# The mesh's AABB turned by the instance basis gives that footprint's
		# reach, which is subtracted from the centre distance.
		var multi := node as MultiMeshInstance3D
		if multi != null and multi.multimesh != null and multi.multimesh.mesh != null:
			var box: AABB = multi.multimesh.mesh.get_aabb()
			var corners: Array[Vector3] = [
				Vector3(box.position.x, 0.0, box.position.z),
				Vector3(box.end.x, 0.0, box.position.z),
				Vector3(box.position.x, 0.0, box.end.z),
				Vector3(box.end.x, 0.0, box.end.z),
			]
			for i in multi.multimesh.instance_count:
				var spot: Transform3D = multi.global_transform * multi.multimesh.get_instance_transform(i)
				var reach := 0.0
				for corner: Vector3 in corners:
					reach = maxf(reach, (spot.basis * corner).length())
				points.append(spot.origin)
				reaches.append(reach)
		else:
			var mesh := node as MeshInstance3D
			if mesh != null:
				points.append(mesh.global_position)
				reaches.append(0.0)
		instances += points.size()
		for index in points.size():
			var point: Vector3 = points[index]
			var reach: float = reaches[index]
			if first_node.is_empty():
				first_node = String(node.name)
				first_point = point
			for bed: Vector2 in beds:
				var gap := Vector2(point.x, point.z).distance_to(bed) - reach
				if gap < closest:
					closest = gap
					closest_node = String(node.name)
					closest_point = point
				if gap < BED_RADIUS:
						tall += 1
	if closest_node.is_empty():
		closest_node = first_node
		closest_point = first_point
	return {"nodes": nodes, "instances": instances, "tall": tall, "min_bed": closest, "closest_node": closest_node, "closest_point": closest_point}


func _still(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		print("BUILD170_STILL skipped name=%s reason=headless" % name)
		return
	var dir := out_dir
	if dir.is_empty():
		dir = StoragePaths.log_dir()
	DirAccess.make_dir_recursive_absolute(dir)
	var png := dir.path_join(name + ".png")
	DirAccess.remove_absolute(png)
	for i in 3:
		await RenderingServer.frame_post_draw
	var image := game.get_viewport().get_texture().get_image()
	if image == null:
		_check(false, "the still %s was captured" % name)
		return
	if image.save_png(png) == OK:
		stills.append(png)
		print("BUILD170_STILL name=%s size=%dx%d bytes=%d" % [name, image.get_width(), image.get_height(), FileAccess.get_file_as_bytes(png).size()])
	else:
		_check(false, "the still %s was captured" % name)
