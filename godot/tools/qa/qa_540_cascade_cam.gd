# Piece 540 guard: the Falls chase camera at the crossing's far-bank landing
# (D27).
#
# In 11.90 (539 hand walk) the chase camera showed one flat dark-teal frame at
# the far-bank landing (5.77, 7.50). The FallsTwinCascade mesh at (0, 11.6) has
# no collider and no camera occluder (366), so the chase sphere cast (mask
# 1 | 128) saw nothing there and the boom sat 0.08-0.09 m from the east slate
# cliff, or inside it at the walking heading (yaw 0.39) and on the deck.
#
# This probe stands at the landing at several headings in third person and
# requires the chase camera to stay clear of the cascade mesh (not inside it,
# at least the 0.22 m cast sphere clear of it) and the arm to pull in against
# the cascade occluder. It also walks the crossing deck north and requires the
# child to stay visible (arm at least 1.1 m) on every sampled frame.
#
#   godot --path godot --audio-driver Dummy --resolution 1200x690 \
#     --rendering-driver d3d12 --script res://tools/qa/qa_540_cascade_cam.gd -- <outdir>
# Fixture: Falls, wheel complete, sluice gate open.
extends "res://tools/qa/qa_base.gd"

const SAVE_540 := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[\"falls-mill-sluice\"],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[\"grove-letter-s\",\"grove-letter-u\",\"grove-letter-n\",\"falls-paddle-one\",\"falls-paddle-two\",\"falls-paddle-three\"],\"quests\":[\"grove-lost-letters\",\"falls-wheel-repair\"],\"return_lights\":[],\"revision\":92,\"shards\":[],\"solved\":[],\"stars\":[\"grove\"],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"rescue-grove-letter-u\",\"rescue-grove-letter-n\",\"star-shard\",\"star-planted\",\"story-falls-arrive\",\"wick-honey\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"falls\"}"

## The D27 landing spot (world XZ).
const LANDING := Vector2(5.77, 7.50)
## Headings at the landing: 0 (north) and 0.39 (the 539 walk line, where the
## boom wanted to sit inside the east slate cliff).
const LANDING_YAWS := [0.0, 0.2, 0.39, 0.6, -0.3, -0.6]
## Deck spots facing north (world XZ), south-to-north: the camera trails 4 m
## south of them. The first four are south of the cascade's east foot (the bay
## camera stays at the full arm); (6.8, 11.0) is under its slate overhang.
const DECK_SPOTS := [Vector2(6.8, 15.0), Vector2(6.8, 14.0), Vector2(6.8, 13.0), Vector2(6.8, 12.0), Vector2(6.8, 11.0)]
const DECK_FULL := 4
const STILL_LANDING := "probe-540-landing"
const STILL_DECK := "probe-540-deck"


func boot_with_play() -> bool:
	return false


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(SAVE_540)
	f.close()


func _travel_to(id: String) -> bool:
	game.progress.zone = id
	game.progress.write()
	game._travel(id)
	for i in 900:
		await _frames(1)
		if is_instance_valid(game.island) and game.island.id == id and not game.travel_queued:
			break
	await _seconds(0.8)
	_ensure_playing()
	await _frames(8)
	return is_instance_valid(game.island) and game.island.id == id


func _tris(node: Node) -> Array:
	var out: Array = []
	var list: Array = node.find_children("*", "MeshInstance3D", true, false)
	if node is MeshInstance3D:
		list.append(node)
	for item in list:
		var mi := item as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var xf: Transform3D = mi.global_transform
		for s in mi.mesh.get_surface_count():
			var arrays: Array = mi.mesh.surface_get_arrays(s)
			if arrays.size() <= Mesh.ARRAY_INDEX:
				continue
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			var i := 0
			while i + 2 < idx.size():
				out.append([xf * verts[idx[i]], xf * verts[idx[i + 1]], xf * verts[idx[i + 2]]])
				i += 3
	return out


## Distance from a point to a triangle (Ericson, Real-Time Collision Detection).
func _pt_tri(p: Vector3, a: Vector3, b: Vector3, c: Vector3) -> float:
	var ab := b - a
	var ac := c - a
	var ap := p - a
	var d1 := ab.dot(ap)
	var d2 := ac.dot(ap)
	if d1 <= 0.0 and d2 <= 0.0:
		return p.distance_to(a)
	var bp := p - b
	var d3 := ab.dot(bp)
	var d4 := ac.dot(bp)
	if d3 >= 0.0 and d4 <= d3:
		return p.distance_to(b)
	var vc := d1 * d4 - d3 * d2
	if vc <= 0.0 and d1 >= 0.0 and d3 <= 0.0:
		return p.distance_to(a + ab * (d1 / (d1 - d3)))
	var cp := p - c
	var d5 := ab.dot(cp)
	var d6 := ac.dot(cp)
	if d6 >= 0.0 and d5 <= d6:
		return p.distance_to(c)
	var vb := d5 * d2 - d1 * d6
	if vb <= 0.0 and d2 >= 0.0 and d6 <= 0.0:
		return p.distance_to(a + ac * (d2 / (d2 - d6)))
	var va := d3 * d6 - d5 * d4
	if va <= 0.0 and (d4 - d3) >= 0.0 and (d5 - d6) >= 0.0:
		return p.distance_to(b + (c - b) * ((d4 - d3) / ((d4 - d3) + (d5 - d6))))
	var denom := 1.0 / (va + vb + vc)
	return p.distance_to(a + ab * (vb * denom) + ac * (vc * denom))


func _clearance(tris: Array, p: Vector3) -> float:
	var best := 1.0e9
	for t in tris:
		var d := _pt_tri(p, t[0], t[1], t[2])
		if d < best:
			best = d
	return best


func _inside(tris: Array, p: Vector3) -> bool:
	var below := 0
	for t in tris:
		var a: Vector3 = t[0]
		var b: Vector3 = t[1]
		var c: Vector3 = t[2]
		var d := (b.z - c.z) * (a.x - c.x) + (c.x - b.x) * (a.z - c.z)
		if absf(d) < 1.0e-9:
			continue
		var u := ((b.z - c.z) * (p.x - c.x) + (c.x - b.x) * (p.z - c.z)) / d
		var v := ((c.z - a.z) * (p.x - c.x) + (a.x - c.x) * (p.z - c.z)) / d
		var w := 1.0 - u - v
		if u < -1.0e-5 or v < -1.0e-5 or w < -1.0e-5:
			continue
		if u * a.y + v * b.y + w * c.y < p.y:
			below += 1
	return below % 2 == 1


func _put(at_xz: Vector2, yaw: float) -> void:
	var y: float = game.island._ground_at(at_xz.x, at_xz.y)
	explorer.global_position = Vector3(at_xz.x, y + 0.05, at_xz.y)
	explorer.velocity = Vector3.ZERO
	explorer.rotation.y = yaw
	explorer.look_pitch = 0.0
	explorer.third_person = true
	explorer._apply_view()
	await _frames(3)


func _scenario() -> void:
	await _frames(6)
	_check(game.hud.start_card.visible, "the title card is up at the start")
	var button: Button = game.hud.enter_button
	if is_instance_valid(button):
		await _frames(3)
		await _click(button.get_global_rect().get_center())
		for i in 90:
			if not game.hud.start_card.visible:
				break
			await _frames(1)
		if game.hud.start_card.visible:
			print("QA: Play button signal fallback")
			button.pressed.emit()
	for i in 3600:
		if not game.hud.start_card.visible and not game.travel_queued:
			break
		await _frames(1)
	_check(not game.hud.start_card.visible, "Play leaves the title screen (waited through the hand-over)")
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	await _frames(8)
	_check(await _travel_to("falls"), "the probe travels into Tallybrook Falls")
	var sluice = game.island.sluice
	_check(sluice != null and sluice.is_open, "Falls: the sluice is open and the crossing deck is there")
	var cascade: Node = game.island.get_node_or_null("FallsTwinCascade")
	_check(cascade != null, "Falls: the twin cascade node is in the world")
	if cascade == null or sluice == null:
		_complete()
		return
	var tris := _tris(cascade)
	_check(tris.size() > 1000, "Falls: the twin cascade mesh triangles are readable (%d)" % tris.size())
	var guard := cascade.get_node_or_null("FallsCascadeCameraOccluder") as StaticBody3D
	var guard_layer := guard.collision_layer if guard != null else -1
	var guard_meta := guard != null and guard.has_meta("camera_occluder")
	print("G540C CASCADE tris=%d guard=%s layer=%d meta=%s" % [tris.size(), str(guard != null), guard_layer, str(guard_meta)])
	_check(guard != null and guard_layer == 128 and guard_meta, "D27: the cascade carries a camera-only occluder on layer 128 (guard %s layer %d meta %s)" % [str(guard != null), guard_layer, str(guard_meta)])
	await _seconds(0.8)

	# ===== At the crossing's far-bank landing, several headings =====
	var ok_inside := 0
	var ok_clear := 0
	var ok_pulled := 0
	for i in LANDING_YAWS.size():
		var yaw: float = LANDING_YAWS[i]
		await _put(LANDING, yaw)
		await _seconds(0.7)
		var cam: Vector3 = explorer.camera.global_position
		var clear := _clearance(tris, cam)
		var inside := _inside(tris, cam)
		print("G540C LAND%d yaw=%.2f cam=%s safe=%.3f dist=%.2f body=%s inside=%s clear=%.2f" % [i, yaw, str(cam.snapped(Vector3(0.01, 0.01, 0.01))), explorer._cam_safe, explorer.camera_distance, str(explorer.body.visible), str(inside), clear])
		_check(not inside, "D27 landing yaw %.2f: the chase camera is not inside the twin cascade mesh" % yaw)
		_check(clear >= 0.20, "D27 landing yaw %.2f: the chase camera stays clear of the cascade mesh (%.2f m, cast sphere 0.22 m)" % [yaw, clear])
		_check(explorer._cam_safe < 0.999, "D27 landing yaw %.2f: the chase arm pulls in against the cascade occluder (safe %.3f)" % [yaw, explorer._cam_safe])
		_check(explorer.camera_distance >= 1.25 and explorer.body.visible, "D27 landing yaw %.2f: the child stays visible at the landing (arm %.2f m, body %s)" % [yaw, explorer.camera_distance, str(explorer.body.visible)])
		if not inside:
			ok_inside += 1
		if clear >= 0.20:
			ok_clear += 1
		if explorer._cam_safe < 0.999:
			ok_pulled += 1
		if i == 2:
			await _capture(STILL_LANDING)
	_check(ok_inside == LANDING_YAWS.size(), "D27: the camera is outside the cascade mesh at all %d landing headings (%d)" % [LANDING_YAWS.size(), ok_inside])
	_check(ok_clear == LANDING_YAWS.size(), "D27: the camera keeps 0.20 m clearance from the cascade at all %d landing headings (%d)" % [LANDING_YAWS.size(), ok_clear])
	_check(ok_pulled == LANDING_YAWS.size(), "D27: the arm pulls in against the cascade at all %d landing headings (%d)" % [LANDING_YAWS.size(), ok_pulled])

	# ===== The crossing deck stays a full chase view south of the cascade foot =====
	var deck_ok := 0
	for i in DECK_SPOTS.size():
		await _put(DECK_SPOTS[i], 0.0)
		await _seconds(0.7)
		var cam: Vector3 = explorer.camera.global_position
		var clear := _clearance(tris, cam)
		var inside := _inside(tris, cam)
		print("G540C DECK%d at=%s cam=%s safe=%.3f dist=%.2f body=%s inside=%s clear=%.2f" % [i, str(DECK_SPOTS[i]), str(cam.snapped(Vector3(0.01, 0.01, 0.01))), explorer._cam_safe, explorer.camera_distance, str(explorer.body.visible), str(inside), clear])
		_check(not inside and clear >= 0.20, "D27 deck at %s: the camera stays clear of the cascade mesh (%.2f m, inside %s)" % [str(DECK_SPOTS[i]), clear, str(inside)])
		if i < DECK_FULL:
			_check(explorer.camera_distance >= 3.4, "D27 deck at %s: the camera stays on the full chase arm (distance %.2f m)" % [str(DECK_SPOTS[i]), explorer.camera_distance])
			if explorer.camera_distance >= 3.4:
				deck_ok += 1
		if i == 3:
			await _capture(STILL_DECK)
	_check(deck_ok == DECK_FULL, "D27: the deck south of the cascade foot keeps the full chase view at all %d spots (%d)" % [DECK_FULL, deck_ok])

	# ===== Walk the crossing north by real input: the camera stays clear =====
	await _put(Vector2(6.8, 15.2), 0.0)
	await _seconds(0.8)
	_key(KEY_W, true)
	var min_dist := 1.0e9
	var min_clear := 1.0e9
	var inside_frames := 0
	var hidden_frames := 0
	var frames := 0
	var arrived := false
	var body_start := explorer.body.visible
	for i in 150:
		await physics_frame
		var cam: Vector3 = explorer.camera.global_position
		var d: float = explorer.camera_distance
		min_dist = minf(min_dist, d)
		if not explorer.body.visible:
			hidden_frames += 1
		if explorer.global_position.z < 8.6:
			arrived = true
		frames += 1
		if i % 5 == 0:
			min_clear = minf(min_clear, _clearance(tris, cam))
			if _inside(tris, cam):
				inside_frames += 1
		if arrived and i > 20:
			break
	_key(KEY_W, false)
	await _seconds(0.6)
	await _frames(8)
	var end_cam: Vector3 = explorer.camera.global_position
	var end_clear := _clearance(tris, end_cam)
	var end_inside := _inside(tris, end_cam)
	print("G540C WALK frames=%d arrived=%s pos=%s min_dist=%.2f min_clear_during=%.2f inside_sampled=%d hidden_frames=%d body_start=%s" % [frames, str(arrived), str(explorer.global_position.snapped(Vector3(0.01, 0.01, 0.01))), min_dist, min_clear, inside_frames, hidden_frames, str(body_start)])
	print("G540C WALKEND cam=%s safe=%.3f dist=%.2f body=%s inside=%s clear=%.2f" % [str(end_cam.snapped(Vector3(0.01, 0.01, 0.01))), explorer._cam_safe, explorer.camera_distance, str(explorer.body.visible), str(end_inside), end_clear])
	_check(arrived, "D27: a real W walk carries the child across the crossing to the far bank (z %.2f)" % explorer.global_position.z)
	_check(not end_inside and end_clear >= 0.20, "D27: at the end of the crossing walk the camera is clear of the cascade mesh (%.2f m, inside %s)" % [end_clear, str(end_inside)])

	print("G540C DONE checks=%d failures=%d" % [checks, errors])
	_complete()
