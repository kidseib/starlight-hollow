extends "res://tools/qa/qa_base.gd"

## Piece 443: every voiced Words line names only landmarks that exist.
##
## The 442 audit found that piece 441 removed the Words arrival gate while three
## voiced lines still pointed at it (`return-words-5a9f2d33`, `secret-post-9c4e5a12`,
## `secret-words-paper-boat`). This probe walks every Words line from the live
## sources (content.json's words zone, the runtime's return-lantern and zone-
## lantern lines, the opening guide line in `starlight_lantern.gd`), finds each
## landmark phrase it names and proves that the landmark is really in the Words
## scene or content. It fails if a line names a gate while no WordsGate node
## exists, and it fails if a bar-lined manifest clip's text or hash drifts from
## the caption or its .ogg is missing.
##
## Run: qa.ps1 -Scenario tools/qa/qa_443_words_landmarks.gd
## Headless: "$ENGINE" --headless --audio-driver Dummy --path godot --script res://tools/qa/qa_443_words_landmarks.gd

const MIN_WORDS_LINES := 170
const MAX_WORDS_IN_SENTENCE := 11

## Landmark phrases a Words line may name and the scene object or content entry
## that must exist for the phrase to be true. `goal` is the pixel-free probe key.
const LANDMARKS := [
	["gate", "\\bgate\\b"],
	["arch", "\\barch\\b"],
	["stage", "\\bstage\\b"],
	["flags", "\\bflags\\b"],
	["bunting", "\\bbunting\\b"],
	["round stones", "\\bround stones\\b"],
	["tall grass", "\\btall grass\\b"],
	["flowers", "\\bflowers?\\b"],
	["lantern", "\\blanterns?\\b"],
	["stones", "\\bstones?\\b"],
	["pebbles", "\\bpebbles?\\b"],
	["path", "\\bpath\\b"],
	["tree", "\\btree\\b"],
	["books", "\\bbooks?\\b"],
	["drums", "\\bdrums?\\b"],
	["frog", "\\bfrog\\b"],
	["fireflies", "\\bfirefl(?:y|ies)\\b"],
	["frame", "\\bframe\\b"],
	["pages", "\\bpages?\\b"],
	["door", "\\bdoor\\b"],
	["sail", "\\bsail\\b"],
	["animals", "\\banimals\\b"],
	["beat lights", "\\bbeat lights\\b"],
]

var _rx := {}


func _scenario() -> void:
	await _skip_cinematic()
	await _wait_control()
	_ensure_playing()
	if not await _go("words"):
		_check(false, "443 the probe reaches Words")
		_complete()
		return
	var hour = game.catalog.zones["words"].get("hour_start", "")
	if hour != "":
		game.progress.story["hour"] = hour
	await _seconds(0.8)
	var island: Node3D = game.island
	var world: Node = game.world
	for row: Array in LANDMARKS:
		var rx := RegEx.new()
		rx.compile(str(row[1]))
		_rx[str(row[0])] = rx

	# 1. The scene really holds the Words landmarks the lines talk about.
	var arch := island.find_child("WordsStoryArch", true, false)
	var arch_meshes := 0 if arch == null else arch.find_children("*", "MeshInstance3D", true, false).size()
	_check(arch != null and arch_meshes >= 1, "443 the Words arch exists for any line that names it (%d mesh nodes)" % arch_meshes)
	_check(island.get("landmark") != null and island.find_child("StorysongStage", true, false) != null,
		"443 the Words stage exists for the stage line")
	var lamp: Node = island.get("opening_lamp")
	_check(lamp != null and String(lamp.name) == "ReturnLantern", "443 the little return lantern exists in the Words scene")
	_check(island.get("zone_lantern") != null, "443 the dark zone lantern exists in the Words scene")
	var flags := _mm_count(island, "WordsBuntingFlags")
	_check(flags > 0, "443 the Words flags span exists for the flags line (%d flags)" % flags)
	var round_stones := _mm_count(island, "WordsDressPebbles")
	var trail_stones := _mm_count(island, "WordsTrailPebbles")
	_check(round_stones > 0 and trail_stones > 0,
		"443 the Words round stones exist for the round-stones line (%d path-edge, %d trail)" % [round_stones, trail_stones])
	var tall_grass := _mm_count(island, "WordsDressGrass")
	_check(tall_grass > 0, "443 the Words tall grass exists for the tall-grass line (%d clumps)" % tall_grass)
	var blooms := _mm_count(island, "WordsDressBlooms")
	_check(blooms > 0, "443 the Words flowers exist for the flowers line (%d blooms)" % blooms)
	var gate_node := island.find_child("WordsGate", true, false)
	_check(gate_node == null, "443 the removed arrival gate stays gone (WordsGate node absent)")

	# 2. Every Words stop the lines name is a real lesson in the zone.
	var lesson_ids := {}
	var lessons: Array = island.get("lessons")
	if lessons == null:
		lessons = []
	for item in lessons:
		if item == null:
			continue
		var def_obj = item.get("definition")
		var lid := ""
		if def_obj != null:
			lid = str(def_obj.get("id"))
		if lid != "":
			lesson_ids[lid] = int(lesson_ids.get(lid, 0)) + 1
	var expected_stops := ["words-sound", "words-rhyme", "words-cat", "words-clap", "words-animals",
		"words-dog", "words-rhyme", "words-cat", "words-path", "words-rhythm", "words-story", "words-library"]
	var missing_stops: Array[String] = []
	for sid in expected_stops:
		if not lesson_ids.has(sid):
			missing_stops.append(sid)
	var stop_kinds := 0
	for sid in ["words-sound", "words-rhyme", "words-cat", "words-clap", "words-animals", "words-dog",
			"words-path", "words-rhythm", "words-story", "words-library"]:
		if lesson_ids.has(sid):
			stop_kinds += 1
	_check(missing_stops.is_empty() and stop_kinds == 10 and lessons.size() == 11,
		"443 all 11 Words stops exist as lessons (kinds %d, nodes %d, missing %s)" % [stop_kinds, lessons.size(), str(missing_stops)])

	# 3. Collect every voiced Words line from the live sources.
	var lines := _collect_lines(island)
	print("QA443 words lines=%d runtime_lamp=%s" % [lines.size(), "yes" if lines.has("return-words-5a9f2d33") else "no"])
	_check(lines.size() >= MIN_WORDS_LINES, "443 the probe reads every voiced Words line (%d collected, needs %d)" % [lines.size(), MIN_WORDS_LINES])
	_check(lines.has("return-words-5a9f2d33") and lines.has("secret-post-9c4e5a12") and lines.has("secret-words-paper-boat"),
		"443 the three fixed Words lines are among the collected lines")
	_check(lines.has("opening-lantern-words"),
		"443 the Words opening guide line from starlight_lantern.gd is among the collected lines")

	# 4. Each landmark phrase named by any line must exist in the scene or content.
	var unnamed_gate := 0
	var named_keys := 0
	for row: Array in LANDMARKS:
		var key: String = str(row[0])
		var hits: Array[String] = []
		for lid: String in lines:
			var rx: RegEx = _rx[key]
			if rx != null and rx.search(str(lines[lid])) != null:
				hits.append(lid)
		if key == "gate":
			unnamed_gate = hits.size()
			continue
		if hits.is_empty():
			continue
		named_keys += 1
		var ok := _landmark_exists(key, island, world, lesson_ids, lines)
		var first_line := hits[0] + ": \"" + str(lines[hits[0]]) + "\""
		_check(ok, "443 every Words line names a landmark that exists: %s (%d lines, first %s)" % [key, hits.size(), first_line])
	print("QA443 landmarks named=%d gate_lines=%d" % [named_keys, unnamed_gate])
	_check(named_keys >= 15, "443 the landmark vocabulary matches the Words lines (%d phrases named)" % named_keys)
	# The gate is removed: no line may point at it while no gate node exists.
	_check(unnamed_gate == 0 and gate_node == null,
		"443 no voiced Words line points at the removed gate (%d gate lines, WordsGate %s)" % [unnamed_gate, "present" if gate_node != null else "absent"])

	# 5. The three rewritten lines say what the scene holds, in a short sentence.
	var guide := str(lines.get("return-words-5a9f2d33", ""))
	_check(guide.contains("by the flags") and not guide.contains("gate") and _short_sentences(guide),
		"443 the Words return-lantern line names the flags by it, in short sentences: \"%s\"" % guide)
	var pebble := str(lines.get("secret-post-9c4e5a12", ""))
	_check(pebble.contains("beside the round stones") and not pebble.contains("gate") and _short_sentences(pebble),
		"443 the Words pebble line names the round stones beside it, in short sentences: \"%s\"" % pebble)
	var boat := str(lines.get("secret-words-paper-boat", ""))
	_check(boat.contains("in the tall grass") and not boat.contains("gate") and _short_sentences(boat),
		"443 the Words paper-boat line names the tall grass around it, in short sentences: \"%s\"" % boat)

	# 6. Every Words clip in the bake manifest matches its caption, hash and file.
	var manifest_text := FileAccess.get_file_as_string("res://tools/voice/manifest.json")
	var parsed = JSON.parse_string(manifest_text)
	var clips: Dictionary = {}
	if parsed is Dictionary and parsed.get("clips") is Dictionary:
		clips = parsed["clips"]
	var checked_clips := 0
	for lid: String in lines:
		if not clips.has(lid):
			continue
		checked_clips += 1
		var entry: Dictionary = clips[lid]
		var caption := str(lines[lid])
		var want_hash := caption.sha256_text().substr(0, 12)
		var file_ok := FileAccess.file_exists("res://assets/adventure_voice/%s.ogg" % lid)
		var text_ok := str(entry.get("text", "")) == caption
		var hash_ok := str(entry.get("hash", "")) == want_hash
		_check(text_ok and hash_ok and file_ok,
			"443 the baked clip and caption agree for %s (text %s, hash %s, ogg %s)" % [lid, str(text_ok), str(hash_ok), str(file_ok)])
	_check(checked_clips >= 9, "443 the manifest check covered every Words clip in the manifest (%d clips)" % checked_clips)
	_complete()


func _mm_count(root: Node, name_text: String) -> int:
	if root == null:
		return 0
	var node: Node = root.find_child(name_text, true, false)
	if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
		return (node as MultiMeshInstance3D).multimesh.instance_count
	return 0


func _short_sentences(text: String) -> bool:
	for part in text.split("."):
		var words := 0
		for w in part.strip_edges().split(" ", false):
			if w.strip_edges() != "":
				words += 1
		if words >= 12:
			return false
	return true


func _collect_pairs(value, out: Dictionary) -> void:
	if value is Dictionary:
		for key in value:
			_collect_pairs(value[key], out)
	elif value is Array:
		if value.size() == 2 and value[0] is String and value[1] is String:
			var lid := str(value[0])
			var text := str(value[1])
			var plain := ["dawn", "day", "dusk", "night", "low-tide"]
			if _is_line_id(lid) and not (lid in plain and text in plain):
				if not out.has(lid):
					out[lid] = text
				return
		for item in value:
			_collect_pairs(item, out)


func _is_line_id(text: String) -> bool:
	if text.is_empty():
		return false
	for i in text.length():
		var c := text.unicode_at(i)
		var ok := (c >= 97 and c <= 122) or (c >= 48 and c <= 57) or c == 45
		if not ok:
			return false
	return true


func _collect_lines(island: Node3D) -> Dictionary:
	var out := {}
	_collect_pairs(game.catalog.zones["words"], out)
	var lamp_line: Array = IslandRuntime.OPENING_LAMP_LINES.get("words", [])
	if lamp_line.size() == 2:
		out[str(lamp_line[0])] = str(lamp_line[1])
	var zone_spec: Dictionary = IslandRuntime.ZONE_LANTERNS.get("words", {})
	for k in ["light", "leave"]:
		var pair: Array = zone_spec.get(k, [])
		if pair.size() == 2:
			out[str(pair[0])] = str(pair[1])
	# The Words opening guide line lives in starlight_lantern.gd as a literal pair.
	var lantern_src := FileAccess.get_file_as_string("res://world/adventure/starlight_lantern.gd")
	var rx := RegEx.new()
	rx.compile("\\[\"opening-lantern-words\",\\s*\"([^\"]+)\"\\]")
	var guide_match := rx.search(lantern_src)
	if guide_match != null:
		out["opening-lantern-words"] = guide_match.get_string(1)
	return out


func _landmark_exists(key: String, island: Node3D, world: Node, lesson_ids: Dictionary, lines: Dictionary) -> bool:
	match key:
		"arch":
			return island.find_child("WordsStoryArch", true, false) != null
		"stage":
			return island.find_child("StorysongStage", true, false) != null
		"flags":
			return _mm_count(island, "WordsBuntingFlags") > 0
		"bunting":
			return _mm_count(island, "WordsBuntingPoles") > 0 or _mm_count(island, "WordsBuntingFlags") > 0
		"round stones":
			return _mm_count(island, "WordsDressPebbles") > 0 and _mm_count(island, "WordsTrailPebbles") > 0
		"tall grass":
			return _mm_count(island, "WordsDressGrass") > 0
		"flowers":
			return _mm_count(island, "WordsDressBlooms") > 0
		"lantern":
			return island.get("opening_lamp") != null or island.get("zone_lantern") != null or _mm_count(island, "WordsDressLanternOrbs") > 0
		"pebbles":
			var def: Dictionary = island.definition
			var has_find := false
			for spec: Dictionary in def.get("secrets", []):
				if str(spec.get("id", "")) == "words-gate-pebble":
					has_find = true
			return has_find or _mm_count(island, "WordsDressPebbles") > 0
		"sail":
			var def2: Dictionary = island.definition
			for spec: Dictionary in def2.get("secrets", []):
				if str(spec.get("id", "")) == "words-paper-boat":
					return true
			return false
		"stones":
			for sid in ["words-cat", "words-path", "words-story", "words-library", "words-rhythm"]:
				if lesson_ids.has(sid):
					return true
			return false
		"path", "frog":
			return lesson_ids.has("words-path")
		"tree":
			return lesson_ids.has("words-cat") or lesson_ids.has("words-story")
		"books", "pages", "fireflies", "frame":
			return lesson_ids.has("words-story") or lesson_ids.has("words-library")
		"drums", "beat lights":
			return lesson_ids.has("words-rhythm")
		"animals":
			return lesson_ids.has("words-animals")
		"door":
			return island.portals.size() > 0 or lesson_ids.has("words-cat")
	return false
