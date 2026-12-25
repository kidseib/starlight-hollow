# Piece 594 guard (item 10, wrong-pad feedback on Peaks):
#   578 walk: stepping on the wrong Remembering Stone in Pattern Peaks showed
#   "Almost! Try once more." only — no clue which stone or what order.
#   This guard boots Peaks (pattern quest open), steps onto the wrong stone
#   (sequence[1], the star stone) with the real explorer body, and requires:
#     - the pattern does not advance and the trail stays hidden;
#     - the song phrase replays on the board (pattern_preview >= 0, the shown
#       step moves through the phrase);
#     - the caption says the hint that points at the glowing picture
#       ("The stones can wait. Try the picture that is glowing on the board.")
#       and never shows the bare "Almost! Try once more.";
#     - the quest's Honey line is not the bare retry line;
#     - the next plate on the board is the lit/next one.
#   qa.ps1 -Out build/qa/594/peaks_wrong_pad -Scenario tools/qa/qa_594_peaks_wrong_pad.gd
extends "res://tools/qa/qa_base.gd"

const PEAKS_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[\"meadow:9\",\"meadow:1\",\"meadow:4\",\"meadow:10\",\"meadow:16\"],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[\"peaks\",\"cove\",\"grove\"],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"dev\",\"quest_items\":[],\"quests\":[],\"return_lights\":[],\"revision\":40,\"shards\":[],\"solved\":[],\"stars\":[],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"star-lantern-lit\",\"star-planted\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"peaks\"}"


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(PEAKS_SAVE)
	f.close()


func _wait_veil() -> void:
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			return
		await _frames(1)


func _scenario() -> void:
	await _skip_cinematic()
	await _wait_veil()
	await _seconds(0.5)
	_ensure_playing()
	game.hud.captions_enabled = true
	await _frames(8)
	var quest: IslandQuest = game.island.quest
	_check(game.island.id == "peaks" and quest != null and quest.kind == "pattern",
		"594 peaks: the Peaks Remembering Stones quest is loaded (zone=%s kind=%s)" % [game.island.id, str(quest.kind) if quest != null else "null"])
	if quest == null or quest.kind != "pattern":
		_complete()
		return
	var lines: Array = []
	var honey_lines: Array = []
	quest.narrated.connect(func(line: Array) -> void: lines.append(line))
	quest.honey_line.connect(func(line: Array) -> void: honey_lines.append(line))
	# A quiet channel and an awake Honey, so the wrong-pad answer is the caption read.
	game._cancel_narration("qa594")
	game.hud.caption_time = 0.0
	game.hud.caption.text = ""
	if is_instance_valid(game.island.honey):
		game.island.honey.cooldown = 0.0
	await _frames(8)
	var sequence: Array = quest.definition.sequence
	var wrong_id: String = str(sequence[1])
	var pad: Node3D = quest.item_nodes[wrong_id]
	# Stand on the wrong stone with the real body so the Area3D fires.
	explorer.global_position = pad.global_position + Vector3(0, 0.3, 0)
	explorer.velocity = Vector3.ZERO
	var captions_seen: Array[String] = []
	var shown_steps: Array[int] = []
	var preview_seen := -1.0
	for i in 150:
		await physics_frame
		var c: String = str(game.hud.caption.text)
		if not c.is_empty() and (captions_seen.is_empty() or captions_seen[-1] != c):
			captions_seen.append(c)
		if quest.pattern_preview >= 0.0:
			preview_seen = maxf(preview_seen, quest.pattern_preview)
		if quest.pattern_shown_step >= 0 and (shown_steps.is_empty() or shown_steps[-1] != quest.pattern_shown_step):
			shown_steps.append(quest.pattern_shown_step)
	var hint_text := "The stones can wait. Try the picture that is glowing on the board."
	var honey_clips: Array = []
	for line: Array in honey_lines:
		honey_clips.append(str(line[0]) if line.size() > 0 else "")
	var line_clips: Array = []
	for line: Array in lines:
		line_clips.append(str(line[0]) if line.size() > 0 else "")
	print("P594 WRONG id=%s sequence=%d activated=%s preview=%.2f max_preview=%.2f shown_steps=%s lines=%s honey=%s captions=%s" % [
		wrong_id, quest.sequence_index, str(quest.activated.keys()), quest.pattern_preview, preview_seen,
		str(shown_steps), str(line_clips), str(honey_clips), str(captions_seen),
	])
	_check(quest.activated.is_empty() and quest.sequence_index == 0,
		"594 peaks: a wrong stone never advances the pattern (sequence=%d activated=%s)" % [quest.sequence_index, str(quest.activated.keys())])
	_check(not quest.pattern_trail.visible, "594 peaks: a wrong stone does not open the singing trail")
	_check(preview_seen >= 0.0,
		"594 peaks: a wrong stone replays the song phrase on the board (old: no replay, pattern_preview %.2f)" % preview_seen)
	_check(shown_steps.size() >= 2,
		"594 peaks: the replayed phrase steps through the board plates (shown steps %s)" % str(shown_steps))
	_check(line_clips.has("chapter92-peaks-hint"),
		"594 peaks: the quest answers with the hint line that points at the glowing picture (%s)" % str(line_clips))
	_check(not honey_clips.has("encourage-eda25cda"),
		"594 peaks: the Honey line is not the bare 'Almost! Try once more.' retry clip (%s)" % str(honey_clips))
	var caption_has_hint := false
	var caption_has_retry := false
	for c: String in captions_seen:
		if c.contains("glowing on the board"):
			caption_has_hint = true
		if c.contains("Almost! Try once more."):
			caption_has_retry = true
	_check(caption_has_hint,
		"594 peaks: the caption points at the glowing picture ('%s'); seen %s" % [hint_text, str(captions_seen)])
	_check(not caption_has_retry,
		"594 peaks: the caption never shows the bare 'Almost! Try once more.' (seen %s)" % str(captions_seen))
	var next_plate: MeshInstance3D = quest.pattern_plates[quest.sequence_index]
	_check(next_plate.material_override == quest.pattern_next,
		"594 peaks: the next plate on the board is the lit next one")
	_complete()
