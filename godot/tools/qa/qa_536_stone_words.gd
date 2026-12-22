# Piece 536 guard: the lantern-pattern step-stone words must be readable from the
# player's standing spots (D23).
#
# What the 533 guard measured was the live stone orb's local z bulge against the
# picture offset. It never saw the built game: the station's static batch baked
# the stone orbs into the station at the yaw they had when the zone loaded, while
# the word pictures stayed live FaceCamera sprites, so as the child moved the
# frozen orb cut across the letters.
#
# This probe measures what the player sees: it casts camera-to-letter rays over
# each glyph card from real standing eye points (front, both sides, 1.15 m and
# 1.60 m eye heights) against every visible mesh of the station (including the
# static batch), and requires from the front standing spot that all three word
# cards are on screen, do not overlap each other, and nothing lies between the
# eye and any letter.
#
#   godot --path godot --resolution 1200x690 --rendering-driver d3d12 \
#     --script res://tools/qa/qa_536_stone_words.gd -- <outdir>
# (also runs under qa.ps1 -Out <dir> -Scenario tools/qa/qa_536_stone_words.gd)
# Fixture: the 525 save shape; the probe travels to Lantern Hollow.
extends "res://tools/qa/qa_base.gd"

const SAVE_525 := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[\"falls-mill-sluice\"],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[\"grove-letter-s\",\"grove-letter-u\",\"grove-letter-n\",\"falls-paddle-one\",\"falls-paddle-two\",\"falls-paddle-three\"],\"quests\":[\"grove-lost-letters\",\"falls-wheel-repair\"],\"return_lights\":[],\"revision\":83,\"shards\":[],\"solved\":[],\"stars\":[\"grove\"],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"rescue-grove-letter-u\",\"rescue-grove-letter-n\",\"star-shard\",\"star-planted\",\"story-falls-arrive\",\"wick-honey\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"falls\"}"

const LANTERN_ID := "hollow-lantern-pattern"
## The front standing spot (station-local) where the still is taken: in front of
## the stone fan, on the +X side the fan faces, about 5.9 m from the near stone.
const STILL_SPOT := Vector3(7.2, 0.0, 1.0)
const LOOK_AT := Vector3(2.85, 1.20, 0.15)
const STILL_NAME := "536-lantern-stones-front"
## Eye heights over the ground (normal child and grown-up standing height).
const EYE_HEIGHTS := [1.15, 1.60]
## Standing spots (station-local) around the fan: front centre, closer, farther,
## and both sides.
const VIEW_SPOTS := [
	Vector3(7.2, 0.0, 1.0), Vector3(6.4, 0.0, 1.0), Vector3(8.5, 0.0, 0.4),
	Vector3(7.2, 0.0, 2.4), Vector3(7.2, 0.0, -0.4),
]


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(SAVE_525)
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


func _station_cards(station: LessonStation) -> Array:
	var cards: Array = []
	for pad: MeshInstance3D in station.step_pads:
		var want := pad.position + Vector3(0, 1.05, 0)
		for child in station.get_children():
			if child is FaceCamera and (child as Node3D).position.distance_to(want) < 0.05:
				cards.append(child)
	return cards


func _world_spot(station: LessonStation, local: Vector3) -> Vector3:
	var p: Vector3 = station.global_transform * local
	p.y = game.island._ground_at(p.x, p.z)
	return p


func _stand_first(at: Vector3, look: Vector3) -> void:
	var y: float = game.island._ground_at(at.x, at.z)
	explorer.global_position = Vector3(at.x, y + 0.05, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = false
	explorer._apply_view()
	await _frames(6)
	_aim_at(look)
	await _frames(10)


func _card_parts(card: Node3D) -> Array:
	var orb: MeshInstance3D = null
	var sprite: Sprite3D = null
	for child in card.get_children():
		if child is MeshInstance3D and orb == null:
			orb = child
		elif child is Sprite3D and sprite == null:
			sprite = child
	return [orb, sprite]


## The first visible mesh triangle crossed by the segment, as [mesh, label]. The
## label names what is in the way ("own card", "other card" or "station").
func _first_hit(station: LessonStation, cards: Array, card: Node3D, from: Vector3, to: Vector3) -> Array:
	for m in station.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = m
		if not mi.is_visible_in_tree() or mi.mesh == null:
			continue
		var xf := mi.global_transform
		for surf in mi.mesh.get_surface_count():
			var arrays: Array = mi.mesh.surface_get_arrays(surf)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var idx = arrays[Mesh.ARRAY_INDEX]
			if idx == null or (idx as PackedInt32Array).is_empty():
				for i in range(0, verts.size() - 2, 3):
					if Geometry3D.segment_intersects_triangle(from, to, xf * verts[i], xf * verts[i + 1], xf * verts[i + 2]) != null:
						return [mi, _cover_label(cards, card, mi)]
			else:
				var ids: PackedInt32Array = idx
				for i in range(0, ids.size() - 2, 3):
					if Geometry3D.segment_intersects_triangle(from, to, xf * verts[ids[i]], xf * verts[ids[i + 1]], xf * verts[ids[i + 2]]) != null:
						return [mi, _cover_label(cards, card, mi)]
	return []


func _cover_label(cards: Array, card: Node3D, mesh: MeshInstance3D) -> String:
	var owner_card: Node3D = null
	var parent := mesh.get_parent() as Node3D
	while parent != null:
		if parent is FaceCamera:
			owner_card = parent
			break
		parent = parent.get_parent() as Node3D
	if owner_card == card:
		return "own card"
	if owner_card != null and cards.has(owner_card):
		return "other card"
	return "station"


## 45 rays over the glyph card face (9 x 5 grid over the 0.68 m picture). Returns
## the count of rays whose first visible mesh is the own card, another card, the
## station, and the total.
func _ray_cover(station: LessonStation, cards: Array, card: Node3D, sprite: Sprite3D, eye: Vector3) -> Dictionary:
	var out := {"own": 0, "other": 0, "station": 0, "total": 0}
	for gy in 5:
		for gx in 9:
			var lx := (float(gx) / 8.0 - 0.5) * 0.68
			var ly := (float(gy) / 4.0 - 0.5) * 0.68
			var point: Vector3 = card.global_transform * (sprite.position + Vector3(lx, ly, 0))
			out.total += 1
			var hit := _first_hit(station, cards, card, eye, point)
			if hit.is_empty():
				continue
			match str(hit[1]):
				"own card": out.own += 1
				"other card": out.other += 1
				_: out.station += 1
	return out


func _screen_rect(cam: Camera3D, card: Node3D, sprite: Sprite3D) -> Rect2:
	var tex: Texture2D = sprite.texture
	var hw: float = 0.68 * 0.5
	var hh: float = 0.68 * 0.5 * (float(tex.get_height()) / float(tex.get_width()) if tex != null else 1.0)
	var x0 := INF
	var y0 := INF
	var x1 := -INF
	var y1 := -INF
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			var p: Vector3 = card.global_transform * (sprite.position + Vector3(hw * sx, hh * sy, 0))
			var q: Vector2 = cam.unproject_position(p)
			x0 = minf(x0, q.x)
			y0 = minf(y0, q.y)
			x1 = maxf(x1, q.x)
			y1 = maxf(y1, q.y)
	return Rect2(Vector2(x0, y0), Vector2(x1 - x0, y1 - y0))


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	await _frames(8)
	_check(await _travel_to("hollow"), "the probe travels into Lantern Hollow")
	var station: LessonStation = null
	for lesson: LessonStation in game.island.lessons:
		if str(lesson.definition.get("id", "")) == LANTERN_ID:
			station = lesson
			break
	_check(station != null, "the lantern-pattern station is built in the Hollow")
	if station == null:
		_complete()
		return
	var cards := _station_cards(station)
	_check(cards.size() == 3, "all three step stones carry a card (%d)" % cards.size())
	if cards.size() != 3:
		_complete()
		return

	# Stand in front of the fan first so the station is active and its cards face
	# the real play camera, then check the stones and their pictures.
	await _stand_first(_world_spot(station, STILL_SPOT), _world_spot(station, LOOK_AT) + Vector3(0, 0.40, 0))
	var index := 0
	for card_node in cards:
		index += 1
		var card: Node3D = card_node
		var parts := _card_parts(card)
		var orb: MeshInstance3D = parts[0]
		var sprite: Sprite3D = parts[1]
		_check(orb != null and sprite != null, "step card %d carries a stone orb and a picture" % index)
		if orb == null or sprite == null:
			continue
		var radius := 0.42
		if orb.mesh is SphereMesh:
			radius = (orb.mesh as SphereMesh).radius
		var bulge: float = radius * orb.scale.z
		var offset_z: float = sprite.position.z
		print("G536 CARD idx=%d orb_live=%s orb_keep=%s orb_source=%s picture_z=%.3f bulge=%.4f clear_by=%.4f card_yaw=%.3f" % [
			index, str(orb.is_visible_in_tree()), str(orb.has_meta("static_batch_keep")),
			str(orb.get_meta("static_batch_source", "none")), offset_z, bulge, offset_z - bulge, card.global_rotation.y])
		_check(orb.is_visible_in_tree() and not orb.has_meta("static_batch_source") and orb.has_meta("static_batch_keep"),
			"D23: step card %d's stone orb is live and turns with the card, not baked into the static batch" % index)
		_check(offset_z > bulge + 0.01, "D23: step card %d's picture sits in front of the stone's bulge (picture z %.3f, bulge %.4f)" % [index, offset_z, bulge])

	# ===== The front standing spot: every word on screen, clear and apart =====
	var view: Vector2 = Vector2(game.hud.size)
	var cam: Camera3D = explorer.camera
	var rects: Array = []
	for card_node in cards:
		var card: Node3D = card_node
		var parts := _card_parts(card)
		var sprite: Sprite3D = parts[1]
		if sprite == null:
			continue
		var cover := _ray_cover(station, cards, card, sprite, cam.global_position)
		var rect := _screen_rect(cam, card, sprite)
		rects.append(rect)
		var on: bool = rect.position.x >= 0.0 and rect.position.y >= 0.0 and rect.end.x <= view.x and rect.end.y <= view.y
		print("G536 FRONT card=%d eye=%s rect=%s width=%.1f (%.2f%% of view) on_screen=%s rays=%d own=%d other=%d station=%d" % [
			cards.find(card_node), str(cam.global_position.snapped(Vector3(0.01, 0.01, 0.01))),
			str(Rect2(rect.position.round(), rect.size.round())), rect.size.x, 100.0 * rect.size.x / view.x,
			str(on), cover.total, cover.own, cover.other, cover.station])
		_check(on, "D23: the front standing spot shows card %d on screen (%s)" % [cards.find(card_node), str(Rect2(rect.position.round(), rect.size.round()))])
		_check(rect.size.x >= 0.045 * view.x, "D23: card %d reads at a usable size from the front spot (%.1f px wide, %.1f%% of the view)" % [cards.find(card_node), rect.size.x, 100.0 * rect.size.x / view.x])
		_check(cover.own == 0 and cover.station == 0, "D23: nothing of card %d's own stone or the station lies in front of its letters from the front spot (own %d, station %d of %d rays)" % [cards.find(card_node), cover.own, cover.station, cover.total])
		_check(cover.other == 0, "D23: no other stone lies in front of card %d's letters from the front spot (%d of %d rays)" % [cards.find(card_node), cover.other, cover.total])
	var separate := true
	for a in rects.size():
		for b in range(a + 1, rects.size()):
			if (rects[a] as Rect2).intersects(rects[b] as Rect2):
				separate = false
	_check(separate, "D23: the three word cards do not overlap each other from the front standing spot")
	await _capture(STILL_NAME)

	# ===== Other standing spots and eye heights (front, both sides, child/adult) =====
	var probe_cam := Camera3D.new()
	probe_cam.fov = 70.0
	station.add_child(probe_cam)
	var look_point: Vector3 = _world_spot(station, LOOK_AT)
	for s in VIEW_SPOTS.size():
		for h in EYE_HEIGHTS:
			var foot: Vector3 = _world_spot(station, VIEW_SPOTS[s])
			probe_cam.global_position = Vector3(foot.x, foot.y + h, foot.z)
			probe_cam.look_at(look_point + Vector3(0, 0.35, 0), Vector3.UP)
			probe_cam.make_current()
			await _frames(5)
			var own_total := 0
			var station_total := 0
			var other_total := 0
			var line := "G536 VIEW spot=%d local=%s eye_h=%.2f cam=%s" % [s, str(VIEW_SPOTS[s]), h, str(probe_cam.global_position.snapped(Vector3(0.01, 0.01, 0.01)))]
			for card_node in cards:
				var card: Node3D = card_node
				var parts := _card_parts(card)
				var sprite: Sprite3D = parts[1]
				if sprite == null:
					continue
				var cover := _ray_cover(station, cards, card, sprite, probe_cam.global_position)
				own_total += cover.own
				station_total += cover.station
				other_total += cover.other
				line += " | card%d own=%d other=%d station=%d" % [cards.find(card_node), cover.own, cover.other, cover.station]
			print(line)
			_check(own_total == 0 and station_total == 0, "D23: from view spot %d (%s) at %.2f m eye height, no own stone or station piece covers any letter (own %d, station %d)" % [s, str(VIEW_SPOTS[s]), h, own_total, station_total])
	probe_cam.queue_free()
	await _frames(3)
	explorer.camera.make_current()
	print("G536 DONE checks=%d failures=%d" % [checks, errors])
	_complete()
