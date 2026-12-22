extends "res://tools/qa/qa_base.gd"

## Piece 441: the big look pass, phase 1 — clutter cuts in Meadow, Words and Falls.
##
## The look review (piece 436) found the zones feel small because almost everything
## piles onto the arrival corridor. This probe sets the bar the cuts must hold:
##
## Meadow: one arrival gate (the Sun Gate; the old welcome arch is retired), the
##   Star Tree kept, 3 stalls (was 4), no worked-earth lane discs (was 25),
##   hanging trim cut (strips 54 -> 6, lanterns 17 -> 4, fruit 16 -> 0), route
##   pickups stay at 40 (the 40 -> 24 cut broke first_sixty's 5 s gap rule), the
##   one crouch-only pickup and its cover kept, the
##   arrival axis clear, a clear sightline to the Star Tree.
## Words: the stage and theatre arch as the single hero (no entry gate, no dark
##   frame boulders, stones or canopy), bunting one span of about 24 flags on two
##   poles (was 68 flags on 6 poles), straw clumps halved (519 -> 263), the trail
##   pebbles halved (175 -> 88) and trail straw halved (418 -> 222), the 11 stops
##   kept and spaced, a clear sightline to the stage.
## Falls: the cascade stays on the wheel centre line behind it (a 5 m pull-back
##   put its low west pool 0.003 m from a walked trail, so it was reverted),
##   7 spray plumes (was 16), dress 514 -> 259 pieces,
##   the box WindPerch rebuilt as a dressed stone tower with the same top,
##   arrival axis clear, a clear sightline to the wheel.
##
## Run: qa.ps1 -Scenario tools/qa/qa_441_look_cuts.gd
## Headless: "$ENGINE" --headless --audio-driver Dummy --path godot --script res://tools/qa/qa_441_look_cuts.gd

## Limits. Counts are exact where the owner defines them and ranges where the
## dressing filter can skip a spot.
const MEADOW_STALLS := 3
const MEADOW_PROPS := 8
const MEADOW_PICKUPS := 40
const MEADOW_HANG_LANTERNS_MAX := 4
const MEADOW_HANG_STRIPS_MAX := 6
const WORDS_POLES := 2
const WORDS_FLAGS_MIN := 20
const WORDS_FLAGS_MAX := 28
const WORDS_ROPES_MAX := 30
const WORDS_STRAW_MAX := 280
const WORDS_TRAIL_PEBBLES_MIN := 60
const WORDS_TRAIL_PEBBLES_MAX := 100
const WORDS_TRAIL_STRAW_MAX := 240
const WORDS_PIECES_MAX := 900
const WORDS_STOPS := 11
const WORDS_STOP_MIN_GAP := 8.0
const FALLS_CASCADE_Z_MIN := 11.5
const FALLS_CASCADE_Z_MAX := 11.7
const FALLS_CASCADE_X := 0.0
const FALLS_WHEEL_Z := 14.0
const FALLS_PLUMES_MIN := 6
const FALLS_PLUMES_MAX := 8
const FALLS_DRESS_MIN := 200
const FALLS_DRESS_MAX := 290
const PERCH_HEIGHT_MIN := 6.3
const PERCH_MESH_MIN := 10
const AXIS_CLEAR_MIN := 10.0


func _scenario() -> void:
	await _skip_cinematic()
	await _wait_control()
	_ensure_playing()
	await _meadow_checks()
	await _words_checks()
	await _falls_checks()
	_complete()


func _seg_dist(px: float, pz: float, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((Vector2(px, pz) - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return Vector2(px, pz).distance_to(a + ab * t)


func _zone_counter(zone: String) -> float:
	return float(game.catalog.zones[zone].get("spawn", [0, 0, 0])[2])


func _arrival_eye(island: Node3D, spawn_z: float) -> Vector3:
	return Vector3(0.0, float(island._ground_at(0.0, spawn_z)) + 1.55, spawn_z)


func _sight_line(eye: Vector3, target: Vector3) -> Dictionary:
	var space := (game.get_world_3d() as World3D).direct_space_state
	var query := PhysicsRayQueryParameters3D.create(eye, target)
	query.collide_with_areas = false
	# 541: a sight line is about what is drawn; the camera's own layer-128
	# occluders (opaque scenery guards, e.g. on the Sun Gate) are not props.
	query.collision_mask = 0xFFFFFFFF ^ (1 << 7)
	return space.intersect_ray(query)


func _hit_under(hit: Dictionary, root: Node) -> bool:
	if hit.is_empty() or root == null:
		return false
	var node: Node = hit.collider as Node
	var depth := 0
	while node != null and depth < 6:
		if node == root:
			return true
		node = node.get_parent()
		depth += 1
	return false


func _mm_count(root: Node, name_text: String) -> int:
	if root == null:
		return 0
	var node: Node = root.find_child(name_text, true, false)
	if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
		return (node as MultiMeshInstance3D).multimesh.instance_count
	return 0


func _mm_pieces(root: Node, prefix: String) -> int:
	if root == null:
		return 0
	var total := 0
	for child in root.get_children():
		var batch := child as MultiMeshInstance3D
		if batch == null or batch.multimesh == null:
			continue
		if String(batch.name).begins_with(prefix):
			total += batch.multimesh.instance_count
	return total


func _axis_min(zone: String) -> float:
	var spawn := AdventureContent.vec(game.catalog.zones[zone].get("spawn", [0, 0, 0]))
	var lm: Dictionary = game.catalog.zones[zone].get("landmark", {})
	var axis_end := Vector2(0.0, 14.0)
	if lm.has("at"):
		axis_end = Vector2(float(lm.at[0]), float(lm.at[2]))
	var axis_a := Vector2(spawn.x, spawn.z)
	var best := 1.0e9
	var best_id := ""
	for spec: Dictionary in game.catalog.zones[zone].get("stations", []) + game.catalog.zones[zone].get("puzzles", []) + game.catalog.zones[zone].get("friends", []):
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		var d := _seg_dist(at.x, at.z, axis_a, axis_end)
		if d < best:
			best = d
			best_id = str(spec.get("id", "?"))
	return best


func _meadow_checks() -> void:
	if not await _go("meadow"):
		_check(false, "441 the probe reaches Meadow")
		return
	await _seconds(0.6)
	var island = game.island
	var world = game.world
	print("QA441 meadow world=%s" % str(world.name))
	_check(world.find_child("MeadowWelcomeArch", true, false) == null,
		"441 the Meadow keeps one arrival gate: the old welcome arch is retired")
	_check(world.find_child("MeadowSunGate", true, false) != null and world.find_child("star_tree_alpha8", true, false) != null,
		"441 the Meadow keeps the Sun Gate and the Star Tree")
	var stalls := game.get_tree().get_nodes_in_group("village_stall").size()
	var props := game.get_tree().get_nodes_in_group("village_prop").size()
	print("QA441 meadow stalls=%d props=%d" % [stalls, props])
	_check(stalls == MEADOW_STALLS, "441 the Meadow village is %d stalls (got %d)" % [MEADOW_STALLS, stalls])
	_check(props == MEADOW_PROPS, "441 the Meadow village keeps %d props (got %d)" % [MEADOW_PROPS, props])
	var lane_discs := 0
	for n in game.get_tree().get_nodes_in_group("market_read"):
		var mi := n as MeshInstance3D
		if mi != null and mi.mesh is CylinderMesh and absf((mi.mesh as CylinderMesh).height - 0.035) < 0.002:
			lane_discs += 1
	print("QA441 meadow lane_discs=%d" % lane_discs)
	_check(lane_discs == 0, "441 the 25 market lane discs are gone (got %d)" % lane_discs)
	var lanterns := _mm_count(world, "MarketHangingLanterns")
	var strips := _mm_count(world, "MarketHangingStrips")
	var fruit := _mm_count(world, "MarketHangingFruit")
	print("QA441 meadow hang lanterns=%d strips=%d fruit=%d" % [lanterns, strips, fruit])
	_check(lanterns > 0 and lanterns <= MEADOW_HANG_LANTERNS_MAX, "441 the market hanging lanterns are cut to at most %d (got %d, was 17)" % [MEADOW_HANG_LANTERNS_MAX, lanterns])
	_check(strips <= MEADOW_HANG_STRIPS_MAX, "441 the market hanging strips are cut to at most %d (got %d, was 54)" % [MEADOW_HANG_STRIPS_MAX, strips])
	_check(fruit == 0, "441 the market fruit bunches are gone (got %d, was 16)" % fruit)
	var fun = island.get("fun_pass")
	var count: int = 0 if fun == null else int(fun.pickups.size())
	var crouch := 0
	if fun != null:
		for p in fun.pickups:
			if bool(p.get("crouch_only", false)):
				crouch += 1
	var covers: int = 0 if fun == null else int(fun.covers.size())
	print("QA441 meadow pickups=%d crouch=%d covers=%d" % [count, crouch, covers])
	_check(count == MEADOW_PICKUPS, "441 the Meadow keeps its 40 pickups so first_sixty's 5 s gap holds (got %d)" % count)
	_check(crouch == 1 and covers == 1, "441 the Meadow keeps its one crouch-only pickup and its low cover (crouch %d, covers %d)" % [crouch, covers])
	var axis_min := _axis_min("meadow")
	print("QA441 meadow axis_min=%.1f" % axis_min)
	_check(axis_min >= AXIS_CLEAR_MIN, "441 no Meadow stop or friend sits on the arrival axis (nearest %.1f m, needs %.0f)" % [axis_min, AXIS_CLEAR_MIN])
	var tree: Node3D = world.find_child("star_tree_alpha8", true, false) as Node3D
	var eye := _arrival_eye(island, _zone_counter("meadow"))
	var target := Vector3(0.0, 2.0, 14.0)
	if tree != null:
		target = tree.global_position + Vector3(0.0, 2.2, 0.0)
	var hit := _sight_line(eye, target)
	var on_tree := _hit_under(hit, tree)
	print("QA441 meadow sight hit=%s on_tree=%s" % ["none" if hit.is_empty() else str((hit.collider as Node).name), str(on_tree)])
	_check(on_tree, "441 the arrival eye sees the Star Tree with no other prop in the way")


func _words_checks() -> void:
	if not await _go("words"):
		_check(false, "441 the probe reaches Words")
		return
	var hour = game.catalog.zones["words"].get("hour_start", "")
	if hour != "":
		game.progress.story["hour"] = hour
	await _seconds(1.2)
	var island = game.island
	var dress = island.get("words_dress")
	for nm in ["WordsGate", "WordsFrameCanopy", "WordsFrameBoulders", "WordsFrameStones"]:
		_check(island.find_child(nm, true, false) == null, "441 the Words entry gate and dark frame are gone (%s)" % nm)
	var arch: Node = island.find_child("WordsStoryArch", true, false)
	var arch_meshes := 0 if arch == null else arch.find_children("*", "MeshInstance3D", true, false).size()
	_check(arch != null and arch_meshes <= 1, "441 the Words theatre arch stands as the single hero (%d mesh nodes)" % arch_meshes)
	var poles := _mm_count(dress, "WordsBuntingPoles")
	var knobs := _mm_count(dress, "WordsBuntingKnobs")
	var flags := _mm_count(dress, "WordsBuntingFlags")
	var ropes := _mm_count(dress, "WordsBuntingRopes")
	print("QA441 words bunting poles=%d knobs=%d flags=%d ropes=%d" % [poles, knobs, flags, ropes])
	_check(poles == WORDS_POLES and knobs == WORDS_POLES, "441 the bunting stands on %d poles (got %d poles, %d knobs; was 6)" % [WORDS_POLES, poles, knobs])
	_check(flags >= WORDS_FLAGS_MIN and flags <= WORDS_FLAGS_MAX, "441 the bunting is one span of about 24 flags (got %d, was 68)" % flags)
	_check(ropes > 0 and ropes <= WORDS_ROPES_MAX, "441 the bunting cord is one span (got %d ropes, was 75)" % ropes)
	var straw := _mm_count(dress, "WordsDressGrass")
	var pebbles := _mm_count(dress, "WordsTrailPebbles")
	var trail_straw := _mm_count(dress, "WordsTrailStraw")
	var pieces := _mm_pieces(dress, "Words")
	print("QA441 words dress straw=%d trail_pebbles=%d trail_straw=%d pieces=%d" % [straw, pebbles, trail_straw, pieces])
	_check(pieces > 0 and pieces <= WORDS_PIECES_MAX, "441 the Words glade dress is cut from 1,472 pieces to at most %d (got %d)" % [WORDS_PIECES_MAX, pieces])
	_check(straw > 0 and straw <= WORDS_STRAW_MAX, "441 the Words straw clumps are halved (got %d, was 519)" % straw)
	_check(pebbles >= WORDS_TRAIL_PEBBLES_MIN and pebbles <= WORDS_TRAIL_PEBBLES_MAX, "441 the Words trail pebbles are halved (got %d, was 175)" % pebbles)
	_check(trail_straw > 0 and trail_straw <= WORDS_TRAIL_STRAW_MAX, "441 the Words trail straw is halved (got %d, was 418)" % trail_straw)
	var def: Dictionary = island.definition
	var stops: Array[Vector2] = []
	for spec: Dictionary in def.get("stations", []) + def.get("puzzles", []):
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		stops.append(Vector2(at.x, at.z))
	var min_gap := 1.0e9
	for i in stops.size():
		for j in range(i + 1, stops.size()):
			min_gap = minf(min_gap, stops[i].distance_to(stops[j]))
	print("QA441 words stops=%d min_gap=%.1f" % [stops.size(), min_gap])
	_check(stops.size() == WORDS_STOPS, "441 the Words keeps its %d stops (got %d)" % [WORDS_STOPS, stops.size()])
	_check(min_gap >= WORDS_STOP_MIN_GAP, "441 the Words stops are spaced at least %.0f m apart (got %.1f)" % [WORDS_STOP_MIN_GAP, min_gap])
	var axis_min := _axis_min("words")
	print("QA441 words axis_min=%.1f" % axis_min)
	_check(axis_min >= AXIS_CLEAR_MIN, "441 no Words stop or friend sits on the arrival axis (nearest %.1f m, needs %.0f)" % [axis_min, AXIS_CLEAR_MIN])
	var lm: Node3D = island.get("landmark") as Node3D
	var eye := _arrival_eye(island, _zone_counter("words"))
	var target := Vector3(0.0, 2.0, 14.0)
	var target_node: Node3D = island.get("landmark_target") as Node3D
	if target_node != null:
		target = target_node.global_position
	elif lm != null:
		target = lm.global_position + Vector3(0.0, 2.4, 0.0)
	var hit := _sight_line(eye, target)
	var on_lm := _hit_under(hit, lm)
	print("QA441 words sight hit=%s on_landmark=%s" % ["none" if hit.is_empty() else str((hit.collider as Node).name), str(on_lm)])
	_check(on_lm, "441 the arrival eye sees the Words stage with no other prop in the way")


func _falls_checks() -> void:
	if not await _go("falls"):
		_check(false, "441 the probe reaches Falls")
		return
	var hour = game.catalog.zones["falls"].get("hour_start", "")
	if hour != "":
		game.progress.story["hour"] = hour
	await _seconds(1.2)
	var island = game.island
	var cascade: Node3D = island.find_child("FallsTwinCascade", true, false) as Node3D
	var lm: Node3D = island.get("landmark") as Node3D
	var cascade_z := -1.0 if cascade == null else cascade.global_position.z
	var wheel_z := -1.0 if lm == null else lm.global_position.z
	var cascade_x := -1.0 if cascade == null else cascade.global_position.x
	print("QA441 falls cascade_x=%.2f cascade_z=%.2f wheel_z=%.2f" % [cascade_x, cascade_z, wheel_z])
	# A 5 m pull-back of the cascade was measured and reverted (441 record): its west
	# pool sat 0.003 m from the wheel to falls-sub trail. The composed scene holds
	# only on the wheel's own centre line, where the low water stays behind the wheel.
	_check(cascade != null and absf(cascade_x - FALLS_CASCADE_X) < 0.05 and cascade_z >= FALLS_CASCADE_Z_MIN and cascade_z <= FALLS_CASCADE_Z_MAX,
		"441 the cascade stays on the wheel centre line behind it (cascade x %.2f, z %.2f)" % [cascade_x, cascade_z])
	_check(lm != null and absf(wheel_z - FALLS_WHEEL_Z) < 0.5, "441 the counting wheel stays at its landmark spot (z %.2f)" % wheel_z)
	var plumes := _mm_count(island, "FallsSprayPlumes")
	print("QA441 falls plumes=%d" % plumes)
	_check(plumes >= FALLS_PLUMES_MIN and plumes <= FALLS_PLUMES_MAX, "441 the Falls carries %d-%d spray plumes (got %d, was 16)" % [FALLS_PLUMES_MIN, FALLS_PLUMES_MAX, plumes])
	var dress = island.get("falls_dress")
	var pieces := _mm_pieces(dress, "Falls")
	print("QA441 falls dress pieces=%d" % pieces)
	_check(pieces >= FALLS_DRESS_MIN and pieces <= FALLS_DRESS_MAX, "441 the Falls dress is cut to about 250 pieces (got %d, was 514)" % pieces)
	var perch: Node3D = island.get("wind_perch") as Node3D
	var perch_top := -1.0
	if perch != null and perch.has_meta("top"):
		# The perch base is its own global y (the ground it was built on); a fresh
		# ground ray now lands on the tower cap, not on the ground beside it.
		perch_top = float(perch.get_meta("top")) - float(perch.global_position.y)
	var perch_meshes := 0 if perch == null else perch.find_children("*", "MeshInstance3D", true, false).size()
	print("QA441 falls perch_top=%.2f perch_meshes=%d" % [perch_top, perch_meshes])
	_check(perch != null and perch_top >= PERCH_HEIGHT_MIN, "441 the WindPerch keeps its high top (%.2f m over the ground)" % perch_top)
	_check(perch_meshes >= PERCH_MESH_MIN, "441 the box WindPerch is rebuilt as a dressed tower (got %d meshes, was 4)" % perch_meshes)
	var axis_min := _axis_min("falls")
	print("QA441 falls axis_min=%.1f" % axis_min)
	_check(axis_min >= AXIS_CLEAR_MIN, "441 no Falls stop or friend sits on the arrival axis (nearest %.1f m, needs %.0f)" % [axis_min, AXIS_CLEAR_MIN])
	var eye := _arrival_eye(island, _zone_counter("falls"))
	var target := Vector3(0.0, 2.0, 14.0)
	var target_node: Node3D = island.get("landmark_target") as Node3D
	if target_node != null:
		target = target_node.global_position
	elif lm != null:
		target = lm.global_position + Vector3(0.0, 2.4, 0.0)
	var hit := _sight_line(eye, target)
	var on_lm := _hit_under(hit, lm)
	print("QA441 falls sight hit=%s on_landmark=%s" % ["none" if hit.is_empty() else str((hit.collider as Node).name), str(on_lm)])
	_check(on_lm, "441 the arrival eye sees the counting wheel with no other prop in the way")
