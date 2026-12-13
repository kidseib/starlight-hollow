extends "res://tools/qa/qa_base.gd"

## Piece 230: the speech policy named, and compared with the old bare index.
##
## What it proves, in order:
##   1. Every array the content catalog, the zone definition and the lantern
##      table hold is read through both the old rule (a copy of the three lines
##      that read `line[2]`) and the new one (`SpeechPolicy.of`). Same policy for
##      every array, same order, same count.
##   2. Edge cases the data does not hold today: an empty line, one slot, a
##      false marker, an unknown string, a number, null, and a fourth slot. Each
##      must pick the policy the old rule picked, and an unknown value must be
##      logged once per distinct value and still run as CUT.
##   3. The real `_record` in the booted Meadow, with the voice busy: WAIT queues
##      and keeps the caption, FORCE cuts in and keeps the held story line, CUT
##      cuts in and drops it. Each result is compared with the old rule's verdict.
##   4. No .gd source under res:// reads slot three any more.
##
##   <godot> --path godot --resolution 1920x1080 --audio-driver Dummy \
##     --qa-no-focus-pause --script res://tools/qa/qa_230_speech_policy.gd -- <out>

var _compared := 0
var _lines := 0
var _cut := 0
var _wait := 0
var _force := 0
var _mismatch: Array = []
var _order_old: Array = []
var _order_new: Array = []
var _seen: Dictionary = {}
var _visited := 0
var _code_string := RegEx.create_from_string("\"[^\"]*\"")


func _scenario() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _wait_control()
	_ensure_playing()
	_sweep(game.catalog, "catalog")
	if is_instance_valid(game.island):
		_sweep(game.island.get("definition"), "definition")
	_sweep(IslandRuntime.ZONE_LANTERNS, "lanterns")
	print("S230_SWEEP arrays=%d lines=%d cut=%d wait=%d force=%d mismatch=%d order_same=%s" % [
		_compared, _lines, _cut, _wait, _force, _mismatch.size(), str(_order_old == _order_new)])
	for bad: String in _mismatch.slice(0, 8):
		print("S230_MISMATCH %s" % bad)
	_check(_compared > 200, "The sweep reads enough arrays to mean something (%d)" % _compared)
	_check(_lines > 100, "The sweep finds the authored lines (%d)" % _lines)
	_check(_cut == _lines, "Every authored line asks for CUT; the other two policies are built in code (%d of %d)" % [_cut, _lines])
	_check(_mismatch.is_empty(), "Old and new choose the same policy for every array (%d differ)" % _mismatch.size())
	_check(_order_old == _order_new, "Old and new see the lines in the same order (%d / %d)" % [_order_old.size(), _order_new.size()])
	_builders()
	await _edges()
	await _e2e()
	_scan_sources()


## The five code sites that used to write slot three by hand. Each new call must
## make the same array the literal made, element for element.
func _builders() -> void:
	var pair: Array = ["opening-lantern-next", "I wonder who lit the other return lanterns. Let's go find them."]
	var wait_old: Array = [pair[0], pair[1], true]
	var wait_new: Array = SpeechPolicy.waiting(pair)
	var found: Array = ["secret-meadow-kettle", "The kettle sings when the moon comes up."]
	var force_old: Array = found + ["must"]
	var force_new: Array = SpeechPolicy.forced(found)
	print("S230_BUILD wait_equal=%s wait=%s force_equal=%s force=%s" % [
		str(wait_old == wait_new), str(wait_new), str(force_old == force_new), str(force_new)])
	_check(wait_old == wait_new, "The waiting builder makes the same line the `true` literal made")
	_check(force_old == force_new, "The forced builder makes the same line the append made")
	_check(SpeechPolicy.of(wait_new) == SpeechPolicy.Mode.WAIT and SpeechPolicy.of(force_new) == SpeechPolicy.Mode.FORCE, "Built lines read back as the policy they name")


func _sweep(value: Variant, where: String, depth := 0) -> void:
	if depth > 10 or _visited > 200000:
		return
	if value == null:
		return
	_visited += 1
	if value is Dictionary:
		for key: Variant in value.keys():
			_sweep(value[key], "%s.%s" % [where, str(key)], depth + 1)
		return
	if value is Array:
		_compare(value)
		for i in value.size():
			_sweep(value[i], "%s[%d]" % [where, i], depth + 1)
		return
	if value is Object and not (value is Node):
		var oid := int(value.get_instance_id())
		if _seen.has(oid):
			return
		_seen[oid] = true
		for prop: Dictionary in value.get_property_list():
			if not (int(prop.get("usage", 0)) & PROPERTY_USAGE_SCRIPT_VARIABLE):
				continue
			_sweep(value.get(prop.name), "%s.%s" % [where, str(prop.name)], depth + 1)


## The rule as it stood before piece 230, copied line for line from `_record`:
## `var must := marker is String and marker == "must"` and the wait test
## `marker is bool and bool(marker)`.
func _old_policy(line: Array) -> int:
	if line.size() <= 2:
		return SpeechPolicy.Mode.CUT
	var marker: Variant = line[2]
	if marker is bool and bool(marker):
		return SpeechPolicy.Mode.WAIT
	if marker is String and String(marker) == "must":
		return SpeechPolicy.Mode.FORCE
	return SpeechPolicy.Mode.CUT


func _is_line(a: Array) -> bool:
	if a.size() < 2:
		return false
	if not (a[0] is String or a[0] is StringName):
		return false
	return a[1] is String or a[1] is StringName


func _compare(a: Array) -> void:
	var old := _old_policy(a)
	var new := SpeechPolicy.of(a)
	_compared += 1
	if _is_line(a):
		_lines += 1
		if new == SpeechPolicy.Mode.CUT:
			_cut += 1
		elif new == SpeechPolicy.Mode.WAIT:
			_wait += 1
		else:
			_force += 1
		_order_old.append("%s|%d|%d" % [str(a[0]), old, a.size()])
		_order_new.append("%s|%d|%d" % [str(a[0]), new, a.size()])
	if old != new:
		_mismatch.append("old=%d new=%d size=%d head=%s" % [old, new, a.size(), str(a.slice(0, 2))])


func _edges() -> void:
	var cases: Array = [
		[],
		["a"],
		["a", "b"],
		["a", "b", true],
		["a", "b", false],
		["a", "b", "must"],
		["a", "b", "wait"],
		["a", "b", 1],
		["a", "b", null],
		["a", "b", true, "must"],
	]
	var bad := 0
	var line_out := ""
	for c: Array in cases:
		var old := _old_policy(c)
		var new := SpeechPolicy.of(c)
		if old != new:
			bad += 1
			line_out += " MISMATCH(%s old=%d new=%d)" % [str(c), old, new]
	print("S230_EDGES cases=%d mismatch=%d" % [cases.size(), bad] + line_out)
	_check(bad == 0, "Every edge case picks the policy the old rule picked (%d differ)" % bad)
	var before := SpeechPolicy.unknown_count
	SpeechPolicy.of(["a", "b", "weird230"])
	SpeechPolicy.of(["a", "b", "weird230"])
	SpeechPolicy.of(["a", "b", "weird230"])
	var logged := SpeechPolicy.unknown_count - before
	print("S230_UNKNOWN logged=%d" % logged)
	_check(logged == 1, "An unrecognised value is logged once, not per line (%d)" % logged)
	_check(SpeechPolicy.of(["a", "b", "weird230"]) == SpeechPolicy.Mode.CUT, "An unrecognised value still runs as CUT")
	await _frames(2)


func _e2e() -> void:
	if not is_instance_valid(game.catalog):
		_check(false, "The catalog is loaded")
		return
	var a: Array = game.catalog.lines.praise
	var b: Array = game.catalog.lines.retry
	game._cancel_narration("qa230")
	await _frames(3)
	game._record(a)
	await _frames(10)
	var busy := bool(game.voice.playing)
	var caption_a := String(game.hud.caption.text)
	# WAIT: a conversation line must sit on the queue and leave the caption alone.
	game._record(SpeechPolicy.waiting(b))
	await _frames(8)
	var wait_queued: int = game.line_queue.size()
	var wait_caption := String(game.hud.caption.text)
	game.line_queue.clear()
	# FORCE: takes the channel and keeps the story line that was holding.
	game.queued_recording = [b]
	game._record(SpeechPolicy.forced(b))
	await _frames(4)
	var force_kept: int = game.queued_recording.size()
	var force_caption := String(game.hud.caption.text)
	# CUT: takes the channel and drops it.
	game.queued_recording = [b]
	game._record(b)
	await _frames(4)
	var cut_kept: int = game.queued_recording.size()
	var cut_caption := String(game.hud.caption.text)
	print("S230_E2E busy=%s caption_a='%s' wait_q=%d wait_cap_same=%s force_kept=%d force_cut=%s force_cap='%s' cut_kept=%d cut_cut=%s cut_cap='%s'" % [
		str(busy), caption_a.left(28), wait_queued, str(wait_caption == caption_a), force_kept,
		str(force_caption == String(b[1])), String(force_caption).left(28), cut_kept,
		str(cut_caption == String(b[1])), String(cut_caption).left(28)])
	_check(busy, "A story line holds the voice channel for the three cases")
	_check(wait_queued == 1 and wait_caption == caption_a, "WAIT queues one line and keeps the caption (%d, same=%s)" % [wait_queued, str(wait_caption == caption_a)])
	_check(force_kept == 1 and force_caption == String(b[1]), "FORCE cuts in and keeps the held story line (%d)" % force_kept)
	_check(cut_kept == 0 and cut_caption == String(b[1]), "CUT cuts in and drops the held story line (%d)" % cut_kept)
	# The old rule's verdict for each of the three inputs above.
	var old_wait := _old_policy(SpeechPolicy.waiting(b))
	var old_force := _old_policy(SpeechPolicy.forced(b))
	var old_cut := _old_policy(b)
	var agree := (old_wait == SpeechPolicy.Mode.WAIT) and (old_force == SpeechPolicy.Mode.FORCE) and (old_cut == SpeechPolicy.Mode.CUT)
	print("S230_E2E_OLD wait=%d force=%d cut=%d agree=%s" % [old_wait, old_force, old_cut, str(agree)])
	_check(agree, "The old rule and the new one name the same three cases")
	game._cancel_narration("qa230")


## Is the bare index still in the game sources? `res://` keeps .gd sources in an
## editor or a script run from the project folder, which is how this probe runs.
func _scan_sources() -> void:
	var hits: Array = []
	var files := 0
	for root_dir: String in ["res://world", "res://tools", "res://tests", "res://ui"]:
		files += _scan(root_dir, hits)
	# Two reads are meant to stay: the boundary itself, and this probe's copy of
	# the old rule, which is what the comparison runs against.
	var allowed := 0
	var stray: Array = []
	for hit: String in hits:
		if hit.begins_with("speech_policy.gd:") or hit.begins_with("qa_230_speech_policy.gd:"):
			allowed += 1
		else:
			stray.append(hit)
	print("S230_SOURCES files=%d bare_index=%d kept=%d stray=%s" % [files, hits.size(), allowed, str(stray)])
	_check(hits.size() == 2 and allowed == 2, "Slot three is read by index in two places only, the boundary and the old-rule copy (%d)" % hits.size())
	_check(stray.is_empty(), "No other game source reads slot three by index (%d)" % stray.size())


func _scan(dir_path: String, hits: Array) -> int:
	var count := 0
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return 0
	dir.list_dir_begin()
	var name := dir.get_next()
	while name != "":
		if name.begins_with("."):
			name = dir.get_next()
			continue
		var path := dir_path.path_join(name)
		if dir.current_is_dir():
			count += _scan(path, hits)
		elif name.ends_with(".gd"):
			count += 1
			var text := FileAccess.get_file_as_string(path)
			# Code only: a comment and a quoted string are not an index read.
			var rows: PackedStringArray = text.split("\n")
			for i in rows.size():
				var code := rows[i].split("#")[0]
				code = _code_string.sub(code, "\"\"", true)
				if code.contains("line[2]"):
					hits.append("%s:%d" % [path.get_file(), i + 1])
		name = dir.get_next()
	dir.list_dir_end()
	return count
