class_name QaNewBeats
extends QaFirstFive
## Packaged Grove/Peaks character-beat route. The first-five route stops before
## the Grove arch; this one seeds only the already-reviewed opening/gate flags,
## then walks through the real arches, reaches Bramble Puff and Snow Puff by
## walking, aims with injected mouse motion and presses E. Each page is checked
## for one payout, written to disk, rebuilt from the disk load, and zapped again
## to prove no second payout.
##
##   StarlightHollow.exe --qa-new-beats --qa-out=<folder> --data-root=<folder>
##
## This is a QA fixture for navigation only: the opening beams and the earlier
## zone stars are set so the route does not repeat the first-five campaign. The
## beats, walking, aiming, E, page ledger and save are the real product path.

var grove_page := ""
var peaks_page := ""
var grove_reloaded := false
var peaks_reloaded := false
var grove_no_replay := false
var peaks_no_replay := false


func _ready() -> void:
	super._ready()
	phase = "new-beats"
	report_file = "new_beats.json"
	route_budget = 420.0
	input_evidence_check = "The route reached both Grove and Peaks beats with injected mouse and W input, with no fallback path"
	# The packaged first-five route has a warm shader cache from earlier runs;
	# this route's first boot on a cold machine can spend longer in the covered
	# first-view warmup. Wait for the real handoff rather than mistaking a slow
	# warmup for a lost control state.
	control_timeout = 180.0
	focus_window = true
	# This route's job is content coverage across three islands. Its frame report
	# is still written and printed, but the 75 fps first-five gate stays owned by
	# that route; a cross-island load slice must not weaken it.
	performance_gate = false
	# The first-five route's PNG spike grab is a single-frame diagnostic, but on
	# this cross-island slice it would land on a load transition and block for
	# seconds. Keep the frame ledger; skip the screenshot.
	capture_spikes = false


func _route() -> void:
	await _prepare_route()
	if not await _route_zone("grove"):
		return
	if not await _return_to_meadow():
		return
	if not await _route_zone("peaks"):
		return
	_stage("route_complete")


func _prepare_route() -> void:
	# A navigation fixture, not a claim that a child skips the opening. The
	# first-five route already owns the cold open and the three sunbeams.
	for beam: String in ["meadow-sunbeam-mossy", "meadow-sunbeam-trail", "meadow-sunbeam-root"]:
		if not game.progress.discoveries.has(beam):
			game.opening.collect(beam)
	game._set_opening_visibility()
	# Peaks opens after the earlier stars. Seed only those gates; no beat page,
	# lesson solved flag or reward is seeded.
	game.progress.stars["grove"] = true
	game.progress.stars["falls"] = true
	game.island.refresh_portals()
	await _frames(12)


func _route_zone(zone: String) -> bool:
	_stage(zone + "_arch")
	if not await _walk_arch(zone):
		return false
	_stage(zone + "_beat")
	var beat = game.island.get("character_beat")
	_check(beat != null, "The packaged %s island builds its character beat" % zone)
	if beat == null:
		return false
	var page_id := str(beat.page_id)
	_check(not page_id.is_empty(), "The packaged %s beat owns a Story page id" % zone)
	if page_id.is_empty():
		return false
	var approach: Vector3 = beat.to_global(Vector3(0, 0, 4.2))
	if not await _walk_checked(approach, 1.0, 55.0, "walk into the %s resident's own space" % zone):
		return false
	# The walking helper ends facing the destination. Turn and pitch through the
	# ordinary look chain, then press the real E key.
	await _turn_to(beat.target.global_position, 0.08)
	await _pitch_to(beat.target.global_position)
	await _frames(3)
	await _zap_at(beat.target.global_position)
	await _frames(12)
	var earned: bool = game.progress.story_pages.has(page_id)
	_check(earned, "The packaged %s beat pays its Story page" % zone)
	if not earned:
		return false
	if zone == "grove":
		grove_page = page_id
	else:
		peaks_page = page_id
	var paid_count: int = int(game.progress.story_pages.size())
	await _zap_at(beat.target.global_position)
	await _frames(12)
	var no_replay: bool = game.progress.story_pages.size() == paid_count
	_check(no_replay, "The packaged %s beat does not pay twice" % zone)
	if zone == "grove":
		grove_no_replay = no_replay
	else:
		peaks_no_replay = no_replay

	game.progress.write()
	await _frames(4)
	var loaded := AdventureSave.new(game.catalog, game.save_base)
	var on_disk: bool = loaded.story_pages.has(page_id)
	_check(on_disk, "The packaged %s page is in the disk save" % zone)
	if not on_disk:
		return false
	# Re-own the game with the disk object, rebuild the island, and prove the
	# beat is earned without replaying it. This is the same load path the game
	# uses on a fresh boot; no direct node visibility is being asserted.
	game.progress = loaded
	# AdventureSave re-validates a saved star against every station requirement,
	# so a fixture-only star is dropped when the disk object is rebuilt. Re-seed
	# the two gate stars after the load; the route is still proving the beat page
	# and payout, not claiming the campaign was completed.
	_seed_gate_stars()
	if is_instance_valid(game.hud):
		game.hud.save = loaded
	game._travel(zone)
	await _seconds(1.4)
	var rebuilt = game.island.get("character_beat")
	var restored: bool = rebuilt != null and bool(rebuilt.earned) and game.progress.story_pages.has(page_id)
	_check(restored, "The packaged %s beat restores from the disk save" % zone)
	if zone == "grove":
		grove_reloaded = restored
	else:
		peaks_reloaded = restored
	if restored and rebuilt != null:
		var pages_after_load: int = int(game.progress.story_pages.size())
		await _zap_at(rebuilt.target.global_position)
		await _frames(10)
		_check(game.progress.story_pages.size() == pages_after_load,
			"The reloaded %s beat still pays no second page" % zone)
	route_details[zone + "_page"] = page_id
	route_details[zone + "_restored"] = restored
	if zone == "grove":
		grove_page = page_id
	else:
		peaks_page = page_id
	return restored


func _seed_gate_stars() -> void:
	game.progress.stars["grove"] = true
	game.progress.stars["falls"] = true
	if is_instance_valid(game.island):
		game.island.refresh_portals()


func _walk_arch(destination: String) -> bool:
	var portal: Node3D = null
	for candidate: Node3D in game.island.portals:
		if str(candidate.get_meta("destination", "")) == destination:
			portal = candidate
			break
	_check(portal != null, "The packaged island has an arch to %s" % destination)
	if portal == null:
		return false
	_check(not bool(portal.get_meta("locked", true)), "The packaged arch to %s is open" % destination)
	if bool(portal.get_meta("locked", true)):
		return false
	# Walk to a point 3.2 m on the player's side of the arch, outside the 2.35 m
	# travel trigger. Walking to the portal centre can cross the trigger while
	# `_walk_to` is still steering at the old island's coordinates; the island
	# then changes under the helper and the helper reports a false miss even
	# though travel succeeded. Approach, then take the last two steps forward and
	# watch the real island transition.
	var toward := explorer.global_position - portal.global_position
	toward.y = 0.0
	if toward.length_squared() < 0.01:
		toward = Vector3(0, 0, -1)
	var approach: Vector3 = portal.global_position + toward.normalized() * 3.2
	if not await _walk_to(approach, 0.9, 80.0):
		_check(false, "The route walks to the %s arch" % destination)
		return false
	await _turn_to(portal.global_position, 0.10)
	_key(KEY_W, true)
	for i in 180:
		if game.island.id == destination:
			break
		await _frames(1)
	_key(KEY_W, false)
	Input.action_release("forward")
	await _frames(6)
	_check(game.island.id == destination, "The packaged route walks through the arch to %s" % destination)
	return game.island.id == destination


func _return_to_meadow() -> bool:
	return await _walk_arch("meadow")


func _finish() -> void:
	route_details["grove_page"] = grove_page
	route_details["peaks_page"] = peaks_page
	route_details["grove_reloaded"] = grove_reloaded
	route_details["peaks_reloaded"] = peaks_reloaded
	route_details["grove_no_replay"] = grove_no_replay
	route_details["peaks_no_replay"] = peaks_no_replay
	super._finish()
