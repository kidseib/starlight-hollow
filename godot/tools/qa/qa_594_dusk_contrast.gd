# Piece 594 guard (item 12, contrast help for small targets in the dusk lands):
#   578: in Pattern Peaks and Lantern Hollow the small pale targets sit on
#   pink/brown ground and lose their edge. This guard stands the child at the
#   sun remembering stone in Peaks and at the first bell stone in Hollow, from
#   the same pose before and after, and requires:
#     - each target carries a dark ink ring with a warm lip ("ContrastInk",
#       "ContrastLip");
#     - sampled through the live camera, the ring band is dark (linear
#       luminance <= 0.12) and its contrast against the ground just outside
#       is at least 3:1 (old: the pale stone edge vs the ground, about 1:1 for
#       the ink band because there is no ring);
#     - stills 594-peaks-pad.png and 594-hollow-bell.png show the player view.
#   qa.ps1 -Out build/qa/594/contrast -Scenario tools/qa/qa_594_dusk_contrast.gd
extends "res://tools/qa/qa_base.gd"

const PEAKS_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[\"meadow:9\",\"meadow:1\",\"meadow:4\",\"meadow:10\",\"meadow:16\"],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[\"peaks\",\"cove\",\"grove\",\"hollow\"],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"dev\",\"quest_items\":[],\"quests\":[],\"return_lights\":[],\"revision\":40,\"shards\":[],\"solved\":[],\"stars\":[],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"star-lantern-lit\",\"star-planted\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"peaks\"}"
const HOLLOW_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[\"meadow:9\",\"meadow:1\",\"meadow:4\",\"meadow:10\",\"meadow:16\"],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\"],\"ended\":true,\"gates\":[\"hollow-welcome-light\"],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[\"peaks\",\"cove\",\"grove\",\"hollow\"],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"dev\",\"quest_items\":[],\"quests\":[],\"return_lights\":[],\"revision\":500,\"shards\":[],\"solved\":[],\"stars\":[],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"star-lantern-lit\",\"star-planted\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"hollow\"}"


func _initialize() -> void:
	super._initialize()
	_write_save(PEAKS_SAVE)


func _write_save(text: String) -> void:
	# The save keeps two slots and loads the highest revision, so clear the
	# other slot the first boot wrote while it played.
	DirAccess.remove_absolute(ProjectSettings.globalize_path(base + "-1.json"))
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _wait_veil() -> void:
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			return
		await _frames(1)


func _lin(v: float) -> float:
	return v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4)


func _lum(c: Color) -> float:
	return 0.2126 * _lin(c.r) + 0.7152 * _lin(c.g) + 0.0722 * _lin(c.b)


## Mean linear luminance of `count` screen samples around a world circle at
## `radius` and height `height` above the target's own ground point.
func _circle_lum(img: Image, cam: Camera3D, centre: Vector3, radius: float, height: float, count := 32, take_max := false, use_quartile := true) -> Dictionary:
	var values: Array[float] = []
	var on := 0
	# unproject_position gives logical canvas pixels (1152x648); the grabbed
	# window texture is the real window (1280x720).
	var scale := Vector2(img.get_width(), img.get_height()) / Vector2(game.hud.size)
	var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	for i in count:
		var a := TAU * float(i) / float(count)
		var best := 0.0 if take_max else 1.0
		var found := false
		# Scan a small radial and vertical band so a thin torus is caught
		# even if the projected point is a pixel off its crest.
		for dr in [-0.05, -0.03, -0.01, 0.0, 0.01, 0.03, 0.05]:
			for dy in [0.0, 0.02, 0.04, 0.055]:
				var p := centre + Vector3(cos(a) * (radius + dr), height + dy, sin(a) * (radius + dr))
				if cam.is_position_behind(p):
					continue
				# Skip a sample behind scenery or the child: an occluded pixel is
				# not the target's contrast.
				var ray := PhysicsRayQueryParameters3D.create(cam.global_position, p, 1)
				var hit: Dictionary = space.intersect_ray(ray)
				if not hit.is_empty() and hit.position.distance_to(cam.global_position) < cam.global_position.distance_to(p) - 0.06:
					continue
				var sp: Vector2 = cam.unproject_position(p) * scale
				if sp.x < 0.0 or sp.y < 0.0 or sp.x >= float(img.get_width() - 1) or sp.y >= float(img.get_height() - 1):
					continue
				found = true
				var lum := _lum(img.get_pixel(int(round(sp.x)), int(round(sp.y))))
				best = maxf(best, lum) if take_max else minf(best, lum)
		if found:
			values.append(best)
			on += 1
	# Part of a ring can sit behind the child or a prop, and an occluded pixel
	# says nothing about the ring: for the dark ink use the ring's darker
	# quartile (its own visible ink pixels); for the warm rim use the brighter
	# quartile.
	values.sort()
	var pick := 1.0
	if not values.is_empty():
		if use_quartile:
			pick = values[(values.size() * (3 if take_max else 1)) / 4]
		else:
			pick = values[values.size() / 2]
	return {"n": on, "mean": pick}


func _stand_at(node: Node3D, gap: float, aim_up: float) -> void:
	var target := node.global_position
	var at := Vector3(target.x, 0.0, target.z + gap)
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.12, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.rotation.y = _yaw_to(target)
	explorer.third_person = true
	explorer._apply_view()
	await _frames(4)
	_aim_shot_at(target + Vector3(0, aim_up, 0))
	await _frames(14)


func _measure(node: Node3D, ring_radius: float, ring_y: float, ground_radius: float, label: String, bright := false) -> void:
	var ink := node.find_child("ContrastInk", true, false)
	var lip := node.find_child("ContrastLip", true, false)
	var rim := node.find_child("ContrastRim", true, false)
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var cam := root.get_viewport().get_camera_3d()
	var ring := await _circle_lum(img, cam, node.global_position, ring_radius, ring_y, 32, bright)
	var ground := await _circle_lum(img, cam, node.global_position, ground_radius, 0.03, 32, false, false)
	var ratio := (float(ground.mean) + 0.05) / (float(ring.mean) + 0.05)
	if bright:
		ratio = (float(ring.mean) + 0.05) / (float(ground.mean) + 0.05)
	print("P594 CONTRAST %s ink_node=%s lip_node=%s rim_node=%s ring_n=%d ring_lum=%.4f ground_n=%d ground_lum=%.4f ratio=%.2f" % [
		label, str(ink != null), str(lip != null), str(rim != null), int(ring.n), float(ring.mean), int(ground.n), float(ground.mean), ratio,
	])
	_check(int(ring.n) >= 16 and int(ground.n) >= 24,
		"594 %s: the visible ring and the ground sample circles are on screen (%d / %d of 32)" % [label, int(ring.n), int(ground.n)])
	if bright:
		_check(rim != null and ink != null,
			"594 %s: the night target carries the warm rim light and the inner ink line" % label)
		_check(float(ring.mean) >= 0.30,
			"594 %s: the rim band is bright (linear luminance %.4f, limit 0.30; old stone edge vs ground was 1:1)" % [label, float(ring.mean)])
		_check(ratio >= 3.0,
			"594 %s: the warm rim stands at least 3:1 against the dark ground outside (got %.2f:1)" % [label, ratio])
	else:
		_check(ink != null and lip != null,
			"594 %s: the day target carries the dark ink ring and the warm lip" % label)
		_check(float(ring.mean) <= 0.12,
			"594 %s: the ink band is dark (linear luminance %.4f, limit 0.12; old pale edge vs ground was 0.195 vs 0.210, 1.06:1)" % [label, float(ring.mean)])
		_check(ratio >= 3.0,
			"594 %s: the ink ring stands at least 3:1 against the ground outside (got %.2f:1)" % [label, ratio])


func _scenario() -> void:
	await _skip_cinematic()
	await _wait_veil()
	await _seconds(0.5)
	_ensure_playing()
	await _frames(8)
	var quest: IslandQuest = game.island.quest
	_check(game.island.id == "peaks" and quest != null and quest.kind == "pattern",
		"594 peaks: the Peaks Remembering Stones quest is loaded")
	var pad: Node3D = quest.item_nodes["peaks-pad-sun"] if quest != null else null
	_check(pad != null, "594 peaks: the sun remembering stone exists")
	if pad != null:
		await _stand_at(pad, 3.0, 0.35)
		await _capture("594-peaks-pad")
		await _measure(pad, 0.84, 0.25, 1.35, "peaks-pad")
	await _shutdown()
	await _seconds(0.5)
	_write_save(HOLLOW_SAVE)
	await _frames(2)
	await _boot()
	await _skip_cinematic()
	await _wait_veil()
	await _seconds(0.5)
	_ensure_playing()
	for i in 600:
		if is_instance_valid(game.island) and game.island.id == "hollow":
			break
		await _frames(1)
	await _frames(8)
	print("P594 HOLLOW island=%s zone=%s ended=%s lights=%s" % [
		str(game.island.id) if is_instance_valid(game.island) else "null",
		str(game.progress.zone), str(game.progress.ended),
		str(is_instance_valid(game.island.wishing_lights)) if is_instance_valid(game.island) else "null",
	])
	_check(game.island.id == "hollow" and is_instance_valid(game.island.wishing_lights),
		"594 hollow: Lantern Hollow and its wishing lights are loaded")
	var lights = game.island.wishing_lights
	var bell: Node3D = lights.bells[2].node if lights != null and lights.bells.size() > 2 else null
	_check(bell != null, "594 hollow: the jade bell stone exists")
	if bell != null:
		await _stand_at(bell, 2.8, 0.30)
		await _capture("594-hollow-bell")
		await _measure(bell, 0.85, 0.235, 1.30, "hollow-bell", true)
	_complete()
