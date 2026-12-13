extends SceneTree

## Piece 231 audit: the reviewer's own checks, not the author's.
##
## It changes no game code. It reads the real save loader and the real speech
## policy and compares them with the rule that stood at f51d121.
##
##   <godot> --path godot --headless --script res://tools/qa/qa_231_audit.gd
##
##   STARLIGHT_QA_AUDIT231=resume STARLIGHT_QA_AUDIT231_BASE=user://x \
##     <godot> --path godot --headless --script res://tools/qa/qa_231_audit.gd
##   (second process: reads the save the first process wrote)

## Every story key this tree writes, plus keys it must refuse. The written keys
## come from: grep -rn 'story\[[^]]*\] *= *true' godot --include=*.gd
const CANDIDATES := [
	"story-festival", "story-festival-thanks", "star-shard", "star-planted",
	"mossy-home", "wick-honey", "opening-lantern-ask", "star-wick",
	"star-lantern-lit", "meadow-return-lit", "meadow-bridge-lit",
	"story-open-told", "meadow-bundle-open",
	"lantern-meadow", "lantern-grove", "lantern-falls", "lantern-peaks",
	"lantern-words", "lantern-cove",
	"leave-meadow", "leave-grove", "leave-falls", "leave-peaks", "leave-words",
	"leave-cove",
	"story-grove-arrive",
	"honey-nest", "wick-bench", "grove-story-mossy", "grove-story-starry",
	"falls-test-flight", "cove-review-stand", "grove-bramble-nap", "peaks-warm-inside",
	"invented-story", "meadow-bundle-open-x", "",
]

const FLAG := "meadow-bundle-open"
const OLD_SCRIPT := "res://tools/qa/_old_save_231.gd"

var failures := 0


func _init() -> void:
	var content := AdventureContent.new()
	var mode := OS.get_environment("STARLIGHT_QA_AUDIT231")
	if mode == "resume":
		_check_resume(content)
	else:
		_check_allowlist(content)
		_check_live_write(content)
		_check_speech()
	print("S231_RESULT failures=%d" % failures)
	quit(1 if failures > 0 else 0)


func _check(ok: bool, what: String) -> void:
	if ok:
		print("PASS %s" % what)
	else:
		failures += 1
		print("FAIL %s" % what)


## A save file holding every candidate key is loaded by the loader as it stands
## and by the loader as it stood at f51d121. The two surviving sets are the two
## allowlists, so every difference can be listed.
func _check_allowlist(content: AdventureContent) -> void:
	var keys := CANDIDATES.duplicate()
	for quest: Dictionary in content.quests.values():
		for item: Dictionary in quest.get("items", []):
			if item.get("rescue", false):
				keys.append("rescue-" + str(item.id))
	var new_set := _survivors(content, "user://audit231-new", keys)
	print("S231_ALLOW_NEW n=%d" % new_set.size())
	if not ResourceLoader.exists(OLD_SCRIPT):
		print("S231_ALLOW_OLD absent=skip")
	else:
		var old_set := _survivors(content, "user://audit231-old", keys, load(OLD_SCRIPT))
		var added: Array = []
		var removed: Array = []
		for key: String in new_set:
			if not old_set.has(key):
				added.append(key)
		for key: String in old_set:
			if not new_set.has(key):
				removed.append(key)
		added.sort()
		removed.sort()
		print("S231_ALLOW_OLD n=%d" % old_set.size())
		print("S231_ALLOW_DIFF added=%s removed=%s" % [str(added), str(removed)])
		_check(added == [FLAG] and removed.is_empty(), "The allowlist gained exactly %s and lost nothing" % FLAG)
	_check(new_set.has(FLAG), "The loader keeps %s" % FLAG)
	for bad in ["invented-story", "meadow-bundle-open-x", ""]:
		_check(not new_set.has(bad), "The loader still drops an unknown story key '%s'" % bad)
	for key: String in CANDIDATES:
		if key in ["invented-story", "meadow-bundle-open-x", ""]:
			continue
		if key in ["grove-story-starry"]:
			continue
		if not new_set.has(key):
			print("S231_ALLOW_MISSING key=%s" % key)


func _survivors(content: AdventureContent, base: String, keys: Array, script: Script = null) -> Array:
	for slot in 2:
		DirAccess.remove_absolute("%s-%d.json" % [base, slot])
	var file := FileAccess.open("%s-0.json" % base, FileAccess.WRITE)
	if file == null:
		_check(false, "The audit could write a fabricated save")
		return []
	file.store_string(JSON.stringify({"version": 1, "revision": 1.0, "story": keys}))
	file.close()
	var holder: Script = script if script != null else AdventureSave
	var loaded = holder.new(content, base)
	var out: Array = []
	for key: String in loaded.story:
		out.append(key)
	out.sort()
	return out


## The real path: write through the game's own save(), read back in a new
## instance, and (in a second process) read the same file again.
func _check_live_write(content: AdventureContent) -> void:
	var base := "user://audit231-live"
	for slot in 2:
		DirAccess.remove_absolute("%s-%d.json" % [base, slot])
	var writer := AdventureSave.new(content, base)
	writer.story[FLAG] = true
	writer.story["invented-story"] = true
	writer.write()
	var reader := AdventureSave.new(content, base)
	print("S231_LIVE base=%s flag=%s bogus=%s checkpoint=%d" % [
		base, str(reader.story.get(FLAG, false)), str(reader.story.get("invented-story", false)), reader.checkpoint,
	])
	_check(bool(reader.story.get(FLAG, false)), "A written %s loads back in a new instance" % FLAG)
	_check(not reader.story.has("invented-story"), "A written unknown key still does not load back")


func _check_resume(content: AdventureContent) -> void:
	var base := OS.get_environment("STARLIGHT_QA_AUDIT231_BASE")
	var reader := AdventureSave.new(content, base)
	print("S231_RESUME base=%s flag=%s bogus=%s checkpoint=%d" % [
		base, str(reader.story.get(FLAG, false)), str(reader.story.get("invented-story", false)), reader.checkpoint,
	])
	_check(bool(reader.story.get(FLAG, false)), "A second process on the same save keeps %s" % FLAG)


## The old rule, copied verbatim from f51d121 godot/world/meadow.gd:1158-1164.
func _old_policy(line: Array) -> int:
	var marker = line[2] if line.size() > 2 else null
	var must: bool = marker is String and String(marker) == "must"
	var waits: bool = marker is bool and bool(marker)
	if must:
		return 2
	if waits:
		return 1
	return 0


func _check_speech() -> void:
	var cases: Array = [
		[], ["a"], ["a", "b"], ["a", "b", true], ["a", "b", false],
		["a", "b", "must"], ["a", "b", "MUST"], ["a", "b", "Must"],
		["a", "b", "wait"], ["a", "b", ""], ["a", "b", 1], ["a", "b", 0],
		["a", "b", 1.0], ["a", "b", null], ["a", "b", []], ["a", "b", {}],
		["a", "b", "must", true], ["a", "b", true, "must"], ["", ""], ["a", "b", -1],
	]
	var mismatch: Array = []
	for line: Array in cases:
		var old_policy := _old_policy(line)
		var new_policy := SpeechPolicy.of(line)
		if old_policy != new_policy:
			mismatch.append([line, old_policy, new_policy])
	print("S231_SPEECH cases=%d mismatch=%d detail=%s" % [cases.size(), mismatch.size(), str(mismatch)])
	_check(mismatch.is_empty(), "The old rule and SpeechPolicy.of agree on every edge case")

	var before: int = SpeechPolicy.unknown_count
	for i in 3:
		SpeechPolicy.of(["a", "b", "audit-unknown-%d" % Time.get_ticks_usec()])
	var after: int = SpeechPolicy.unknown_count
	SpeechPolicy.of(["a", "b", "audit-repeat-231"])
	SpeechPolicy.of(["a", "b", "audit-repeat-231"])
	var after_repeat: int = SpeechPolicy.unknown_count
	print("S231_UNKNOWN before=%d after_three_distinct=%d after_two_same=%d" % [before, after, after_repeat])
	_check(after - before == 3, "Three distinct unknown values count three times")
	_check(after_repeat - after == 1, "One unknown value repeated twice counts once")

	var wait_ok: bool = SpeechPolicy.waiting(["a", "b"]) == ["a", "b", true]
	var force_ok: bool = SpeechPolicy.forced(["a", "b"]) == ["a", "b", "must"]
	_check(wait_ok, "waiting() makes ['a','b',true]")
	_check(force_ok, "forced() makes ['a','b','must']")

	# The literal each wait site replaced was a fresh three-slot array built from
	# slots 0 and 1. waiting() appends instead, so a three-slot input differs.
	var three_in: Array = ["a", "b", "x"]
	var literal: Array = [three_in[0], three_in[1], true]
	var built: Array = SpeechPolicy.waiting(three_in)
	print("S231_WAIT_SHAPE literal=%s built=%s equal=%s" % [str(literal), str(built), str(literal == built)])
