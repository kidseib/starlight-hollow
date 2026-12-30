extends "res://tools/qa/qa_base.gd"

## Piece 429: close the three small hint/prompt defects from the 387 audit §5.
##
##   1. A wind prop moving must clear only the wind/puff hint, not the sail/glide
##      hint that shares the HUD hint slot.
##   2. A zone change must clear the old zone's hint, and must not clear a hint
##      the new zone raises after arrival.
##   3. The crouch prompt must be hidden while the travel veil owns the hands
##      (the same `_find_hands_owned()` check the find prompts use).
##
## Run:
##   Godot --headless --path godot --audio-driver Dummy --qa-no-focus-pause \
##     --script res://tools/qa/qa_429_hint_prompt.gd
##
## Seeded state, stated plainly:
##   - The probe moves the explorer's transform to the Meadow crouch pickup and
##     the wind anchors (normal play walks there).
##   - Zone travel calls `_request_travel("grove")`, the same method the portal
##     tick calls; the portal approach/opening gate is not walked.
##   - The sail hint is raised by `explorer.glide_hint.emit()`, the signal the
##     real fall emits, so the fall itself is not re-driven here.
##   - Headless `_raise_travel_veil()` returns early by design, so the probe
##     builds the same ColorRect + EntryBeat pair under the HUD to make
##     `entry_beat` valid during the crouch-prompt check.

const ENTRY_BEAT := preload("res://world/entry_beat.gd")
const WIND_HINT := "Puff the wind here"
const SAIL_HINT := "Hold jump to glide on a leaf"
const CROUCH_HINT := "Duck under"

var moved_kinds: Array[String] = []


func _on_moved(kind: String) -> void:
	moved_kinds.append(kind)


func _crouch_pickup() -> Dictionary:
	if not is_instance_valid(game.island) or not is_instance_valid(game.island.fun_pass):
		return {}
	for item: Dictionary in game.island.fun_pass.pickups:
		if not bool(item.get("crouch_only", false)) or bool(item.get("taken", false)):
			continue
		var node := item.get("node") as Node3D
		if is_instance_valid(node):
			return item
	return {}


func _scenario() -> void:
	await _skip_cinematic()
	await _wait_control()
	_check(explorer.active, "The child is in control after the opening")

	# --- 3. Crouch prompt behind the travel veil ---------------------------
	var crouch := _crouch_pickup()
	_check(not crouch.is_empty(), "The Meadow has an untaken crouch pickup")
	if not crouch.is_empty():
		var pickup_node := crouch.get("node") as Node3D
		explorer.global_position = pickup_node.global_position + Vector3(0.0, 0.15, 0.0)
		await _frames(2)
		game._update_prompt()
		_check(str(game.hud.prompt_text).contains(CROUCH_HINT),
			"The crouch prompt shows beside the pickup with no veil")
		# Headless `_raise_travel_veil()` returns early; build the same pair the
		# real veil creates in meadow.gd:2834-2841.
		var veil := ColorRect.new()
		veil.name = "Qa429TravelVeil"
		veil.color = Color("#111321")
		veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		veil.z_index = 1000
		game.hud.add_child(veil)
		var beat: Control = ENTRY_BEAT.new()
		beat.name = "EntryBeat"
		veil.add_child(beat)
		game.travel_veil = veil
		game.entry_beat = beat
		game._update_prompt()
		_check(not str(game.hud.prompt_text).contains(CROUCH_HINT),
			"The travel veil hides the crouch prompt")
		game._lower_travel_veil()
		await _frames(2)
		game._update_prompt()
		_check(str(game.hud.prompt_text).contains(CROUCH_HINT),
			"The crouch prompt returns after the veil lowers")

	# --- 1/2. Wind hint, travel clear, new-zone hint ------------------------
	var wind = game.wind_uses
	_check(is_instance_valid(wind) and str(wind.zone_id) == "meadow",
		"The Meadow wind use is built")
	if is_instance_valid(wind):
		explorer.global_position = wind.anchor + Vector3(0.0, 0.6, 0.0)
		var wind_hint_seen := false
		for i in 120:
			await physics_frame
			if str(game.hud.hint_text).contains(WIND_HINT):
				wind_hint_seen = true
				break
		_check(wind_hint_seen, "Standing near the wind anchor shows the wind hint through use_in_sight")

	# --- 2. Zone travel clears the old hint; the new zone can still hint ----
	var hint_before_travel := str(game.hud.hint_text)
	_check(hint_before_travel.contains(WIND_HINT), "A wind hint is up before zone travel")
	game._request_travel("grove")
	var zone_changed := false
	for i in 1200:
		await physics_frame
		if is_instance_valid(game.island) and str(game.island.id) == "grove" and not bool(game.travel_queued):
			zone_changed = true
			break
	_check(zone_changed, "The real travel path changes the zone to grove")
	await _frames(2)
	_check(hint_before_travel.contains(WIND_HINT) and str(game.hud.hint_text) == "",
		"Zone travel clears the hint from the old zone (before=[%s] after=[%s])" % [
			hint_before_travel, str(game.hud.hint_text),
		])

	var grove_wind = game.wind_uses
	_check(is_instance_valid(grove_wind) and str(grove_wind.zone_id) == "grove",
		"The Grove wind use is built after arrival")
	if is_instance_valid(grove_wind):
		explorer.global_position = grove_wind.anchor + Vector3(0.0, 0.6, 0.0)
		var new_hint_seen := false
		for i in 120:
			await physics_frame
			if bool(grove_wind.hinted) and str(game.hud.hint_text).contains(WIND_HINT):
				new_hint_seen = true
				break
		_check(new_hint_seen, "The new zone's wind hint still shows after arrival")

		# Move the Grove authored wind prop: its own wind hint clears.
		if not grove_wind.authored_moved.is_connected(_on_moved):
			grove_wind.authored_moved.connect(_on_moved)
		moved_kinds.clear()
		var grove_puff: bool = bool(grove_wind.authored.puff_hit(Vector3.ZERO, 1.0))
		await _frames(2)
		_check(grove_puff and moved_kinds.has("pinwheel"), "The Grove pinwheel puff emits authored_moved")
		_check(str(game.hud.hint_text) == "", "The wind hint clears when the Grove prop moves")

		# The sail/glide hint shares the slot; another wind prop move must keep it.
		explorer.glide_hint.emit()
		await _frames(1)
		_check(str(game.hud.hint_text).contains(SAIL_HINT), "The sail/glide hint is in the shared hint slot")
		var loose: WindProp = null
		for prop in grove_wind.props:
			var candidate := prop as WindProp
			if is_instance_valid(candidate) and candidate.kind == WindProp.PINWHEEL and not candidate.solved:
				loose = candidate
				break
		_check(loose != null, "The Grove has an unsolved loose pinwheel to move")
		if loose != null:
			moved_kinds.clear()
			var loose_puff: bool = bool(loose.puff_hit(Vector3.ZERO, 1.0))
			await _frames(2)
			_check(loose_puff and moved_kinds.has("pinwheel"), "The loose pinwheel moves and emits authored_moved")
			_check(str(game.hud.hint_text).contains(SAIL_HINT),
				"Moving a wind prop keeps the unrelated sail/glide hint")

	_complete()
