# Piece 680: ambient life probe for Grove and Falls (dev tree, real window,
# D3D12, 1200x690, HUD visible).
#
# One probe, two uses: it runs against a tree WITHOUT ambient life (node absent
# -> "before" stills and frame times) and against a tree WITH AmbientLife
# (`island.get_node_or_null("AmbientLife")` -> counts, reaction, colliders,
# frame times with the life shown and hidden).
#
# Per zone (grove, falls):
#   - life facts: hare / bird counts, MultiMesh instance counts, draw nodes;
#   - placement: every home at least PATH_MARGIN off the straight walk line,
#     outside every scenery exclusion bubble and outside every solid prop;
#   - reaction: calm at the arrival spot and at the walking spot (outside both
#     radii), startles inside the radii, settles, stays calm, fires again after
#     the child leaves and returns, and holds still under reduced motion;
#   - stills: <zone>-far-arrival, <zone>-far-walk, <zone>-near-arrival,
#     <zone>-near-walk (near ones snapped mid-burst);
#   - frame time: arrival stand and walking stand, 240 frames each, two samples
#     with the life shown and two with it hidden (control), vsync off; draws
#     and primitives per sample.
#
# Run: STARLIGHT_QA_GRABBER=0 Godot --path godot --windowed
#   --rendering-driver d3d12 --resolution 1200x690 --position 0,0
#   --script res://tools/qa/qa_680_ambient_life.gd -- <out dir>
extends "res://tools/qa/qa_base.gd"

const ZONES := ["grove", "falls"]
## The walking stand sits 3.6 m ahead of the arrival spot on the centre line,
## outside both radii; the near stand sits on the path at t = 6.6, side -0.6,
## inside both.
const WALK_STEP := 3.6
const NEAR_T := 6.6
const NEAR_SIDE := -0.8
const WALK_PITCH := -0.22
## The landmark camera bubble keeps tall scenery out of the landmark view; it
## is not a ground-life rule (see ambient_life.gd LANDMARK_BUBBLE).
const LANDMARK_BUBBLE := 11.9
const NEAR_TIME := 0.26
const PERF_FRAMES := 240
const PERF_SAMPLES := 2
const REACT_TIME := 0.30
const SETTLE_WAIT := 0.30


func _snap(name: String) -> void:
	var png := out_dir.path_join(name + ".png")
	DirAccess.remove_absolute(png)
	for i in 6:
		_hud_on()
		await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(png)
	_check(result == OK, "Saved %s.png" % name)


func _hud_on() -> void:
	game.hud.visible = true
	game.hud.caption_time = 0.0
	if is_instance_valid(game.hud.caption_card):
		game.hud.caption_card.visible = false


func _stand(at: Vector3, yaw: float, pitch: float, cam_x: float) -> void:
	explorer.set_active(true)
	explorer.position = at
	explorer.rotation.y = yaw
	explorer.look_pitch = pitch
	explorer.camera.rotation.x = cam_x
	explorer.velocity = Vector3.ZERO
	explorer._chase_started = false


func _goto_zone(zone: String) -> bool:
	game._load_island(zone)
	await _seconds(0.4)
	var wait_until := Time.get_ticks_msec() + 30000
	var steady_since := 0
	while Time.get_ticks_msec() < wait_until:
		var now := Time.get_ticks_msec()
		var ready: bool = is_instance_valid(game.island) and game.island.id == zone \
			and explorer.active and not bool(game.warmup_running) and not bool(game.travel_queued) \
			and game.find_child("LoadingSplash", true, false) == null
		if ready:
			if steady_since == 0:
				steady_since = now
			elif now - steady_since >= 1500:
				break
		else:
			steady_since = 0
		await process_frame
	await _seconds(0.5)
	return is_instance_valid(game.island) and game.island.id == zone and explorer.active


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _scenario() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var deadline := Time.get_ticks_msec() + 60000
	while is_instance_valid(explorer) and not explorer.active and Time.get_ticks_msec() < deadline:
		await process_frame
	_check(is_instance_valid(explorer) and explorer.active, "control arrives before the zone run")
	if not is_instance_valid(explorer) or not explorer.active:
		_complete()
		return
	await _skip_cinematic()
	explorer.set_active(true)
	await _seconds(0.5)
	var total_stills := 0
	for zone: String in ZONES:
		if not await _goto_zone(zone):
			_check(false, "%s is the loaded island for its run" % zone)
			continue
		_check(true, "%s is the loaded island for its run" % zone)
		var def: Dictionary = game.island.definition
		var spawn := AdventureContent.vec(def.spawn)
		var center := AdventureContent.vec(def.center)
		var dir := center - spawn
		dir.y = 0.0
		dir = dir.normalized()
		var side := Vector3(-dir.z, 0.0, dir.x)
		var yaw_arrival := float(def.get("spawn_yaw", 0.0))
		var yaw_walk := atan2(-dir.x, -dir.z)
		var arrival := spawn + Vector3.UP * 0.06
		var walk_at := spawn + dir * WALK_STEP
		walk_at.y = float(game.island._ground_at(walk_at.x, walk_at.z)) + 0.06
		var near_flat := spawn + dir * NEAR_T + side * NEAR_SIDE
		var near_at := Vector3(near_flat.x, float(game.island._ground_at(near_flat.x, near_flat.z)) + 0.06, near_flat.z)

		# --- life facts and placement ----------------------------------------
		var life: Node = game.island.get_node_or_null("AmbientLife")
		var present := life != null
		var consts: Dictionary = {}
		var hare_radius := 3.2
		var hare_rearm := 4.3
		var flock_radius := 5.0
		var path_margin := 2.1
		var max_leave := 1.25
		var hares := 0
		var expected_hares := 6
		var expected_birds := 4
		var birds := 0
		if present:
			consts = life.get_script().get_script_constant_map()
			hare_radius = float(consts.get("HARE_RADIUS", hare_radius))
			hare_rearm = float(consts.get("HARE_REARM", hare_rearm))
			flock_radius = float(consts.get("FLOCK_RADIUS", flock_radius))
			path_margin = float(consts.get("PATH_MARGIN", path_margin))
			max_leave = float(consts.get("HARE_MAX_LEAVE", max_leave))
			hares = life.hare_count()
			birds = life.bird_count()
			expected_hares = int(consts.get("HARE_WANT", 6))
			expected_birds = int(consts.get("BIRD_WANT", 4))
			_check(hares == expected_hares, "%s places %d hares (got %d)" % [zone, expected_hares, hares])
			_check(birds == expected_birds, "%s places %d birds (got %d)" % [zone, expected_birds, birds])
			if life.get_hares_multimesh() == null or life.get_flock_multimesh() == null:
				_check(false, "%s built both MultiMeshes (hares=%d birds=%d)" % [zone, hares, birds])
				continue
			var hare_mm: MultiMesh = life.get_hares_multimesh().multimesh
			var flock_mm: MultiMesh = life.get_flock_multimesh().multimesh
			_check(hare_mm.instance_count == hares and hare_mm.visible_instance_count == hares, "%s hare MultiMesh draws all %d instances" % [zone, hares])
			_check(flock_mm.instance_count == birds and flock_mm.visible_instance_count == birds, "%s flock MultiMesh draws all %d instances" % [zone, birds])
			_check(life.get_child_count() == 2, "%s AmbientLife holds two MultiMesh nodes (got %d)" % [zone, life.get_child_count()])
			var space: PhysicsDirectSpaceState3D = game.island.get_world_3d().direct_space_state
			var bubble_fail := 0
			var solid_fail := 0
			var line_fail := 0
			var exclusions: Array = game.island._scenery_exclusions()
			for list in [["hare", hares, true], ["bird", birds, false]]:
				var kind: String = list[0]
				for i in int(list[1]):
					var home: Vector3 = life.get_hare_home(i) if bool(list[2]) else life.get_bird_home(i)
					var rel := Vector2(home.x - spawn.x, home.z - spawn.z)
					var along := rel.dot(Vector2(dir.x, dir.z))
					var lat := absf(rel.dot(Vector2(side.x, side.z)))
					if lat < path_margin - 0.001 or along <= 0.0 or along >= Vector2(center.x - spawn.x, center.z - spawn.z).length():
						line_fail += 1
					for area: Vector4 in exclusions:
						if area.z >= LANDMARK_BUBBLE:
							continue
						if Vector2(home.x - area.x, home.z - area.y).length() < area.z + 0.4:
							bubble_fail += 1
					var shape := SphereShape3D.new()
					shape.radius = 0.45
					var query := PhysicsShapeQueryParameters3D.new()
					query.shape = shape
					query.transform = Transform3D(Basis(), home + Vector3(0.0, 0.45, 0.0))
					query.collision_mask = 1 | 4
					query.collide_with_bodies = true
					query.collide_with_areas = false
					for hit: Dictionary in space.intersect_shape(query, 8):
						var collider := hit.get("collider") as Node
						if collider != null and not GroundProbe.is_ground(collider):
							solid_fail += 1
					print("QA680_HOME zone=%s kind=%s i=%d at=(%.2f, %.2f, %.2f) along=%.2f side=%.2f" % [zone, kind, i, home.x, home.y, home.z, along, lat])
			_check(line_fail == 0, "%s keeps all life at least %.1f m off the walk line (got %d on it)" % [zone, path_margin, line_fail])
			_check(bubble_fail == 0, "%s keeps all life outside every scenery bubble (got %d in)" % [zone, bubble_fail])
			_check(solid_fail == 0, "%s keeps all life outside every solid prop (got %d in)" % [zone, solid_fail])
			print("QA680_LIFE zone=%s node=1 hares=%d birds=%d draw_nodes=%d hare_radius=%.2f hare_rearm=%.2f flock_radius=%.2f path_margin=%.2f" % [zone, hares, birds, life.get_child_count(), hare_radius, hare_rearm, flock_radius, path_margin])

			# --- reaction: outside the radii stays calm ----------------------
			_stand(arrival, yaw_arrival, 0.0, -0.02)
			await _seconds(1.0)
			explorer.camera.make_current()
			_hud_on()
			await _frames(6)
			var nearest_hare := INF
			var shown_hare := 0.0
			var shown_bird := 0.0
			for i in hares:
				nearest_hare = minf(nearest_hare, _flat(explorer.position, life.get_hare_pos(i)))
				shown_hare = maxf(shown_hare, _flat(life.get_hare_pos(i), life.get_hare_home(i)))
			for i in birds:
				shown_bird = maxf(shown_bird, _flat(life.get_bird_pos(i), life.get_bird_home(i)))
			var far_flock := _flat(explorer.position, life.flock_centre())
			_check(not life.is_reacting(), "%s arrival spot stays calm (nearest hare %.2f m, flock centre %.2f m, reacting=%s)" % [zone, nearest_hare, far_flock, str(life.is_reacting())])
			_check(shown_hare < 0.02 and shown_bird < 0.02, "%s arrival spot: nothing displaced (hare %.3f m, bird %.3f m)" % [zone, shown_hare, shown_bird])
			print("QA680_FAR zone=%s view=arrival nearest_hare=%.2f hare_radius=%.2f flock_dist=%.2f flock_radius=%.2f reacting=%s" % [zone, nearest_hare, hare_radius, far_flock, flock_radius, str(life.is_reacting())])

			# Walking view spot: outside both radii.
			_stand(walk_at, yaw_walk, WALK_PITCH, WALK_PITCH)
			await _seconds(1.0)
			explorer.camera.make_current()
			_hud_on()
			await _frames(6)
			var walk_hare := INF
			shown_hare = 0.0
			shown_bird = 0.0
			for i in hares:
				walk_hare = minf(walk_hare, _flat(explorer.position, life.get_hare_pos(i)))
				shown_hare = maxf(shown_hare, _flat(life.get_hare_pos(i), life.get_hare_home(i)))
			for i in birds:
				shown_bird = maxf(shown_bird, _flat(life.get_bird_pos(i), life.get_bird_home(i)))
			var walk_flock := _flat(explorer.position, life.flock_centre())
			_check(walk_hare > hare_radius and walk_flock > flock_radius, "%s walk spot sits outside both radii (hare %.2f > %.1f, flock %.2f > %.1f)" % [zone, walk_hare, hare_radius, walk_flock, flock_radius])
			_check(not life.is_reacting() and shown_hare < 0.02 and shown_bird < 0.02, "%s walk spot stays calm (reacting=%s hare %.3f bird %.3f)" % [zone, str(life.is_reacting()), shown_hare, shown_bird])
			print("QA680_FAR zone=%s view=walk nearest_hare=%.2f hare_radius=%.2f flock_dist=%.2f flock_radius=%.2f reacting=%s" % [zone, walk_hare, hare_radius, walk_flock, flock_radius, str(life.is_reacting())])

			# --- reaction: inside the radii fires, settles, calms ------------
			_stand(arrival, yaw_arrival, 0.0, -0.02)
			await _seconds(0.5)
			_stand(near_at, yaw_walk, WALK_PITCH, WALK_PITCH)
			await _seconds(REACT_TIME)
			var near_hare := INF
			for i in hares:
				near_hare = minf(near_hare, _flat(explorer.position, life.get_hare_home(i)))
			var near_flock := _flat(explorer.position, life.flock_centre())
			var hop_peak := 0.0
			var bird_peak := 0.0
			var hop_move := 0.0
			for i in hares:
				var p: Vector3 = life.get_hare_pos(i)
				hop_peak = maxf(hop_peak, p.y - life.get_hare_home(i).y)
				hop_move = maxf(hop_move, _flat(p, life.get_hare_home(i)))
			for i in birds:
				bird_peak = maxf(bird_peak, life.get_bird_pos(i).y - life.get_bird_home(i).y)
			_check(near_hare < hare_radius and near_flock < flock_radius, "%s near spot sits inside both radii (hare %.2f < %.1f, flock %.2f < %.1f)" % [zone, near_hare, hare_radius, near_flock, flock_radius])
			_check(life.is_reacting() and life.hare_reacting() and life.flock_reacting(), "%s reaction fires inside the radius (hare=%s flock=%s)" % [zone, str(life.hare_reacting()), str(life.flock_reacting())])
			_check(hop_move > 0.10, "%s hares are mid-hop after %.2f s (moved %.2f m, lifted %.2f m)" % [zone, REACT_TIME, hop_move, hop_peak])
			_check(bird_peak > 0.40, "%s flock is airborne after %.2f s (lifted %.2f m)" % [zone, REACT_TIME, bird_peak])
			print("QA680_REACT zone=%s near_hare=%.2f near_flock=%.2f hare_react=%s flock_react=%s hop_move=%.2f hop_lift=%.2f bird_lift=%.2f" % [zone, near_hare, near_flock, str(life.hare_reacting()), str(life.flock_reacting()), hop_move, hop_peak, bird_peak])
			var waited := 0.0
			while life.is_reacting() and waited < 6.0:
				await _seconds(0.1)
				waited += 0.1
			await _seconds(0.1)
			var landed_far := 0.0
			var landed_near := INF
			var over_leave := 0
			var away_from_child := 0
			for i in hares:
				var d_home := _flat(life.get_hare_pos(i), life.get_hare_home(i))
				landed_far = maxf(landed_far, d_home)
				landed_near = minf(landed_near, d_home)
				if d_home > max_leave + 0.02:
					over_leave += 1
				if _flat(life.get_hare_pos(i), explorer.position) > _flat(life.get_hare_home(i), explorer.position):
					away_from_child += 1
			var back := 0.0
			for i in birds:
				back = maxf(back, _flat(life.get_bird_pos(i), life.get_bird_home(i)))
			_check(not life.is_reacting(), "%s burst ends after %.1f s" % [zone, waited])
			_check(landed_far > 0.40 and landed_far < max_leave + 0.02 and over_leave == 0, "%s hares hopped %.2f m away (min %.2f, max leave %.2f m, over %d)" % [zone, landed_far, landed_near, max_leave, over_leave])
			_check(away_from_child == hares, "%s every hare lands farther from the child than it started (%d/%d)" % [zone, away_from_child, hares])
			_check(back < 0.03, "%s flock settles back on its perch (worst %.3f m)" % [zone, back])
			print("QA680_SETTLE zone=%s waited=%.1f hare_moved_max=%.2f hare_moved_min=%.2f over_leave=%d away=%d bird_back=%.3f" % [zone, waited, landed_far, landed_near, over_leave, away_from_child, back])
			# Still inside the radius: stays calm.
			var still_hare: Array[Vector3] = []
			var still_bird: Array[Vector3] = []
			for i in hares:
				still_hare.append(life.get_hare_pos(i))
			for i in birds:
				still_bird.append(life.get_bird_pos(i))
			await _seconds(1.2)
			var calm_move := 0.0
			for i in hares:
				calm_move = maxf(calm_move, _flat(life.get_hare_pos(i), still_hare[i]))
			for i in birds:
				calm_move = maxf(calm_move, _flat(life.get_bird_pos(i), still_bird[i]))
			_check(not life.is_reacting() and calm_move < 0.01, "%s stays calm while the child stands inside the radius (moved %.4f m after 1.2 s)" % [zone, calm_move])
			# Back off, return: fires again.
			_stand(arrival, yaw_arrival, 0.0, -0.02)
			await _seconds(0.6)
			_check(not life.is_reacting(), "%s is calm at the arrival spot again" % zone)
			_stand(near_at, yaw_walk, WALK_PITCH, WALK_PITCH)
			await _seconds(REACT_TIME)
			_check(life.is_reacting(), "%s fires again after the child left and returned" % zone)
			waited = 0.0
			while life.is_reacting() and waited < 6.0:
				await _seconds(0.1)
				waited += 0.1
			await _seconds(0.2)
			# Reduced motion holds everything still, even inside the radius.
			_stand(arrival, yaw_arrival, 0.0, -0.02)
			await _seconds(0.5)
			explorer.reduced_motion = true
			await _frames(3)
			var held_hare: Array[Vector3] = []
			var held_bird: Array[Vector3] = []
			for i in hares:
				held_hare.append(life.get_hare_pos(i))
			for i in birds:
				held_bird.append(life.get_bird_pos(i))
			_stand(near_at, yaw_walk, WALK_PITCH, WALK_PITCH)
			await _seconds(0.8)
			var held_move := 0.0
			for i in hares:
				held_move = maxf(held_move, _flat(life.get_hare_pos(i), held_hare[i]))
			for i in birds:
				held_move = maxf(held_move, _flat(life.get_bird_pos(i), held_bird[i]))
			_check(not life.is_reacting() and held_move < 0.005, "%s reduced motion holds hares and flock still inside the radius (moved %.4f m)" % [zone, held_move])
			explorer.reduced_motion = false
			_stand(arrival, yaw_arrival, 0.0, -0.02)
			await _seconds(0.6)

		# --- stills (far + near, both views); the snap waits 6 post-draw frames,
		# so NEAR_TIME lands the picture in the middle of the burst.
		_stand(arrival, yaw_arrival, 0.0, -0.02)
		await _seconds(1.0)
		explorer.camera.make_current()
		_hud_on()
		await _frames(26)
		_log_still(zone, "far-arrival", explorer.position, present)
		await _snap("%s-far-arrival" % zone)
		total_stills += 1
		_stand(walk_at, yaw_walk, WALK_PITCH, WALK_PITCH)
		await _seconds(1.0)
		explorer.camera.make_current()
		_hud_on()
		await _frames(26)
		_log_still(zone, "far-walk", explorer.position, present)
		await _snap("%s-far-walk" % zone)
		total_stills += 1
		_stand(arrival, yaw_arrival, 0.0, -0.02)
		await _rear_wait(present, life)
		_stand(near_at, yaw_arrival, 0.0, -0.02)
		await _seconds(NEAR_TIME)
		explorer.camera.make_current()
		_hud_on()
		_log_still(zone, "near-arrival", explorer.position, present)
		await _snap("%s-near-arrival" % zone)
		total_stills += 1
		_stand(arrival, yaw_arrival, 0.0, -0.02)
		await _rear_wait(present, life)
		_stand(near_at, yaw_walk, WALK_PITCH, WALK_PITCH)
		await _seconds(NEAR_TIME)
		explorer.camera.make_current()
		_hud_on()
		_log_still(zone, "near-walk", explorer.position, present)
		await _snap("%s-near-walk" % zone)
		total_stills += 1
		_stand(arrival, yaw_arrival, 0.0, -0.02)
		await _rear_wait(present, life)
		if present and life != null:
			# Script cost of the per-frame tick: far (early return) and near (idle sway).
			var far_cost := await _tick_cost(life, 360)
			_stand(near_at, yaw_walk, WALK_PITCH, WALK_PITCH)
			await _seconds(0.25)
			var near_cost := await _tick_cost(life, 360)
			_stand(arrival, yaw_arrival, 0.0, -0.02)
			await _seconds(0.3)
			print("QA680_TICK zone=%s calls=360 far_mean_us=%.2f far_worst_us=%d near_mean_us=%.2f near_worst_us=%d" % [zone, far_cost[0], int(far_cost[1]), near_cost[0], int(near_cost[1])])

		# --- frame time on the arrival stand and the walking stand -----------
		for view in [["arrival", arrival, yaw_arrival, 0.0, -0.02], ["walk", walk_at, yaw_walk, WALK_PITCH, WALK_PITCH]]:
			var label: String = view[0]
			var at: Vector3 = view[1]
			_stand(at, float(view[2]), float(view[3]), float(view[4]))
			explorer.camera.make_current()
			_hud_on()
			if not present:
				await _seconds(1.0)
				await _frames(30)
				await _sample(zone, label, "absent", -1)
			else:
				for pair in PERF_SAMPLES:
					life.enabled = true
					life.visible = true
					await _seconds(0.8)
					await _frames(30)
					await _sample(zone, label, "on", pair)
					life.enabled = false
					life.visible = false
					await _seconds(0.4)
					await _frames(30)
					await _sample(zone, label, "off", pair)
					life.enabled = true
					life.visible = true
		_stand(arrival, yaw_arrival, 0.0, -0.02)
		await _seconds(0.4)
	print("QA680_DONE zones=%s stills=%d" % [str(ZONES), total_stills])
	_complete()


func _rear_wait(present: bool, life: Node) -> void:
	if present and life != null:
		var guard := 0
		while life.is_reacting() and guard < 80:
			await _seconds(0.1)
			guard += 1
	await _seconds(0.8)


## Times 360 direct calls to `life.tick` with the real delta of one frame.
func _tick_cost(life: Node, calls: int) -> Array:
	var delta := 1.0 / 60.0
	var total := 0
	var worst := 0
	for i in calls:
		var start := Time.get_ticks_usec()
		life.tick(delta, explorer)
		var used := int(Time.get_ticks_usec() - start)
		total += used
		worst = maxi(worst, used)
	return [float(total) / float(calls), worst]


func _log_still(zone: String, view: String, child: Vector3, present: bool) -> void:
	var life: Node = game.island.get_node_or_null("AmbientLife")
	var hop_peak := 0.0
	var move_peak := 0.0
	var bird_lift := 0.0
	var reacting := false
	if present and life != null:
		reacting = life.is_reacting()
		for i in life.hare_count():
			var p: Vector3 = life.get_hare_pos(i)
			hop_peak = maxf(hop_peak, p.y - life.get_hare_home(i).y)
			move_peak = maxf(move_peak, _flat(p, life.get_hare_home(i)))
		for i in life.bird_count():
			bird_lift = maxf(bird_lift, life.get_bird_pos(i).y - life.get_bird_home(i).y)
	print("QA680_STILL zone=%s view=%s child=(%.2f, %.2f, %.2f) life=%d reacting=%s hare_move=%.2f hare_lift=%.2f bird_lift=%.2f" % [
		zone, view, child.x, child.y, child.z, 1 if present else 0, str(reacting), move_peak, hop_peak, bird_lift])


func _sample(zone: String, view: String, state: String, pair: int) -> void:
	var frames: Array[float] = []
	var draws: Array[float] = []
	var prims: Array[float] = []
	var last := Time.get_ticks_usec()
	for i in PERF_FRAMES:
		await process_frame
		var now := Time.get_ticks_usec()
		frames.append(float(now - last) / 1000000.0)
		last = now
		draws.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		prims.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	var sorted := frames.duplicate()
	sorted.sort()
	var total := 0.0
	for v: float in frames:
		total += v
	var mean := total / float(frames.size())
	var dmean := 0.0
	var pmean := 0.0
	for i in draws.size():
		dmean += draws[i]
		pmean += prims[i]
	dmean /= float(draws.size())
	pmean /= float(prims.size())
	print("QA680_PERF zone=%s view=%s life=%s pair=%d frames=%d ms_mean=%.2f ms_p50=%.2f ms_p95=%.2f ms_max=%.2f draws=%.0f prims=%.0f" % [
		zone, view, state, pair, frames.size(), mean * 1000.0,
		float(sorted[sorted.size() / 2]) * 1000.0,
		float(sorted[int(round(0.95 * float(sorted.size() - 1)))]) * 1000.0,
		float(sorted[sorted.size() - 1]) * 1000.0, dmean, pmean])
