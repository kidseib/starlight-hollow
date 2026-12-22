# Piece 526 guard: the 11.86 hand-walk clarity blockers in Tallybrook Falls,
# Storysong Glade, Sunbeam Meadow and the Grove Sun Arch.
#   D11 Falls Starberry: cue, prompt, E pickup, clear spot, visible from the hub.
#   D14 Glade: task card on load-in, entry narration, page cue + readable face.
#   D13 Falls hub pool: the child is stopped at the bank.
#   D12 Falls guide line: never re-spoken by the idle timer; R still speaks it.
#   D5  Meadow task card at arrival, carrying the Star Seed, and after planting.
#   D6  Star Seed plant prompt; a Leafwhisk swing at the spot is answered.
#   D8  Grove prompt names what is missing while S is carried.
#   D9  No scatter tree in the Grove's south aisle to the Sun Arch.
#   qa.ps1 -Out build/qa/526/clarity -Scenario tools/qa/qa_526_clarity.gd
# The fixture is the 525 Falls save: zone falls, sluice open, Grove finished and
# the Star Seed planted, opening arc still active, Glade not yet entered.
extends "res://tools/qa/qa_base.gd"

const FALLS_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[\"falls-mill-sluice\"],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[\"grove-letter-s\",\"grove-letter-u\",\"grove-letter-n\",\"falls-paddle-one\",\"falls-paddle-two\",\"falls-paddle-three\"],\"quests\":[\"grove-lost-letters\",\"falls-wheel-repair\"],\"return_lights\":[],\"revision\":83,\"shards\":[],\"solved\":[],\"stars\":[\"grove\"],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"rescue-grove-letter-u\",\"rescue-grove-letter-n\",\"star-shard\",\"star-planted\",\"story-falls-arrive\",\"wick-honey\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"falls\"}"

var grove_lines: Array = []


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(FALLS_SAVE)
	f.close()


func _events_since(mark: int, zone: String, needle := "") -> Array:
	var out: Array = []
	for event: Dictionary in NarrationLog.events:
		if int(event.time) < mark:
			continue
		if not zone.is_empty() and str(event.zone) != zone:
			continue
		if not needle.is_empty() and not str(event.reason).contains(needle) and not str(event.id).contains(needle):
			continue
		out.append(event)
	return out


func _wait_quiet(limit := 30.0) -> bool:
	var deadline := Time.get_ticks_msec() + int(limit * 1000.0)
	while Time.get_ticks_msec() < deadline:
		if not game.voice.playing and game.line_queue.is_empty() and game.queued_recording.is_empty():
			return true
		await _frames(1)
	return false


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


func _card_state(tag: String) -> void:
	await RenderingServer.frame_post_draw
	var hud = game.hud
	print("G526 CARD tag=%s active=%s title='%s' objective='%s' step='%s' prompt='%s' target=%s arrow=%s rect=%s" % [
		tag, str(hud.guide_active), hud.guide_title, hud.guide_objective, hud.guide_step, hud.guide_prompt,
		str(hud.guide_target.snapped(Vector3(0.01, 0.01, 0.01))), str(hud.guide_arrow_enabled), str(hud.guide_card_rect)])


func _stand_first(at: Vector3, look: Vector3) -> void:
	var y: float = game.island._ground_at(at.x, at.z)
	explorer.global_position = Vector3(at.x, y + 0.05, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = false
	explorer._apply_view()
	await _frames(6)
	_aim_at(look)
	await _frames(10)


func _screen_rect(p: Vector3, half_width: float) -> Dictionary:
	var cam: Camera3D = explorer.camera
	var view := Vector2(game.hud.size)
	var centre: Vector2 = cam.unproject_position(p)
	var a: Vector2 = cam.unproject_position(p - cam.global_transform.basis.x * half_width)
	var b: Vector2 = cam.unproject_position(p + cam.global_transform.basis.x * half_width)
	var behind: bool = cam.is_position_behind(p)
	var on_screen: bool = not behind and centre.x >= 0.0 and centre.y >= 0.0 and centre.x <= view.x and centre.y <= view.y
	return {"on_screen": on_screen, "px": a.distance_to(b), "at": centre}


func _visible_meshes(node: Node3D) -> int:
	var drawn := 0
	for m in node.find_children("*", "MeshInstance3D", true, false):
		if (m as MeshInstance3D).is_visible_in_tree():
			drawn += 1
	return drawn


func _all_depth_tested(node: Node3D) -> bool:
	for m in node.find_children("*", "MeshInstance3D", true, false):
		var surface := (m as MeshInstance3D).material_override as StandardMaterial3D
		if surface != null and surface.no_depth_test:
			return false
	return true


## True visual occlusion: the segment from `from` to `to` against every triangle
## of the mesh children of `root`, skipping the subtree `skip`.
func _segment_hits(root: Node3D, from: Vector3, to: Vector3, skip: Node) -> String:
	for m in root.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = m
		if not mi.is_visible_in_tree() or mi.mesh == null:
			continue
		if skip != null and (skip == mi or skip.is_ancestor_of(mi)):
			continue
		var xf := mi.global_transform
		for s in mi.mesh.get_surface_count():
			var arrays: Array = mi.mesh.surface_get_arrays(s)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var idx = arrays[Mesh.ARRAY_INDEX]
			if idx == null or (idx as PackedInt32Array).is_empty():
				for i in range(0, verts.size() - 2, 3):
					if Geometry3D.segment_intersects_triangle(from, to, xf * verts[i], xf * verts[i + 1], xf * verts[i + 2]) != null:
						return String(mi.name)
			else:
				var ids: PackedInt32Array = idx
				for i in range(0, ids.size() - 2, 3):
					if Geometry3D.segment_intersects_triangle(from, to, xf * verts[ids[i]], xf * verts[ids[i + 1]], xf * verts[ids[i + 2]]) != null:
						return String(mi.name)
	return ""


func _zap(seconds := 0.3) -> void:
	_key(KEY_E, true)
	await _seconds(seconds)
	_key(KEY_E, false)
	await _frames(10)


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	await _frames(8)
	var hud = game.hud
	var island: IslandRuntime = game.island
	_check(island.id == "falls", "the fixture loads into Tallybrook Falls (got '%s')" % island.id)
	_check(game.progress.story.has("opening-lantern-ask") and not game.progress.story.has("star-lantern-lit"), "the fixture keeps the opening arc open (the 525 state)")

	# ======================= D11: Falls Starberry ============================
	var berry: Node3D = island.berry
	_check(is_instance_valid(berry), "D11: the Falls Starberry is present at load")
	if is_instance_valid(berry):
		var spot: Array = game.catalog.quests["falls"].berry_unlock.at
		var ground: float = island._ground_at(float(spot[0]), float(spot[2]))
		var height: float = berry.position.y - ground
		print("G526 BERRY at=%s ground=%.3f height=%.2f hover_y=%.2f" % [str(berry.position.snapped(Vector3(0.01, 0.01, 0.01))), ground, height, float(berry.get_meta("hover_y"))])
		_check(absf(berry.position.x - float(spot[0])) < 0.05 and absf(berry.position.z - float(spot[2])) < 0.05, "D11: the berry stands at the quest spot (%s)" % str(spot))
		_check(height >= 1.0 and height <= 1.7, "D11: the berry floats at child reach (%.2f m above the ground)" % height)
		var berry_zap: ZapTarget = null
		for child in berry.get_children():
			if child is ZapTarget:
				berry_zap = child
		var down_query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(Vector3(berry.position.x, 40.0, berry.position.z), Vector3(berry.position.x, -5.0, berry.position.z), 0xFFFFFFFF)
		if berry_zap != null:
			down_query.exclude = [berry_zap.get_rid()]
		var down: Dictionary = island.get_world_3d().direct_space_state.intersect_ray(down_query)
		var down_gap: float = (down.position.y - ground) if not down.is_empty() else 99.0
		print("G526 BERRY_SOIL first_hit=%s gap=%.2f" % [str((down.collider as Node).name) if not down.is_empty() else "-", down_gap])
		_check(absf(down_gap) < 0.4, "D11: the berry stands on open ground, not inside a prop (top %.2f m over the terrain)" % down_gap)
		# Cue: tinted ring + three-orb wisp, depth-tested.
		var cue: Node3D = berry.get_node_or_null("BerryCue")
		var cue_meshes := _visible_meshes(cue) if is_instance_valid(cue) else 0
		_check(is_instance_valid(cue) and cue_meshes >= 4, "D11: the berry has its cue with a ring and a three-orb wisp (%d meshes)" % cue_meshes)
		_check(is_instance_valid(cue) and _all_depth_tested(cue), "D11: the berry cue materials depth-test")
		var zap_node: ZapTarget = null
		for child in berry.get_children():
			if child is ZapTarget:
				zap_node = child
		_check(zap_node != null, "D11: the berry carries a ZapTarget so a click can take it")
		# Visible from the hub: the crossing deck entry, looking at the berry.
		await _stand_first(Vector3(6.8, 0, 15.2), berry.global_position)
		var cam: Camera3D = explorer.camera
		var blocker := _segment_hits(island, cam.global_position, berry.global_position, berry)
		var hub_rect := _screen_rect(berry.global_position, 0.4)
		print("G526 BERRY_HUB eye=%s blocked_by='%s' on_screen=%s at=%s" % [str(cam.global_position.snapped(Vector3(0.01, 0.01, 0.01))), blocker, str(hub_rect.on_screen), str((hub_rect.at as Vector2).round())])
		_check(blocker.is_empty(), "D11: nothing stands between the hub deck entry and the berry (hit '%s')" % blocker)
		_check(hub_rect.on_screen, "D11: the berry is on screen from the hub deck entry (%s)" % str((hub_rect.at as Vector2).round()))
		await _capture("526-falls-hub-berry")
		# Informational: the crossing exit landing and the hub centre.
		for probe_eye in [Vector3(6.8, 0, 10.6), Vector3(0.0, 0, 19.0)]:
			await _stand_first(probe_eye, berry.global_position)
			var cam2: Camera3D = explorer.camera
			print("G526 BERRY_HUB_EXTRA eye=%s blocked_by='%s'" % [str(probe_eye), _segment_hits(island, cam2.global_position, berry.global_position, berry)])
		# Approach from the open far bank at 3.4 m (outside the 2.3 m walk-in pickup).
		await _stand_first(Vector3(berry.position.x, 0, berry.position.z - 3.4), berry.global_position)
		var approach_rect := _screen_rect(berry.global_position, 0.4)
		var berry_prompt: String = hud.prompt_text
		print("G526 BERRY_PROMPT text='%s' gap=%.2f on_screen=%s" % [berry_prompt, explorer.position.distance_to(berry.position), str(approach_rect.on_screen)])
		_check(berry_prompt.contains("Click") and berry_prompt.contains("take the Starberry"), "D11: the prompt at the berry names the button and the act ('%s')" % berry_prompt)
		_check(approach_rect.on_screen, "D11: the berry is on screen from the approach stand")
		hud.pad_active = true
		var pad_prompt: String = hud._device_words(berry_prompt)
		hud.pad_active = false
		_check(pad_prompt.contains("X") and pad_prompt.contains("take the Starberry") and not pad_prompt.contains("Click"), "D11: the pad prompt maps Click to X ('%s')" % pad_prompt)
		await _capture("526-falls-berry-approach")
		var collected := [false]
		island.berry_collected.connect(func() -> void: collected[0] = true)
		_aim_at(berry.global_position)
		await _frames(8)
		explorer.aim.force_raycast_update()
		var aimed: Object = explorer.aim.get_collider()
		print("G526 BERRY_AIM target=%s" % str(aimed))
		_check(aimed == zap_node and aimed != null, "D11: the aim ray at the berry hits its ZapTarget")
		await _zap(0.3)
		_check(collected[0], "D11: E takes the Starberry (berry_collected fired)")
		_check(game.progress.stars.has("falls"), "D11: the Falls star is recorded in the save")
		_check(not is_instance_valid(island.berry), "D11: the berry leaves the world once taken")
		await _seconds(0.4)
		await _capture("526-falls-berry-taken")

	# ======================= D13: Falls pool bank stop ========================
	var pool_centre := Vector2(-7.6, 16.6)
	var guard: Node = island.find_child("FallsPoolEdgeGuard", true, false)
	_check(guard is StaticBody3D and (guard as StaticBody3D).collision_layer & 16, "D13: the Falls pool has a layer-16 bank guard the walking body collides with")
	_check(guard is StaticBody3D and explorer.collision_mask & (guard as StaticBody3D).collision_layer != 0, "D13: the Explorer's walking body collides with the Falls bank guard")
	_check(guard is StaticBody3D and explorer.aim.collision_mask & (guard as StaticBody3D).collision_layer == 0, "D13: the aim ray is not blocked by the Falls bank guard")
	var bank_start := Vector3(-2.6, 0, 16.2)
	var before_local := (Vector2(bank_start.x, bank_start.z) - pool_centre).rotated(0.4)
	var before_rim: float = sqrt(pow(before_local.x / 3.3, 2.0) + pow(before_local.y / 2.4, 2.0))
	# Walk straight at the water from the east bank for 2.6 s (about 17 m of
	# walking on open ground): the guard must stop the child at the bank.
	await _stand_first(bank_start, Vector3(pool_centre.x, 0.5, pool_centre.y))
	await _seconds(0.3)
	_key(KEY_W, true)
	await _seconds(2.6)
	_key(KEY_W, false)
	await _seconds(0.4)
	var here := Vector2(explorer.position.x, explorer.position.z)
	var local := (here - pool_centre).rotated(0.4)
	var rim: float = sqrt(pow(local.x / 3.3, 2.0) + pow(local.y / 2.4, 2.0))
	var walked: float = Vector2(bank_start.x, bank_start.z).distance_to(here)
	print("G526 POOL start=%s rim_before=%.2f end=%s rim_after=%.2f walked=%.2f" % [str(bank_start.snapped(Vector3(0.1, 0.1, 0.1))), before_rim, str(explorer.position.snapped(Vector3(0.1, 0.1, 0.1))), rim, walked])
	_check(walked > 0.6, "D13: the child really walked toward the pool (%.2f m)" % walked)
	_check(rim >= 1.0 and rim <= 1.3, "D13: the child is stopped at the pool bank, outside the water rim (elliptical rim ratio %.2f)" % rim)
	await _capture("526-falls-bank-stop")
	explorer.third_person = false
	explorer._apply_view()

	# ======================= D12: no guide re-speak on the timer ==============
	print("G526 QUIET reached=%s" % str(await _wait_quiet(35.0)))
	await _seconds(0.4)
	var idle_mark := Time.get_ticks_msec()
	game.guide_time = 0.0
	game.idle_guide = 30.0
	await _seconds(0.9)
	var idle_events: Array = _events_since(idle_mark, "falls")
	print("G526 IDLE guide_time=%.2f events=%d" % [game.guide_time, idle_events.size()])
	_check(game.guide_time > 0.5, "D12: the idle timer still refreshes the guide marker (guide_time %.2f)" % game.guide_time)
	_check(idle_events.is_empty(), "D12: the idle timer does not speak the goal line again (%d lines)" % idle_events.size())
	game.guide_time = 0.0
	game.idle_guide = 30.0
	await _seconds(0.9)
	var idle_events2: Array = _events_since(idle_mark, "falls")
	_check(idle_events2.is_empty(), "D12: a second idle cycle is still silent (%d lines)" % idle_events2.size())
	var r_mark := Time.get_ticks_msec()
	await _tap(KEY_R)
	await _seconds(1.0)
	var r_events: Array = _events_since(r_mark, "falls")
	print("G526 REPLAY events=%d ids=%s" % [r_events.size(), str(r_events.map(func(e: Dictionary) -> String: return str(e.id) + ":" + str(e.status)))])
	if r_events.is_empty():
		print("G526 R_DEBUG busy=%s guide_time=%.2f" % [str(game._speech_busy()), game.guide_time])
	_check(not r_events.is_empty(), "D12: R still speaks the guide line when the child asks for it")

	# ======================= D14: Storysong Glade =============================
	_check(game.progress.story.has("star-planted"), "the fixture starts with the Star Seed already planted")
	game.progress.story.erase("star-words-arrive")
	game.progress.story.erase("story-words-arrive")
	game.progress.quests.erase("words-story")
	var words_mark := Time.get_ticks_msec()
	_check(await _travel_to("words"), "the probe travels into Storysong Glade")
	await _seconds(1.2)
	island = game.island
	var quest: IslandQuest = island.quest
	_check(quest != null and quest.kind == "story" and not quest.complete, "D14: the Glade story quest is live and unfinished")
	await _card_state("glade-load")
	_check(hud.guide_active, "D14: the Glade task card is drawn on load-in")
	_check(hud.guide_title == "Storysong Glade", "D14: card title reads 'Storysong Glade' (got '%s')" % hud.guide_title)
	_check(hud.guide_objective == "Find 3 story pages", "D14: the goal line is non-empty and plain ('%s')" % hud.guide_objective)
	_check(hud.guide_step == "Pages 0/3", "D14: live progress reads 'Pages 0/3' (got '%s')" % hud.guide_step)
	_check(hud.guide_arrow_enabled, "D14: the edge arrow is armed in the Glade")
	var first_page: String = QuestRules.next_story_page(quest.definition, quest.placed)
	var first_node: Node3D = quest.item_nodes.get(first_page)
	_check(is_instance_valid(first_node) and hud.guide_target.distance_to(first_node.global_position + Vector3.UP * 1.1) <= 0.35, "D14: the guide arrow targets the first page (%s)" % first_page)
	await _capture("526-glade-card")
	# The intro line can wait behind the zone arrival line, so give it time to play.
	# The Glade intro line is the quest's own arrival guide (chapter93-story-guide)
	# when the regional ending is live, and it can wait behind the lantern line.
	var words_events: Array = _events_since(words_mark, "", "chapter93-story-guide") + _events_since(words_mark, "", "story-words-arrive")
	var log_deadline := Time.get_ticks_msec() + 14000
	while words_events.is_empty() and Time.get_ticks_msec() < log_deadline:
		await _frames(4)
		words_events = _events_since(words_mark, "", "chapter93-story-guide") + _events_since(words_mark, "", "story-words-arrive")
	var all_words: Array = _events_since(words_mark, "", "")
	print("G526 GLADE_LOG entry_events=%d story_flag=%s recent=%s" % [words_events.size(), str(game.progress.story.has("story-words-arrive")), str(all_words.map(func(e: Dictionary) -> String: return str(e.zone) + "/" + str(e.id) + ":" + str(e.status)))])
	_check(not words_events.is_empty() and game.progress.story.has("story-words-arrive"), "D14: the narration log gets a Glade entry on entry (%s)" % str(words_events.map(func(e: Dictionary) -> String: return str(e.zone) + "/" + str(e.id))))
	# Page cue and readable card face at 8.5 m and 6.5 m.
	var sun_node: Node3D = quest.item_nodes.get("words-page-sun", first_node)
	_check(quest.item_nodes.has("words-page-sun"), "D14: the sun page is in the Glade")
	if is_instance_valid(sun_node):
		var cue_drawn := _visible_meshes(sun_node)
		var glyph: Sprite3D = null
		for child in sun_node.get_children():
			if child is Sprite3D:
				glyph = child
		var glyph_width: float = glyph.pixel_size * glyph.texture.get_width() if glyph != null and glyph.texture != null else 0.0
		var wisp: Node3D = sun_node.get_node_or_null("PageWisp")
		print("G526 PAGE_CUE meshes=%d depth=%s glyph_width=%.2f wisp=%s" % [cue_drawn, str(_all_depth_tested(sun_node)), glyph_width, str(wisp != null)])
		_check(cue_drawn >= 5, "D14: the page carries the ring and the three-orb wisp cue (%d meshes)" % cue_drawn)
		_check(wisp != null and _all_depth_tested(sun_node), "D14: the page cue depth-tests like any prop")
		_check(glyph_width >= 0.85, "D14: the page picture on its card face is %.2f m wide" % glyph_width)
		await _stand_first(Vector3(sun_node.global_position.x, 0, sun_node.global_position.z + 8.5), sun_node.global_position + Vector3(0, 1.05, 0))
		if glyph != null:
			var far_rect := _screen_rect(glyph.global_position, glyph_width * 0.5)
			print("G526 PAGE_FAR px=%.1f on_screen=%s at=%s" % [far_rect.px, str(far_rect.on_screen), str((far_rect.at as Vector2).round())])
			_check(far_rect.on_screen and float(far_rect.px) >= 45.0, "D14: the page picture reads from 8.5 m (%.0f px wide on screen)" % float(far_rect.px))
		await _capture("526-glade-page-8m")
		await _stand_first(Vector3(sun_node.global_position.x, 0, sun_node.global_position.z + 6.5), sun_node.global_position + Vector3(0, 1.05, 0))
		if glyph != null:
			var near_rect := _screen_rect(glyph.global_position, glyph_width * 0.5)
			print("G526 PAGE_NEAR px=%.1f on_screen=%s" % [near_rect.px, str(near_rect.on_screen)])
			_check(near_rect.on_screen and float(near_rect.px) >= 55.0, "D14: the page picture reads from 6.5 m (%.0f px wide on screen)" % float(near_rect.px))
		await _capture("526-glade-page-6m")
		# Prompt and pickup.
		await _stand_first(Vector3(sun_node.global_position.x, 0, sun_node.global_position.z + 2.6), sun_node.global_position + Vector3(0, 0.4, 0))
		var page_prompt: String = hud.prompt_text
		print("G526 PAGE_PROMPT text='%s'" % page_prompt)
		_check(page_prompt.contains("Click") and page_prompt.contains("pick up") and page_prompt.contains("page"), "D14: the page prompt names the button and the act ('%s')" % page_prompt)
		await _capture("526-glade-page-prompt")
		_aim_at(sun_node.global_position + Vector3(0, 0.35, 0))
		await _frames(8)
		explorer.aim.force_raycast_update()
		_check(explorer.aim.get_collider() is ZapTarget, "D14: the aim ray at the sun page hits its target")
		await _zap(0.3)
		await _frames(8)
		_check(quest.carrying == "words-page-sun", "D14: Click takes the sun page (carrying '%s')" % quest.carrying)
		await _card_state("glade-carry")
		_check(hud.guide_step == "Pages 1/3" and hud.guide_objective.begins_with("Carry the") and hud.guide_objective.contains("Story Stage"), "D14: the card moves on to carry the page to the Stage ('%s' / '%s')" % [hud.guide_objective, hud.guide_step])
		# Place it on the Story Stage.
		var stage_node: Node3D = quest.target_node
		await _stand_first(Vector3(stage_node.global_position.x, 0, stage_node.global_position.z + 4.2), stage_node.global_position + Vector3(0, 1.1, 0))
		var stage_prompt: String = hud.prompt_text
		print("G526 STAGE_PROMPT text='%s'" % stage_prompt)
		_check(stage_prompt.contains("Click") and stage_prompt.contains("place the") and stage_prompt.contains("page") and stage_prompt.contains("Story Stage"), "D14: the Stage prompt names the button and the page ('%s')" % stage_prompt)
		await _capture("526-glade-stage-prompt")
		_aim_at(stage_node.global_position + Vector3(0, 1.1, 0))
		await _frames(8)
		await _zap(0.4)
		await _frames(10)
		_check(quest.placed.has("words-page-sun") and quest.carrying.is_empty(), "D14: Click places the sun page on the Story Stage")
		await _card_state("glade-placed")
		_check(hud.guide_step == "Pages 1/3" and hud.guide_objective == "Find 3 story pages", "D14: after placing, the card reads Pages 1/3 and the plain goal ('%s' / '%s')" % [hud.guide_objective, hud.guide_step])
		var next_id: String = QuestRules.next_story_page(quest.definition, quest.placed)
		_check(quest.item_nodes.has(next_id) and hud.guide_target.distance_to((quest.item_nodes[next_id] as Node3D).global_position + Vector3.UP * 1.1) <= 0.35, "D14: the guide arrow moves to the next page (%s)" % next_id)
		await _capture("526-glade-after-place")

	# ======================= D5/D6: Sunbeam Meadow ============================
	_check(await _travel_to("meadow"), "the probe travels into Sunbeam Meadow")
	await _seconds(0.8)
	island = game.island
	_check(not game._carrying_seed(), "the fixture arrives in the Meadow with the Star Seed planted")
	await _card_state("meadow-arrival")
	_check(hud.guide_active, "D5: the Meadow task card is drawn on arrival")
	_check(hud.guide_title == "Sunbeam Meadow", "D5: card title reads 'Sunbeam Meadow' (got '%s')" % hud.guide_title)
	var next_land: String = game.progress.next_island()
	var star_line := "Starberries %d/%d" % [game.progress.stars.size(), game.catalog.star_order.size()]
	print("G526 MEADOW next_island=%s stars='%s'" % [next_land, star_line])
	_check(hud.guide_objective == "Visit %s" % str(game.catalog.zones[next_land].name), "D5: after planting, the goal names the next land ('%s')" % hud.guide_objective)
	_check(hud.guide_step == star_line, "D5: the card carries live progress ('%s', expected '%s')" % [hud.guide_step, star_line])
	_check(hud.guide_arrow_enabled, "D5: the Meadow edge arrow is armed")
	await _capture("526-meadow-card-arrival")
	# The 495 lands window keeps the original opening guide text.
	game.first_guide_lands_time = 10.0
	game._refresh_first_guide()
	await _frames(4)
	print("G526 MEADOW lands objective='%s' step='%s' opening='%s' open_step='%s'" % [hud.guide_objective, hud.guide_step, game.opening.guide_objective(), game.opening.guide_step_text()])
	_check(hud.guide_objective == game.opening.guide_objective() and hud.guide_step == game.opening.guide_step_text(), "D5/495: the open-lands window keeps the opening guide text ('%s' / '%s')" % [hud.guide_objective, hud.guide_step])
	game.first_guide_lands_time = 0.0
	game._refresh_first_guide()
	await _frames(4)
	# Carrying the Star Seed: card goal and counter.
	game.progress.story.erase("star-planted")
	game._refresh_status()
	await _frames(8)
	await _card_state("meadow-seed")
	_check(hud.guide_objective == "Plant the Star Seed at the Star Tree", "D5: carrying the Seed, the goal is to plant it ('%s')" % hud.guide_objective)
	_check(hud.guide_step == "Star Seed 1/1", "D5: carrying the Seed, the counter reads 'Star Seed 1/1' (got '%s')" % hud.guide_step)
	var seed_pos: Vector3 = game.star_reward.global_position
	_check(hud.guide_target.distance_to(seed_pos + Vector3.UP * 0.8) <= 0.15 and hud.guide_arrow_enabled, "D5: the arrow points at the Star Seed plant spot")
	await _capture("526-meadow-card-seed")
	# D6: prompt at the plant spot, with the blaster and with the whisk.
	if explorer.using_whisk:
		await _tap(KEY_Q)
		await _frames(3)
	await _stand_first(Vector3(seed_pos.x, 0, seed_pos.z + 2.5), seed_pos + Vector3(0, 0.3, 0))
	var plant_prompt: String = hud.prompt_text
	print("G526 PLANT_PROMPT text='%s' reward_at=%s" % [plant_prompt, str(seed_pos.snapped(Vector3(0.01, 0.01, 0.01)))])
	_check(plant_prompt.contains("Click") and plant_prompt.contains("plant the Star Seed"), "D6: the plant spot has a named prompt ('%s')" % plant_prompt)
	await _capture("526-meadow-plant-prompt")
	await _tap(KEY_Q)
	await _seconds(0.3)
	_check(explorer.using_whisk, "D6: Q brings out the Leafwhisk")
	var whisk_prompt: String = hud.prompt_text
	print("G526 PLANT_WHISK_PROMPT text='%s' using_whisk=%s rose=%s" % [whisk_prompt, str(explorer.using_whisk), str(is_instance_valid(game.star_reward) and game.star_reward.visible)])
	if not whisk_prompt.contains("Stow the Leafwhisk"):
		game._update_prompt()
		print("G526 PLANT_WHISK_RETRY text='%s'" % hud.prompt_text)
		whisk_prompt = hud.prompt_text
	_check(whisk_prompt.contains("Stow the Leafwhisk") and whisk_prompt.contains("plant the Star Seed"), "D6: with the whisk out, the prompt says to stow it first ('%s')" % whisk_prompt)
	# Wait for a clear voice channel so the reply caption is logged at once.
	for i in 80:
		if not game.voice.playing:
			break
		await _frames(1)
	var whisk_mark := Time.get_ticks_msec()
	_aim_at(seed_pos + Vector3(0, 0.3, 0))
	await _frames(8)
	await _zap(0.3)
	await _seconds(0.6)
	var whisk_events: Array = _events_since(whisk_mark, "meadow", "Starbolt")
	print("G526 PLANT_WHISK events=%d has_planted=%s" % [whisk_events.size(), str(game.progress.story.has("star-planted"))])
	_check(not game.progress.story.has("star-planted"), "D6: a Leafwhisk swing does not plant the Seed (the blaster still plants it)")
	_check(not whisk_events.is_empty(), "D6: the whisk swing at the plant spot is answered ('The Star Seed needs the Starbolt')")
	await _capture("526-meadow-whisk-answer")
	# Back to the blaster: the prompt and the plant work.
	await _tap(KEY_Q)
	await _frames(4)
	_check(not explorer.using_whisk, "D6: Q switches back to the Starbolt")
	await _stand_first(Vector3(seed_pos.x, 0, seed_pos.z + 2.5), seed_pos + Vector3(0, 0.3, 0))
	_check(hud.prompt_text.contains("Click") and hud.prompt_text.contains("plant the Star Seed"), "D6: with the blaster out, the prompt reads 'Click  plant the Star Seed' ('%s')" % hud.prompt_text)
	_aim_at(seed_pos + Vector3(0, 0.3, 0))
	await _frames(8)
	explorer.aim.force_raycast_update()
	print("G526 PLANT_AIM target=%s" % str(explorer.aim.get_collider()))
	await _zap(0.4)
	await _seconds(0.3)
	_check(game.progress.story.has("star-planted"), "D6: Click with the Starbolt plants the Star Seed")
	await _frames(20)
	await _card_state("meadow-after-plant")
	_check(hud.guide_objective == "Visit %s" % str(game.catalog.zones[next_land].name), "D5: after planting, the card goal is the next land ('%s')" % hud.guide_objective)
	_check(hud.guide_step == star_line, "D5: after planting, the counter reads '%s' ('%s')" % [star_line, hud.guide_step])
	await _capture("526-meadow-card-after-plant")

	# ======================= D8/D9: Grove Sun Arch ============================
	game.progress.quests.erase("grove-lost-letters")
	game.progress.quest_items.erase("grove-letter-s")
	game.progress.quest_items.erase("grove-letter-u")
	game.progress.quest_items.erase("grove-letter-n")
	game.progress.story.erase("rescue-grove-letter-s")
	game.progress.story.erase("rescue-grove-letter-u")
	game.progress.story.erase("rescue-grove-letter-n")
	print("G526 GROVE_CLEAN items=%s rescue_u=%s rescue_s=%s" % [str(game.progress.quest_items.keys()), str(game.progress.story.has("rescue-grove-letter-u")), str(game.progress.story.has("rescue-grove-letter-s"))])
	_check(await _travel_to("grove"), "the probe travels into Letterleaf Grove")
	await _seconds(0.8)
	island = game.island
	grove_lines.clear()
	island.narrated.connect(func(line: Array) -> void: grove_lines.append(str(line[1]) if line.size() > 1 else str(line)))
	var gquest: IslandQuest = island.quest
	var story: GroveStory = island.grove_story
	_check(gquest != null and story != null and gquest.kind == "letters" and not gquest.complete, "D8: the Grove letter quest starts unfinished")
	# Carry S (the real pickup path) and stand at the next sleeping Letterling.
	gquest._take_item("grove-letter-s", true)
	await _frames(4)
	var check_id := "grove-letter-u" if not bool(story.entries["grove-letter-u"].get("done", false)) else "grove-letter-n"
	print("G526 GROVE_CARRY carrying=%s check=%s done=%s" % [gquest.carrying, check_id, str(story.entries.keys().map(func(k: String) -> String: return k + ":" + str(story.entries[k].get("done"))))])
	var u_node: Node3D = story.entries[check_id].node
	await _stand_first(Vector3(u_node.global_position.x, 0, u_node.global_position.z + 4.0), u_node.global_position + Vector3(0, 0.4, 0))
	var d8_prompt: String = hud.prompt_text
	print("G526 D8_PROMPT text='%s'" % d8_prompt)
	_check(d8_prompt.contains("Place the letter S in the Sun Arch first"), "D8: with S carried, the prompt names what is missing ('%s')" % d8_prompt)
	_check(not d8_prompt.contains("Find the letter S"), "D8: the old 'Find the letter S first' wording is gone")
	await _capture("526-grove-carry-s-prompt")
	await _wait_quiet(30.0)
	print("G526 D8_DEBUG entries=%s done_u=%s done_s=%s ordered=%s story_quest=%s" % [str(story.entries.keys()), str(story.entries["grove-letter-u"].get("done")), str(story.entries["grove-letter-s"].get("done")), str(gquest.definition.get("ordered")), str(is_instance_valid(story.quest))])
	grove_lines.clear()
	await _tap(KEY_R)
	await _seconds(1.0)
	var d8_listen := " ".join(grove_lines)
	var d8_gap := Vector2(explorer.position.x - u_node.global_position.x, explorer.position.z - u_node.global_position.z).length()
	print("G526 D8_LISTEN lines='%s' gap=%.2f carrying=%s nearest_lesson=%s busy=%s r_events=%s" % [d8_listen, d8_gap, gquest.carrying, str(island.nearest_lesson(explorer.position) != null), str(game._speech_busy()), str(_events_since(Time.get_ticks_msec() - 1500, "", "").map(func(e: Dictionary) -> String: return str(e.zone) + "/" + str(e.id) + ":" + str(e.status)))])
	if d8_listen.is_empty():
		grove_lines.clear()
		var listen_ok: bool = story.listen(explorer.position)
		await _frames(2)
		print("G526 D8_LISTEN_DIRECT ok=%s lines='%s'" % [str(listen_ok), " ".join(grove_lines)])
		d8_listen = " ".join(grove_lines)
	_check(d8_listen.contains("Place the letter S in the Sun Arch first") and not d8_listen.contains("Find the letter S first"), "D8: Listen beside U says to place S in the Sun Arch first ('%s')" % d8_listen)
	# D9: no scatter tree stands in the south aisle to the Sun Arch.
	var arch_node: Node3D = gquest.target_node
	var aisle_trees: Array = []
	var nearest_tree := 999.0
	for body in island.find_children("*", "StaticBody3D", true, false):
		var n: Node3D = body
		if not (n.collision_layer & 1):
			continue
		var tall := 0.0
		var radius := 0.0
		for c in n.find_children("*", "CollisionShape3D", true, false):
			var cs: CollisionShape3D = c
			if cs.shape is CylinderShape3D:
				tall = maxf(tall, cs.global_position.y + (cs.shape as CylinderShape3D).height * 0.5)
				radius = maxf(radius, (cs.shape as CylinderShape3D).radius)
		if tall < 3.6 or radius < 0.3 or radius > 0.9:
			continue
		var in_aisle: bool = absf(n.global_position.x) < 5.6 and n.global_position.z > 16.5 and n.global_position.z < 33.5
		if in_aisle:
			aisle_trees.append(str(n.global_position.snapped(Vector3(0.1, 0.1, 0.1))))
		nearest_tree = minf(nearest_tree, Vector2(n.global_position.x, n.global_position.z - 25.0).length())
	print("G526 D9_TREES aisle=%d nearest_south_frame=%.2f list=%s" % [aisle_trees.size(), nearest_tree, str(aisle_trees)])
	_check(aisle_trees.is_empty(), "D9: no tree stands in the Grove's south aisle to the Sun Arch (%s)" % str(aisle_trees))
	# Sockets and arch are in clear view (no collider on the ray) from five south stands.
	var socket := arch_node.global_position + Vector3(1.8, 1.5, 0.0)
	var blocked_from: Array = []
	for stand in [Vector2(0, 26), Vector2(3, 26), Vector2(-3, 26), Vector2(0, 30), Vector2(4.5, 23)]:
		var eye := Vector3(stand.x, island._ground_at(stand.x, stand.y) + 1.5, stand.y)
		var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(eye, socket, 1)
		var hit: Dictionary = island.get_world_3d().direct_space_state.intersect_ray(ray)
		if not hit.is_empty() and hit.collider is StaticBody3D and not (hit.collider as Node).is_in_group("island_solid"):
			var col: Node = hit.collider
			if String(col.name).begins_with("@"):
				blocked_from.append([str(stand), str(hit.position.snapped(Vector3(0.1, 0.1, 0.1)))])
	print("G526 D9_RAYS blocked=%s" % str(blocked_from))
	_check(blocked_from.is_empty(), "D9: the Sun Arch sockets answer the ray from every south approach stand (%s)" % str(blocked_from))
	await _stand_first(Vector3(0, 0, 28.5), arch_node.global_position + Vector3(0, 2.2, 0))
	var arch_rect := _screen_rect(arch_node.global_position + Vector3(0, 2.2, 0), 0.5)
	_check(arch_rect.on_screen, "D9: the Sun Arch is on screen from the south path")
	await _capture("526-grove-south-arch")
	await _stand_first(Vector3(3.2, 0, 26.0), arch_node.global_position + Vector3(0, 2.2, 0))
	await _capture("526-grove-south-east-arch")
	print("G526 DONE checks=%d failures=%d" % [checks, errors])
	_complete()
