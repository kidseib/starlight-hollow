# Piece 533 guard: the lantern-pattern stone names (D21) and the readable step-stone
# word cards (D22).
#   D21  Every word card on a station choice must be the word its key names, every
#        answer key must exist on its station, and a station's pattern glyphs must
#        read as its answers in order. The lantern pattern reads moon, star, moth in
#        the prompt, the hint, the pattern card, the three stones and the answers.
#   D22  Each step stone's picture sits in front of the stone's bulge, so the whole
#        word card shows (not the middle letters hidden).
#   qa.ps1 -Out build/qa/533/guard -Scenario tools/qa/qa_533_stone_names.gd
# The fixture is the 525 Falls save; the probe only travels to Lantern Hollow to
# inspect the built lantern-pattern station.
extends "res://tools/qa/qa_base.gd"

const SAVE_525 := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[\"falls-mill-sluice\"],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[\"grove-letter-s\",\"grove-letter-u\",\"grove-letter-n\",\"falls-paddle-one\",\"falls-paddle-two\",\"falls-paddle-three\"],\"quests\":[\"grove-lost-letters\",\"falls-wheel-repair\"],\"return_lights\":[],\"revision\":83,\"shards\":[],\"solved\":[],\"stars\":[\"grove\"],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"rescue-grove-letter-u\",\"rescue-grove-letter-n\",\"star-shard\",\"star-planted\",\"story-falls-arrive\",\"wick-honey\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"falls\"}"

## Word card glyphs as the glyph sheets draw them (page index = glyph / 64, cell =
## glyph % 64, 8 x 8 tiles of 192 px). 35 moss, 36 milk, 37 mud are on page 0;
## 168 moon and 169 moth are on page 2.
const WORD_GLYPHS := {35: "moss", 36: "milk", 37: "mud", 168: "moon", 169: "moth"}
## Star picture cards (no word card for "star" exists on the sheets). 70 is the
## star card the Pattern Peaks "star" choices and PuzzleVariety.SHAPE_GLYPHS use.
const STAR_GLYPHS := [4, 14, 15, 16, 70, 71]
const WORD_FOR_GLYPH := {35: "moss", 36: "milk", 37: "mud", 168: "moon", 169: "moth", 70: "star"}
const LANTERN_ID := "hollow-lantern-pattern"
const LANTERN_PROMPT := "The lanterns wake in a pattern: moon, star, moth. Step the three stones in that order."
const LANTERN_HINT := "Moon first, then star, then moth. Watch the lanterns with me."
const LANTERN_ANSWERS := ["moon", "star", "moth"]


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


func _glyph_region(index: int) -> Rect2:
	@warning_ignore("integer_division")
	var page := index / 64
	var cell := index % 64
	@warning_ignore("integer_division")
	return Rect2(cell % 8 * 192, cell / 8 * 192, 192, 192)


func _scan_catalogue() -> void:
	var word_choices := 0
	var answers_checked := 0
	var pattern_items := 0
	var sequences := 0
	var mismatches: Array = []
	for zone_id: String in game.catalog.zones:
		var zone: Dictionary = game.catalog.zones[zone_id]
		for group in ["stations", "puzzles"]:
			for entry: Dictionary in zone.get(group, []):
				var entry_id := str(entry.get("id", "?"))
				var choices: Array = entry.get("choices", [])
				var glyph_to_key := {}
				var keys := {}
				for choice: Dictionary in choices:
					var key := str(choice.get("key", ""))
					var glyph := int(choice.get("glyph", -1))
					keys[key] = true
					if not glyph_to_key.has(glyph):
						glyph_to_key[glyph] = []
					(glyph_to_key[glyph] as Array).append(key)
					# A choice that uses a word-card glyph must be keyed by the word the
					# card shows. (A key like "moon" on a Peaks shape lesson uses the
					# crescent picture card, not the word card, so the glyph leads.)
					if WORD_GLYPHS.has(glyph):
						word_choices += 1
						if str(WORD_GLYPHS[glyph]) != key:
							mismatches.append("%s/%s choice '%s' shows glyph %d, which reads '%s'" % [zone_id, entry_id, key, glyph, str(WORD_GLYPHS[glyph])])
				var answers: Array = entry.get("answers", [])
				for answer in answers:
					answers_checked += 1
					if not keys.has(str(answer)):
						mismatches.append("%s/%s answer '%s' has no choice" % [zone_id, entry_id, str(answer)])
				var pattern: Array = entry.get("pattern", [])
				if pattern.is_empty():
					continue
				var pattern_keys: Array = []
				var all_in_choices := true
				for item in pattern:
					pattern_items += 1
					var glyph := int(item)
					if not glyph_to_key.has(glyph):
						all_in_choices = false
						pattern_keys.append("")
					else:
						pattern_keys.append(str((glyph_to_key[glyph] as Array)[0]))
				if all_in_choices and pattern.size() == answers.size():
					sequences += 1
					for i in pattern.size():
						if pattern_keys[i] != str(answers[i]):
							mismatches.append("%s/%s pattern position %d reads '%s' but answer is '%s'" % [zone_id, entry_id, i, pattern_keys[i], str(answers[i])])
	print("G533 SCAN word_choices=%d answers=%d pattern_glyphs=%d sequences=%d mismatches=%d" % [word_choices, answers_checked, pattern_items, sequences, mismatches.size()])
	for line: String in mismatches:
		print("G533 SCAN_MISMATCH %s" % line)
	_check(mismatches.is_empty(), "D21: every word card, answer key and pattern position in the catalogue agrees (%d word choices, %d answers, %d pattern glyphs, %d sequence rows; %d mismatches)" % [word_choices, answers_checked, pattern_items, sequences, mismatches.size()])
	_check(word_choices >= 10, "D21: the scan reaches the word-card choices across the catalogue (%d found)" % word_choices)
	_check(sequences >= 2, "D21: the scan reaches the sequence rows with a pattern (%d found)" % sequences)


func _station_cards(station: LessonStation) -> Array:
	var cards: Array = []
	for pad: MeshInstance3D in station.step_pads:
		var want := pad.position + Vector3(0, 1.05, 0)
		for child in station.get_children():
			if child is FaceCamera and (child as Node3D).position.distance_to(want) < 0.05:
				cards.append(child)
	return cards


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	await _frames(8)

	# ======================= D21: the catalogue ===============================
	_check(int(WORD_GLYPHS.find_key("moon")) == 168, "D21: the moon word card is glyph 168")
	_check(int(WORD_GLYPHS.find_key("moth")) == 169, "D21: the moth word card is glyph 169")
	_check(int(WORD_GLYPHS.find_key("moss")) == 35, "D21: the moss word card is glyph 35")
	_scan_catalogue()

	var hollow: Dictionary = game.catalog.zones["hollow"]
	var spec: Dictionary = {}
	for group in ["stations", "puzzles"]:
		for entry: Dictionary in hollow.get(group, []):
			if str(entry.get("id", "")) == LANTERN_ID:
				spec = entry
	_check(not spec.is_empty(), "D21: the lantern pattern station is in the Hollow catalogue")
	if not spec.is_empty():
		var prompt: Array = spec.get("prompt", [])
		var hint: Array = spec.get("hint", [])
		var answers: Array = spec.get("answers", [])
		var pattern: Array = spec.get("pattern", [])
		var choice_map := {}
		for choice: Dictionary in spec.get("choices", []):
			choice_map[str(choice.get("key", ""))] = int(choice.get("glyph", -1))
		print("G533 LANTERN prompt='%s' hint='%s' answers=%s pattern=%s choices=%s" % [
			str(prompt[1]) if prompt.size() > 1 else "", str(hint[1]) if hint.size() > 1 else "",
			str(answers), str(pattern), str(choice_map)])
		_check(prompt.size() > 1 and str(prompt[1]) == LANTERN_PROMPT, "D21: the lantern prompt says moon, star, moth ('%s')" % (str(prompt[1]) if prompt.size() > 1 else ""))
		_check(hint.size() > 1 and str(hint[1]) == LANTERN_HINT, "D21: the lantern hint says Moon first, then star, then moth ('%s')" % (str(hint[1]) if hint.size() > 1 else ""))
		_check(answers == LANTERN_ANSWERS, "D21: the lantern answers stay moon, star, moth in that order (%s)" % str(answers))
		_check(choice_map.get("moon", -1) == 168, "D21: the moon choice shows the moon word card 168 (%s)" % str(choice_map.get("moon")))
		_check(choice_map.get("moth", -1) == 169, "D21: the moth choice shows the moth word card 169 (%s)" % str(choice_map.get("moth")))
		_check(STAR_GLYPHS.has(choice_map.get("star", -1)) and not WORD_GLYPHS.has(choice_map.get("star", -1)), "D21: the star choice shows a star picture card, not a word card (%s)" % str(choice_map.get("star")))
		_check(choice_map.get("star", -1) == 70, "D21: the star choice uses the game's standard star card 70 (%s)" % str(choice_map.get("star")))
		var pattern_names: Array = []
		for item in pattern:
			pattern_names.append(str(WORD_FOR_GLYPH.get(int(item), "glyph %d" % int(item))))
		print("G533 LANTERN pattern_names=%s" % str(pattern_names))
		_check(pattern_names == LANTERN_ANSWERS, "D21: the pattern card reads moon, star, moth in the answer order (%s)" % str(pattern_names))
		var pattern_ints: Array = []
		for item in pattern:
			pattern_ints.append(int(item))
		_check(pattern_ints == [168, 70, 169], "D21: the pattern glyphs are [168, 70, 169] (%s)" % str(pattern))

	# ======================= D21 + D22: the built station ====================
	_check(await _travel_to("hollow"), "the probe travels into Lantern Hollow")
	var station: LessonStation = null
	for lesson: LessonStation in game.island.lessons:
		if str(lesson.definition.get("id", "")) == LANTERN_ID:
			station = lesson
			break
	_check(station != null, "D21: the lantern-pattern station is built in the Hollow")
	if station != null:
		_check(station.step_pads.size() == 3, "D21: the station has three step stones (%d)" % station.step_pads.size())
		_check(station.choices.size() == 3, "D21: the station has three choices (%d)" % station.choices.size())
		var cards := _station_cards(station)
		_check(cards.size() == 3, "D22: all three step stones carry a card (%d)" % cards.size())
		var want_regions: Array = []
		for choice: Dictionary in station.choices:
			want_regions.append(_glyph_region(int(choice.glyph)))
		var seen_regions: Array = []
		var card_index := 0
		for card_node in cards:
			card_index += 1
			var card: Node3D = card_node
			var orb: MeshInstance3D = null
			var sprite: Sprite3D = null
			for child in card.get_children():
				if child is MeshInstance3D and orb == null:
					orb = child
				elif child is Sprite3D and sprite == null:
					sprite = child
			_check(orb != null and sprite != null, "D22: step card %d carries a stone orb and a picture (%s, %s)" % [card_index, str(orb != null), str(sprite != null)])
			if orb == null or sprite == null:
				continue
			var radius := 0.42
			if orb.mesh is SphereMesh:
				radius = (orb.mesh as SphereMesh).radius
			var bulge: float = radius * orb.scale.z
			# The card is yaw-facing, so the camera sees the picture along the card's +Z.
			var offset_z: float = sprite.position.z
			print("G533 CARD index=%d orb_radius=%.3f orb_scale_z=%.3f bulge=%.4f picture_z=%.3f clear_by=%.4f" % [
				card_index, radius, orb.scale.z, bulge, offset_z, offset_z - bulge])
			_check(offset_z > bulge + 0.01, "D22: step card %d's picture sits in front of the stone's bulge (picture z %.3f, bulge %.4f)" % [card_index, offset_z, bulge])
			var atlas := sprite.texture as AtlasTexture
			_check(atlas != null, "D22: step card %d shows an atlas glyph" % card_index)
			if atlas != null:
				var region: Rect2 = atlas.region
				seen_regions.append(region)
				_check(want_regions.has(region), "D21: step card %d shows one of the station's three choice glyphs (%s)" % [card_index, str(region)])
				_check(atlas.atlas != null and atlas.atlas.resource_path.ends_with(".png"), "D22: step card %d's glyph loads from its sheet (%s)" % [card_index, atlas.atlas.resource_path if atlas.atlas != null else "-"])
			# The picture is centred on the card and the stone is square behind it,
			# so nothing on the card hides the word from any yaw.
			_check(absf(sprite.position.x) < 0.001 and absf(sprite.position.y) < 0.001, "D22: step card %d's picture is centred on the stone (x %.3f, y %.3f)" % [card_index, sprite.position.x, sprite.position.y])
		var word_regions: Array = []
		for glyph in [168, 70, 169]:
			word_regions.append(_glyph_region(int(glyph)))
		var covered := 0
		for region: Rect2 in word_regions:
			if seen_regions.has(region):
				covered += 1
		_check(covered == 3, "D21: the three stones show moon, star and moth, one each (%d of 3 glyphs found)" % covered)
		# The pattern card above the station shows the same three glyphs in order.
		var pattern_card: Node3D = station.get_node_or_null("PatternCard")
		_check(pattern_card != null, "D21: the station has its PatternCard")
		if pattern_card != null:
			var shown: Array = []
			for child in pattern_card.get_children():
				if child is Sprite3D:
					var atlas := (child as Sprite3D).texture as AtlasTexture
					if atlas != null:
						shown.append(atlas.region)
			var pattern_regions: Array = []
			for item in station.definition.get("pattern", []):
				pattern_regions.append(_glyph_region(int(item)))
			_check(shown == pattern_regions, "D21: the PatternCard shows the pattern glyphs in order (moon, star, moth)")
			_check(shown == word_regions, "D21: the PatternCard shows moon, star, moth, the same cards as the three stones")

	print("G533 DONE checks=%d failures=%d" % [checks, errors])
	_complete()
