extends SceneTree

## The mystery is the one story the game cannot afford to strand. This gate
## proves the rule that decides whether a child sees the confession and the key:
## distinct islands, main-path stars, any order, old saves included.

const ORDER := ["meadow", "grove", "falls", "peaks", "words", "cove", "hollow"]

var checks := 0
var failures := 0


func _init() -> void:
	_stage_cases()
	_distinct_islands()
	_save_shapes()
	print("QA mystery_trail: %d check(s), %d failure(s)" % [checks, failures])
	quit(1 if failures > 0 else 0)


func _check(label: String, ok: bool, detail := "") -> void:
	checks += 1
	if ok:
		return
	failures += 1
	print("FAIL %s%s" % [label, ": " + detail if not detail.is_empty() else ""])


func _stage_cases() -> void:
	_check("empty save is stage 0", MysteryTrail.stage({}, ORDER) == 0)
	_check("two islands is stage 0", MysteryTrail.stage({"meadow": true, "grove": true}, ORDER) == 0)
	_check("three islands is stage 1", MysteryTrail.stage({"meadow": true, "grove": true, "falls": true}, ORDER) == 1)
	_check("four islands stays stage 1", MysteryTrail.stage({"meadow": true, "grove": true, "falls": true, "peaks": true}, ORDER) == 1)
	_check("five islands is stage 2", MysteryTrail.stage({"meadow": true, "grove": true, "falls": true, "peaks": true, "cove": true}, ORDER) == 2)
	_check("six islands is stage 2", MysteryTrail.stage({"meadow": true, "grove": true, "falls": true, "peaks": true, "words": true, "cove": true}, ORDER) == 2)
	# The hollow's own star is the finale's reward and must not raise the stage by
	# itself: a child cannot reach it first, but a hostile save can claim it.
	_check("hollow alone is stage 0", MysteryTrail.stage({"hollow": true}, ORDER) == 0)
	_check("hollow plus two is stage 0", MysteryTrail.stage({"hollow": true, "meadow": true, "grove": true}, ORDER) == 0)

	# Any order, including the real one where the hollow is always last.
	var reverse := {"cove": true, "words": true, "peaks": true}
	_check("three late islands is stage 1", MysteryTrail.stage(reverse, ORDER) == 1)
	reverse["meadow"] = true
	reverse["grove"] = true
	_check("five out of order is stage 2", MysteryTrail.stage(reverse, ORDER) == 2)

	# Monotonic: adding a star can never lower the stage.
	var stars := {}
	var last := 0
	for island: String in ORDER:
		stars[island] = true
		var now := MysteryTrail.stage(stars, ORDER)
		_check("adding %s never lowers the stage" % island, now >= last, "%d < %d" % [now, last])
		last = now


func _distinct_islands() -> void:
	var zones := {
		"meadow": {"secrets": [{"id": "meadow-a"}, {"id": "meadow-b"}]},
		"grove": {"secrets": [{"id": "grove-a"}]},
		"falls": {"secrets": [{"id": "falls-a"}]},
	}
	_check("no finds is zero islands", MysteryTrail.clue_islands({}, zones) == 0)
	_check("two finds on one island is one clue", MysteryTrail.clue_islands({"meadow-a": true, "meadow-b": true}, zones) == 1)
	_check("three islands with finds is three", MysteryTrail.clue_islands({"meadow-b": true, "grove-a": true, "falls-a": true}, zones) == 3)
	# Discoveries also holds non-secret ids (sunstone, starling, beams). They must
	# never count as an island's clue.
	_check("unknown ids do not count", MysteryTrail.clue_islands({"meadow-sunstone": true, "starling": true, "beam-3": true}, zones) == 0)
	_check("key earned only at stage 2", not MysteryTrail.key_earned({"meadow": true, "grove": true, "falls": true}, ORDER))
	_check("key earned at five", MysteryTrail.key_earned({"meadow": true, "grove": true, "falls": true, "peaks": true, "words": true}, ORDER))


func _save_shapes() -> void:
	# The save stores stars as a dictionary and old saves may store booleans or
	# strings; the rule must not care about the value, only the key.
	_check("string values count", MysteryTrail.stage({"meadow": "true", "grove": 1, "falls": false}, ORDER) == 1)
	_check("null order is safe", MysteryTrail.stage({"meadow": true}, []) == 0)
