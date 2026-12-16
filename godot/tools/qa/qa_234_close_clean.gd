extends "res://tools/qa/qa_base.gd"

## 234: a zone that the cache keeps must not outlive the game.
##
## 233 shipped with the opposite. The cache holds up to two built zones outside
## the tree, so nothing frees them when the process closes: the editor logged 12
## `RID allocations … were leaked at exit` lines, and the exported build printed
## 14,116 buffer and 29 texture leaks and then died mid-word (rc 127; the entry
## probe gave 139). The same tree also logged 8 errors during play, because the
## explorer's landing still reached the fun layer of a zone the child had left.
##
## The walk is two rounds. The first round is a first visit to both islands, and
## arriving writes that island's `story-…-arrive` key, which is a save change and
## correctly frees the zone a return would have taken (piece 227's rule). The
## second round is the ordinary case a child meets: two zones already known, both
## cached, and the return is the same node. Then the process closes with two zones
## held, which is the path 233 broke. The suite runner fails this entry if its log
## holds an `ERROR` line, which is where the leak and the buried sound both showed.

var meadow_fun: FunPass


func _scenario() -> void:
	await _wait_control()
	await _seconds(0.4)
	_check(game.island_cache.is_empty(), "no zone is cached at the start")
	var first_meadow_id: int = game.island.get_instance_id()
	meadow_fun = game.island.fun_pass
	_check(meadow_fun != null, "the Meadow has a fun layer")
	if meadow_fun != null:
		_check(meadow_fun.player.landed.is_connected(meadow_fun._on_landed),
			"the live Meadow fun layer listens to the child's landing")

	# Round 1: first visits, so both arrival keys are written and the Meadow may
	# be freed on the way back. Nothing is claimed about a hit here.
	await _round("round 1")
	_check(is_instance_valid(game.island) and game.island.id == "meadow", "the first round ends in the Meadow")
	_check(game.island_cache.size() == 2,
		"the first round leaves two zones cached (%d)" % game.island_cache.size())
	print("CLOSE234 round1 meadow_same=%s cached=%d" % [
		str(game.island.get_instance_id() == first_meadow_id), game.island_cache.size(),
	])

	# Round 2: the ordinary return, with both islands known to the save.
	var settled_id: int = game.island.get_instance_id()
	var buried_fun: FunPass = game.island.fun_pass
	game._travel("falls")
	await _seconds(0.6)
	_check(is_instance_valid(game.island) and game.island.id == "falls", "the probe reaches the Falls again")
	_check(game.island_cache.size() >= 1,
		"leaving the Meadow caches a zone (%d)" % game.island_cache.size())
	game._travel("words")
	await _seconds(0.6)
	_check(is_instance_valid(game.island) and game.island.id == "words", "the probe reaches the Words glade again")
	_check(game.island_cache.size() == 2,
		"a third zone leaves two cached (%d)" % game.island_cache.size())
	if buried_fun != null:
		_check(not buried_fun.player.landed.is_connected(buried_fun._on_landed),
			"a buried zone's fun layer is unplugged from the child's landing")
		_check(not buried_fun.is_inside_tree(), "the cached Meadow is out of the tree")
	game._travel("meadow")
	await _seconds(0.6)
	_check(is_instance_valid(game.island) and game.island.id == "meadow", "the probe returns to the Meadow")
	var same: bool = game.island.get_instance_id() == settled_id
	_check(same, "the return is the cached node, not a rebuild")
	var live_fun: FunPass = game.island.fun_pass
	if live_fun != null:
		_check(live_fun.player.landed.is_connected(live_fun._on_landed),
			"the returned Meadow fun layer listens again")
	print("CLOSE234 cached=%d meadow_same=%s" % [game.island_cache.size(), str(same)])
	# Land once with a zone still cached, then let `_shutdown` and quit run: that
	# is the path 233 broke, and the runner reads this log for ERROR lines.
	explorer.pending_jump = true
	await _seconds(1.2)
	print("CLOSE234 closing with cached=%d" % game.island_cache.size())
	_complete()


func _round(label: String) -> void:
	for id in ["falls", "words", "meadow"]:
		game._travel(id)
		await _seconds(0.6)
		print("CLOSE234 %s zone=%s cached=%d" % [label, str(game.island.id), game.island_cache.size()])
