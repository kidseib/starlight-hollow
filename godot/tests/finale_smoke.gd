extends SceneTree

## The Star Tree finale is the one scene a finished save is owed, and the one
## scene a finished save must never see twice. It is also the last place in the
## game where a missed clip would look like a bug in the story instead of a bug
## in the pipeline, so this gate covers four things at once:
##
## - FinaleRules: armed once, any order, never in postgame.
## - StarFinale: the five stages, the one turn, the one wake.
## - The Admiral's rule that a review must be audible from where the child is.
## - The Wick/Honey argument: the last line is remembered when it has played,
##   not when it was handed to the narrator.

const ORDER := ["grove", "falls", "peaks", "words", "cove"]

var checks := 0
var failures := 0
var base := "user://finale-smoke-%d" % Time.get_ticks_usec()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var content := AdventureContent.new()
	_rules()
	_staging(content)
	_admiral()
	_duet(content)
	_postgame(content)
	_voice()
	_cleanup()
	print("QA finale: %d check(s), %d failure(s)" % [checks, failures])
	quit(1 if failures > 0 else 0)


func _check(label: String, ok: bool, detail := "") -> void:
	checks += 1
	if ok:
		return
	failures += 1
	print("FAIL %s%s" % [label, ": " + detail if not detail.is_empty() else ""])


func _all_stars() -> Dictionary:
	var stars := {}
	for island: String in ORDER:
		stars[island] = true
	return stars


func _rules() -> void:
	_check("a new save is not owed the finale", not FinaleRules.armed({}, ORDER, false))
	var stars := {"grove": true, "falls": true, "peaks": true, "words": true}
	_check("four islands is not enough", not FinaleRules.armed(stars, ORDER, false))
	stars["cove"] = true
	_check("five islands arm the tree", FinaleRules.armed(stars, ORDER, false))
	_check("a postgame save never re-arms it", not FinaleRules.armed(stars, ORDER, true))
	_check("an empty order is safe", not FinaleRules.armed(stars, [], false))
	# The same five, played in a different order, must arrive at the same scene.
	var reverse := {"cove": true, "words": true, "peaks": true, "falls": true, "grove": true}
	_check("order does not matter", FinaleRules.armed(reverse, ORDER, false))
	# A save can carry stars that are not in the main path (the meadow's own, the
	# hollow's). They must not change the answer in either direction.
	var extra := _all_stars()
	extra["meadow"] = true
	extra["hollow"] = true
	_check("extra stars do not change it", FinaleRules.armed(extra, ORDER, false))
	var missing := _all_stars()
	missing.erase("words")
	_check("one missing island keeps it closed", not FinaleRules.armed(missing, ORDER, false))
	# FinaleRules leans on the key being earned; that rule must stay true here.
	_check("the key is already earned by the time the tree can wake", MysteryTrail.key_earned(_all_stars(), ORDER))


func _staging(content: AdventureContent) -> void:
	var ground := func(_x: float, _z: float) -> float: return 0.0
	var empty := AdventureSave.new(content, base + "-cold")
	var cold := StarFinale.new()
	root.add_child(cold)
	cold.setup(empty, ground)
	_check("a cold tree has no key", cold.stage == 0 and not cold.waiting())
	_check("a sleeping key cannot be zapped", cold.target.collision_layer == 0)
	_check("the key is not drawn before it is earned", not cold.key.visible)

	var save := AdventureSave.new(content, base + "-warm")
	save.stars = _all_stars()
	var finale := StarFinale.new()
	root.add_child(finale)
	finale.setup(save, ground)
	_check("a finished path puts the key in the world", finale.stage == 1 and finale.waiting())
	_check("the key is drawn", finale.key.visible)
	_check("the key is still not zappable before the confession", finale.target.collision_layer == 0)
	finale.approach(Vector3(0, 0, 40), false)
	_check("the confession waits for the child to arrive", finale.stage == 1)
	# 641: the key sits 2.95 m north of the Star Tree's new hub spot (-8, -5);
	# the child arrives 2.6 m south of the tree axis, as before the move.
	var near_key := Vector3(MeadowWorld.STAR_TREE_X, 0, MeadowWorld.STAR_TREE_Z + 2.6)
	finale.approach(near_key, false)
	_check("the confession starts in range", finale.stage == 2)
	finale.approach(near_key, false)
	_check("walking about does not restart it", finale.stage == 2)
	for i in 200:
		finale.tick(0.1)
	_check("the key is offered once she has said it", finale.stage == 3)
	_check("the offered key can be zapped", finale.target.collision_layer == 2)
	_check("the prompt names the action", finale.prompt(finale.key.global_position).contains("key"))
	var woke := [0]
	finale.woke.connect(func() -> void: woke[0] += 1)
	finale.turn()
	_check("turning begins the flight", finale.stage == 4)
	_check("a second zap cannot start a second turn", finale.target.collision_layer == 0)
	# The wake waits for the narrator's sentence about the key to finish, which is
	# a clip length, not a fixed beat.
	for i in 300:
		finale.tick(0.05)
		if woke[0] > 0:
			break
	_check("the tree wakes exactly once", woke[0] == 1, "woke %d" % woke[0])
	_check("the finale is spent", finale.stage == 5 and not finale.waiting())
	finale.turn()
	_check("a second turn does nothing", finale.stage == 5)
	var post := AdventureSave.new(content, base + "-post")
	post.stars = _all_stars()
	post.ended = true
	var after := StarFinale.new()
	root.add_child(after)
	after.setup(post, ground)
	_check("a postgame save rebuilds the tree dormant", after.stage == 0 and not after.key.visible)


func _admiral() -> void:
	var reach := Beachcomber.REVIEW_RANGE
	_check("a review needs the object in earshot", Beachcomber.review_allowed(Vector3.ZERO, Vector3(0, 0, 10), Vector3(0, 0, 2)))
	_check("a review needs the Admiral in earshot", not Beachcomber.review_allowed(Vector3.ZERO, Vector3(0, 0, 2), Vector3(0, 0, 20)))
	_check("a verdict across the cove stays silent", not Beachcomber.review_allowed(Vector3.ZERO, Vector3(0, 0, 20), Vector3(0, 0, -20)))
	_check("the edge of earshot is inclusive", Beachcomber.review_allowed(Vector3.ZERO, Vector3(0, 0, reach), Vector3.ZERO))
	_check("one metre past the edge is not", not Beachcomber.review_allowed(Vector3.ZERO, Vector3(0, 0, reach + 1.0), Vector3.ZERO))


func _duet(content: AdventureContent) -> void:
	var save := AdventureSave.new(content, base + "-duet")
	var oddities := IslandOddities.new()
	root.add_child(oddities)
	oddities.save = save
	var player := Node3D.new()
	root.add_child(player)
	oddities.player = player
	oddities.duet_spot = Vector3.ZERO
	oddities.pop_count = 1
	var heard := [0]
	oddities.narrated.connect(func(_line: Array) -> void: heard[0] += 1)
	for i in 400:
		oddities._tick_duet(0.5)
		if heard[0] >= 5:
			break
	_check("the whole argument is heard", heard[0] == 5, "heard %d" % heard[0])
	# Releasing the payoff line is not the same as playing it. The flag must wait
	# out the line, or a travel during it locks away a joke nobody heard.
	_check("the payoff is not saved the instant it is released", not save.story.has("wick-honey"))
	for i in 40:
		oddities._tick_duet(0.5)
	_check("the payoff is remembered once it has played", save.story.has("wick-honey"))

	# A line that cuts the last one short is not a line the child heard. The
	# meadow tells the oddity whenever the single channel starts something else.
	var cut := AdventureSave.new(content, base + "-cut")
	var again := IslandOddities.new()
	root.add_child(again)
	again.save = cut
	var listener := Node3D.new()
	root.add_child(listener)
	again.player = listener
	again.duet_spot = Vector3.ZERO
	again.pop_count = 1
	var heard_again := [0]
	again.narrated.connect(func(_line: Array) -> void: heard_again[0] += 1)
	for i in 400:
		again._tick_duet(0.5)
		if heard_again[0] >= 5:
			break
	again.note_line("event-whisper-1")
	for i in 40:
		again._tick_duet(0.5)
	_check("a cut payoff is not remembered", not cut.story.has("wick-honey"))
	_check("the argument itself replays next visit", not cut.story.has("wick-honey"))


## The people who answer the ending. These are wiring checks: the flag has to
## reach the NPCs, or the postgame lines exist in the bank and never speak.
func _postgame(content: AdventureContent) -> void:
	var ended := AdventureSave.new(content, base + "-ended")
	ended.ended = true
	var oddities := IslandOddities.new()
	root.add_child(oddities)
	oddities.save = ended
	var lines := [0]
	oddities.narrated.connect(func(_line: Array) -> void: lines[0] += 1)
	_check("a finished save gets an island's answer", oddities._after_awake("grove", "event-grove-awake", "x"))
	_check("the answer is once per visit", not oddities._after_awake("grove", "event-grove-awake", "x"))
	_check("the answer is spoken", lines[0] == 1)
	var running := AdventureSave.new(content, base + "-running")
	var quiet := IslandOddities.new()
	root.add_child(quiet)
	quiet.save = running
	_check("an unfinished save gets the ordinary event", not quiet._after_awake("grove", "event-grove-awake", "x"))

	var pinch := Beachcomber.new()
	pinch.postgame = true
	root.add_child(pinch)
	_check("the Admiral greets with the returned boot", pinch.greeting.size() > 0 and String(pinch.greeting[1]).contains("boot"))
	_check("the Admiral has the tree review too", pinch.general.size() > 0)

	var wick := FallsInventor.new()
	wick.postgame = true
	root.add_child(wick)
	_check("Wick's first postgame line is about the tree", wick.lines.size() > 0 and String(wick.lines[0][0]) == "wick-tree")


func _voice() -> void:
	var honey := HoneyLines.new()
	_check("the confession is three beats", honey.script("key").size() == 3, "got %d" % honey.script("key").size())
	_check("the confession ends by naming the deal", String(honey.script("key")[2][0]).contains("deal"))
	_check("the closer is one line", honey.script("key_after").size() == 1)
	_check("postgame Honey has her own bank", honey.script("after").size() >= 3)
	# A line that was written but never baked plays as a silent caption. The
	# bake is cheap and incremental, so this is a gate rather than a surprise.
	for pool in ["key", "key_after", "after"]:
		for entry: Array in honey.script(pool):
			var id := honey.clip_id(String(entry[0]))
			_check("baked: %s" % id, ResourceLoader.exists("res://assets/adventure_voice/%s.ogg" % id))
	for id in ["pinch-boot-pair", "pinch-tree", "wick-tree", "event-grove-awake", "event-falls-awake", "event-peaks-awake", "event-cove-awake"]:
		_check("baked: %s" % id, ResourceLoader.exists("res://assets/adventure_voice/%s.ogg" % id))


func _cleanup() -> void:
	for suffix in ["-cold", "-warm", "-post", "-duet"]:
		for slot in 2:
			var file := "%s%s-%d.json" % [base, suffix, slot]
			if FileAccess.file_exists(file):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
