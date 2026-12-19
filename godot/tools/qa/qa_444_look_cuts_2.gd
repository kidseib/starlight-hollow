extends "res://tools/qa/qa_base.gd"

## Piece 444: the big look pass, phase 2 — clutter cuts in Grove and Peaks, plus
## the three arrival friends moved off the entry axis.
##
## Grove: the old grove-storybook.glb model is retired and the interactive
##   landmark (spoken wonder, ray target, reading light, motes, star-wick curl)
##   stands on the GroveStorybookShrine at (-5, 1) with only the low dais
##   collider; the 18 GroveEdges kerb box stones are gone; ClearingTufts
##   420 -> 150; the guardian and the gold keyhole hoop move 2.5 / 2.8 m off the
##   arrival axis; Friend0 moves from (-10, 28) to (-16, 28).
## Peaks: the PeaksSummitCrown at (0, 14) is retired so the spire is the one
##   summit hero; PeaksStarCrystals 16 -> 8 clusters; PeaksDress 605 -> about
##   282 pieces (six families kept); the Snow Puff hearth (CharacterBeat) moves
##   a further 3 m off the lane; Friend0 moves from (-10, 30) to (-16, 29.5).
## Falls: Friend0 moves from (-12, 30) to (-18, 30).
##
## The entry axis is the straight line from the zone spawn to its entry arch /
## board stand at (0, 18) (Grove's Sun Arch, the Peaks and Falls entry lanes).
##
## Run headless: "$ENGINE" --headless --audio-driver Dummy --path godot --script res://tools/qa/qa_444_look_cuts_2.gd

## Limits. Counts are exact where the owner defines them and ranges where a
## skip rule can drop a spot.
const GROVE_TUFTS_MIN := 140
const GROVE_TUFTS_MAX := 160
const GROVE_TUFTS_WANT := 150
const GROVE_GUARDIAN_AXIS_MIN := 4.8
const GROVE_KEYHOLE_AXIS_MIN := 2.5
const KEYHOLE_X := -2.8
const PEKS_CRYSTALS := 8
const PEKS_CRYSTALS_MIN := 6
const PEKS_CRYSTALS_MAX := 8
const PEKS_DRESS_MIN := 260
const PEKS_DRESS_MAX := 300
const PEKS_DRESS_FAMILIES := 6
const PEKS_HEARTH_OFFSET_MIN := 16.2
const FRIEND_AXIS_MIN := 15.0
const WICK_SHRINE_MAX := 4.0


func _scenario() -> void:
	await _skip_cinematic()
	await _wait_control()
	_ensure_playing()
	await _grove_checks()
	await _peaks_checks()
	await _falls_checks()
	_complete()


func _seg_dist(px: float, pz: float, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((Vector2(px, pz) - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return Vector2(px, pz).distance_to(a + ab * t)


## Distance from a point to the straight entry axis: zone spawn -> (0, 18).
func _entry_axis(zone: String, px: float, pz: float) -> float:
	var spawn := AdventureContent.vec(game.catalog.zones[zone].get("spawn", [0, 0, 0]))
	return _seg_dist(px, pz, Vector2(spawn.x, spawn.z), Vector2(0.0, 18.0))


func _friend0(zone: String) -> Vector3:
	for spec: Dictionary in game.catalog.zones[zone].get("friends", []):
		if str(spec.get("id", "")) == "Friend0":
			return AdventureContent.vec(spec.get("at", [0, 0, 0]))
	return Vector3(9999, 0, 9999)


func _friend0_node(zone: String) -> Vector3:
	var fmap = game.island.get("friends_by_id")
	if fmap != null and fmap is Dictionary:
		var node = fmap.get("Friend0")
		if node != null and is_instance_valid(node):
			return (node as Node3D).global_position
	return Vector3(9999, 0, 9999)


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


func _grove_checks() -> void:
	if not await _go("grove"):
		_check(false, "444 the probe reaches Grove")
		return
	await _seconds(0.8)
	var island = game.island
	var lm: Node3D = island.get("landmark") as Node3D
	var shrine: Node3D = island.find_child("GroveStorybookShrine", true, false) as Node3D
	var old_book: Node = island.find_child("GroveStorybook", true, false)
	print("QA444 grove old_book=%s shrine=%s landmark=%s" % [str(old_book != null), str(shrine != null), str(lm != null)])
	_check(old_book == null, "444 the old grove-storybook.glb model is retired (GroveStorybook gone)")
	_check(shrine != null and shrine.find_children("*", "MeshInstance3D", true, false).size() == 1,
		"444 the GroveStorybookShrine stays as the one storybook on the glade")
	var lm_gap := 9999.0
	if lm != null and shrine != null:
		lm_gap = Vector2(lm.global_position.x - shrine.global_position.x, lm.global_position.z - shrine.global_position.z).length()
	print("QA444 grove landmark_shrine_gap=%.2f" % lm_gap)
	_check(lm_gap <= 0.05, "444 the Grove landmark interaction stands on the shrine (gap %.2f m)" % lm_gap)
	var target_ok: bool = island.get("landmark_target") is ZapTarget and not (island.get("wonder_line") as Array).is_empty()
	_check(target_ok, "444 the Grove landmark keeps its ray target and spoken wonder")
	# Only the landmark's own solids count; the ZapTarget is its own shape.
	var bodies: Array = [] if lm == null else lm.find_children("*", "StaticBody3D", true, false)
	var shapes: Array = []
	if lm != null:
		for sh in lm.find_children("*", "CollisionShape3D", true, false):
			var anc := (sh as Node).get_parent()
			var under_target: bool = false
			while anc != null and anc != lm:
				if anc is ZapTarget:
					under_target = true
					break
				anc = anc.get_parent()
			if not under_target:
				shapes.append(sh)
	var own_bodies := 0
	for body in bodies:
		if body is ZapTarget:
			continue
		var anc2 := (body as Node).get_parent()
		var under_target2: bool = false
		while anc2 != null and anc2 != lm:
			if anc2 is ZapTarget:
				under_target2 = true
				break
			anc2 = anc2.get_parent()
		if not under_target2:
			own_bodies += 1
	var low_only: bool = own_bodies >= 1 and shapes.size() >= 1
	for sh in shapes:
		var cs := sh as CollisionShape3D
		var cyl := cs.shape as CylinderShape3D if cs != null else null
		if cyl == null or cyl.radius > 2.05 or cyl.height > 0.40:
			low_only = false
	print("QA444 grove landmark own_bodies=%d own_shapes=%d total_shapes=%d low_only=%s" % [own_bodies, shapes.size(), bodies.size(), str(low_only)])
	_check(low_only, "444 the Grove landmark collider is the low dais only (no tall invisible book box)")
	var wick = game.star_lantern.get("wick_root") if game.get("star_lantern") != null else null
	var wick_gap := 9999.0
	if wick != null and is_instance_valid(wick) and shrine != null:
		var wp: Vector3 = (wick as Node3D).global_position
		wick_gap = Vector2(wp.x - shrine.global_position.x, wp.z - shrine.global_position.z).length()
		var near := Vector2(game.explorer.global_position.x - wp.x, game.explorer.global_position.z - wp.z).length()
		print("QA444 grove wick=(%.2f,%.2f,%.2f) shrine_gap=%.2f explorer_gap=%.2f" % [wp.x, wp.y, wp.z, wick_gap, near])
	_check(wick != null and is_instance_valid(wick) and wick_gap <= WICK_SHRINE_MAX,
		"444 the star-wick gold curl waits at the storybook shrine (%.2f m from the shrine, was 17.8 m away)" % wick_gap)
	var edges: Node = island.find_child("GroveEdges", true, false)
	print("QA444 grove edges=%s" % str(edges != null))
	_check(edges == null, "444 the 18 GroveEdges kerb box stones are deleted")
	var tufts := _mm_count(island, "ClearingTufts")
	print("QA444 grove tufts=%d" % tufts)
	_check(tufts >= GROVE_TUFTS_MIN and tufts <= GROVE_TUFTS_MAX,
		"444 the Grove clearing tufts are cut from 420 to about %d (got %d)" % [GROVE_TUFTS_WANT, tufts])
	var story = island.get("grove_story")
	if story == null:
		for ch in island.get_children():
			if ch.get_script() != null and String(ch.get_script().resource_path).ends_with("grove_story.gd"):
				story = ch
				break
	var g: Node3D = story.get("guardian") as Node3D if story != null else null
	var g_axis := 9999.0
	var gx := 9999.0
	if g != null:
		gx = g.global_position.x
		g_axis = _entry_axis("grove", gx, g.global_position.z)
	print("QA444 grove guardian x=%.2f axis=%.2f" % [gx, g_axis])
	_check(g != null and g_axis >= GROVE_GUARDIAN_AXIS_MIN and gx <= -5.0,
		"444 the Grove guardian stands 2.5 m further off the arrival axis (x %.2f, axis %.2f m, was x -2.70 / axis 2.70)" % [gx, g_axis])
	var answer = island.get("meadow_answer")
	var k_axis := 0.0
	var kx := 9999.0
	var k_spawn := 9999.0
	var k_ok: bool = answer != null and is_instance_valid(answer) and answer.has_method("is_reached")
	if k_ok:
		var spot: Vector3 = answer.point()
		kx = spot.x
		k_axis = _entry_axis("grove", spot.x, spot.z)
		var spawn_at := AdventureContent.vec(game.catalog.zones["grove"].get("spawn", [0, 0, 0]))
		k_spawn = Vector2(spot.x - spawn_at.x, spot.z - spawn_at.z).length()
	print("QA444 grove keyhole x=%.2f axis=%.2f spawn=%.2f" % [kx, k_axis, k_spawn])
	_check(k_ok and k_axis >= GROVE_KEYHOLE_AXIS_MIN and absf(kx - KEYHOLE_X) <= 0.05,
		"444 the gold keyhole hoop moves 2.8 m off the arrival axis (x %.2f, axis %.2f m, was x 0.00 / axis 0.00)" % [kx, k_axis])
	_check(k_ok and k_spawn < 10.0, "444 the keyhole hoop still waits where the child lands (%.1f m from spawn)" % k_spawn)
	var f0_def := _friend0("grove")
	var f0_axis := _entry_axis("grove", f0_def.x, f0_def.z)
	print("QA444 grove friend0 at=(%.1f,%.1f) axis=%.2f" % [f0_def.x, f0_def.z, f0_axis])
	_check(absf(f0_def.x - (-16.0)) <= 0.05 and absf(f0_def.z - 28.0) <= 0.05 and f0_axis >= FRIEND_AXIS_MIN,
		"444 the Grove Friend0 moves from (-10, 28) to (-16, 28) off the entry axis (axis %.1f m, was 10.0)" % f0_axis)


func _peaks_checks() -> void:
	if not await _go("peaks"):
		_check(false, "444 the probe reaches Peaks")
		return
	await _seconds(0.8)
	var island = game.island
	var lm: Node3D = island.get("landmark") as Node3D
	print("QA444 peaks crown=%s spire=%s" % [str(island.find_child("PeaksSummitCrown", true, false) != null), str(lm != null and lm.find_child("PeaksSpire", true, false) != null)])
	_check(island.find_child("PeaksSummitCrown", true, false) == null,
		"444 the PeaksSummitCrown at (0, 14) is retired so there is one summit hero")
	_check(lm != null and lm.find_child("PeaksSpire", true, false) != null,
		"444 the pattern spire stays as the one Peaks summit hero")
	_check(island.get("landmark_target") is ZapTarget and not (island.get("wonder_line") as Array).is_empty(),
		"444 the Peaks spire keeps its ray target and spoken wonder")
	var crystals := _mm_count(island, "PeaksStarCrystals")
	print("QA444 peaks crystals=%d" % crystals)
	_check(crystals == PEKS_CRYSTALS and crystals >= PEKS_CRYSTALS_MIN and crystals <= PEKS_CRYSTALS_MAX,
		"444 the Peaks star-crystal clusters are cut from 16 to %d (got %d)" % [PEKS_CRYSTALS, crystals])
	var dress = island.get("peaks_dress")
	var pieces := _mm_pieces(dress, "PeaksDress")
	var families := 0
	if dress != null:
		for child in dress.get_children():
			if child is MultiMeshInstance3D and (child as MultiMeshInstance3D).multimesh != null and (child as MultiMeshInstance3D).multimesh.instance_count > 0:
				families += 1
	print("QA444 peaks dress pieces=%d families=%d" % [pieces, families])
	_check(pieces >= PEKS_DRESS_MIN and pieces <= PEKS_DRESS_MAX,
		"444 the Peaks dress is cut from 605 pieces to about 282 (got %d)" % pieces)
	_check(families == PEKS_DRESS_FAMILIES, "444 the Peaks dress keeps its %d families (got %d)" % [PEKS_DRESS_FAMILIES, families])
	var f0_def := _friend0("peaks")
	var f0_axis := _entry_axis("peaks", f0_def.x, f0_def.z)
	print("QA444 peaks friend0 at=(%.1f,%.1f) axis=%.2f" % [f0_def.x, f0_def.z, f0_axis])
	_check(absf(f0_def.x - (-16.0)) <= 0.05 and absf(f0_def.z - 29.5) <= 0.05 and f0_axis >= FRIEND_AXIS_MIN,
		"444 the Peaks Friend0 moves from (-10, 30) to (-16, 29.5) off the entry axis (axis %.1f m, was 10.0)" % f0_axis)
	var beat = island.get("character_beat")
	var beat_ok: bool = beat != null and is_instance_valid(beat) and String(beat.get("zone")) == "peaks"
	var bx := 9999.0
	var b_axis := 9999.0
	var flame := false
	if beat_ok:
		bx = (beat as Node3D).global_position.x
		b_axis = _entry_axis("peaks", bx, (beat as Node3D).global_position.z)
		flame = (beat as Node).find_child("PeaksFlame", true, false) != null and (beat as Node).find_child("CharacterBeatTarget", true, false) != null
	print("QA444 peaks hearth x=%.2f axis=%.2f flame_target=%s" % [bx, b_axis, str(flame)])
	_check(beat_ok and flame, "444 the Snow Puff hearth keeps its flame and zappable target")
	_check(beat_ok and b_axis >= PEKS_HEARTH_OFFSET_MIN and bx <= -16.2,
		"444 the Peaks hearth moves at least 3 m further off the lane (x %.2f, axis %.1f m, was x -13.20 / axis 13.20)" % [bx, b_axis])


func _falls_checks() -> void:
	if not await _go("falls"):
		_check(false, "444 the probe reaches Falls")
		return
	await _seconds(0.8)
	var f0_def := _friend0("falls")
	var f0_axis := _entry_axis("falls", f0_def.x, f0_def.z)
	var node := _friend0_node("falls")
	print("QA444 falls friend0 at=(%.1f,%.1f) axis=%.2f node=(%.1f,%.1f)" % [f0_def.x, f0_def.z, f0_axis, node.x, node.z])
	_check(absf(f0_def.x - (-18.0)) <= 0.05 and absf(f0_def.z - 30.0) <= 0.05 and f0_axis >= FRIEND_AXIS_MIN,
		"444 the Falls Friend0 moves from (-12, 30) to (-18, 30) off the entry axis (axis %.1f m, was 12.0)" % f0_axis)
	_check(absf(node.x - f0_def.x) <= 0.1 and absf(node.z - f0_def.z) <= 0.1,
		"444 the Falls Friend0 node stands at the new measured spot")
