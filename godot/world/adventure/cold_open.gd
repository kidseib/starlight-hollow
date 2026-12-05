class_name ColdOpen
extends RefCounted
## The pre-control cold-open beat: Honey tries to wake the Star Tree, the tree
## snores, a leaf lands on her, and she decides sunbeams are easier than
## manners. The timeline is data-driven so the cinematic and the headless
## opening run exactly the same lines and cues.

signal line_ready(line: Array)
signal cue_fired(kind: String)
signal finished

var lines: Array = []
var cues: Array = []
var start_at := 13.4
var duration := 0.0
var elapsed := 0.0
var next_line := 0
var next_cue := 0
var started := false
var fired := false
var done := false
var line_ids: Array[String] = []
var cues_seen: Array[String] = []
## Lines or cues rejected for a malformed shape or non-numeric time. Exposed so
## the regression test can prove the guard actually ran.
var dropped := 0


func setup(spec: Dictionary) -> void:
	lines.clear()
	cues.clear()
	line_ids.clear()
	cues_seen.clear()
	started = false
	fired = false
	done = false
	elapsed = 0.0
	next_line = 0
	next_cue = 0
	dropped = 0
	start_at = _time(spec.get("at", 13.4), 13.4)
	var raw_lines: Array = spec.get("lines", []) if spec.get("lines", []) is Array else []
	var raw_times: Array = spec.get("line_at", []) if spec.get("line_at", []) is Array else []
	var line_rows: Array = []
	for index in raw_lines.size():
		var raw = raw_lines[index]
		if not _valid_line(raw):
			dropped += 1
			continue
		var at := _time(raw_times[index], -1.0) if index < raw_times.size() else -1.0
		if at < 0.0:
			at = 0.35 + line_rows.size() * 3.0
		line_rows.append({
			"line": [str(raw[0]), str(raw[1])],
			"at": at,
			"order": index,
		})
	line_rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if is_equal_approx(float(a["at"]), float(b["at"])):
			return int(a["order"]) < int(b["order"])
		return float(a["at"]) < float(b["at"])
	)
	for row: Dictionary in line_rows:
		lines.append(row)

	var raw_cues: Array = spec.get("cues", []) if spec.get("cues", []) is Array else []
	var cue_rows: Array = []
	for index in raw_cues.size():
		var raw = raw_cues[index]
		if not (raw is Array) or raw.size() < 2:
			dropped += 1
			continue
		var kind := str(raw[0]).strip_edges()
		var at := _time(raw[1], -1.0)
		if kind.is_empty() or at < 0.0:
			dropped += 1
			continue
		cue_rows.append({"kind": kind, "at": at, "order": index})
	cue_rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if is_equal_approx(float(a["at"]), float(b["at"])):
			return int(a["order"]) < int(b["order"])
		return float(a["at"]) < float(b["at"])
	)
	for row: Dictionary in cue_rows:
		cues.append(row)

	var last_at := 0.0
	for row: Dictionary in lines:
		last_at = maxf(last_at, float(row["at"]))
	for row: Dictionary in cues:
		last_at = maxf(last_at, float(row["at"]))
	# Content normally supplies an explicit duration. If it does not, leave
	# enough room for the last line's recording plus a settling beat; the old
	# +2.0 fallback cut a 3.075 s line that started at 4.8 s.
	var fallback_duration := last_at + 6.0
	duration = maxf(1.0, _time(spec.get("duration", fallback_duration), fallback_duration))
	duration = maxf(duration, last_at + 0.8)


func has_content() -> bool:
	return not lines.is_empty() or not cues.is_empty()


func end_at() -> float:
	return start_at + duration


func start() -> void:
	if started:
		return
	started = true
	fired = true
	elapsed = 0.0
	if not has_content():
		done = true
		finished.emit()


func tick(delta: float) -> void:
	if not started or done:
		return
	elapsed += maxf(0.0, delta)
	_fire_due()
	if elapsed >= duration and next_line >= lines.size() and next_cue >= cues.size():
		done = true
		finished.emit()


## Drive every remaining line and cue in authored order. Used by the headless
## opening so the same beat exists before first control without a display.
func complete() -> void:
	if not started:
		start()
	if done:
		return
	elapsed = duration + 0.01
	_fire_due()
	if not done:
		done = true
		finished.emit()


func _fire_due() -> void:
	while next_cue < cues.size() and elapsed >= float(cues[next_cue]["at"]):
		var kind := str(cues[next_cue]["kind"])
		next_cue += 1
		cues_seen.append(kind)
		cue_fired.emit(kind)
	while next_line < lines.size() and elapsed >= float(lines[next_line]["at"]):
		var line: Array = lines[next_line]["line"]
		next_line += 1
		line_ids.append(str(line[0]))
		line_ready.emit(line)


func _valid_line(raw) -> bool:
	if not (raw is Array) or raw.size() < 2:
		return false
	return not str(raw[0]).strip_edges().is_empty() and not str(raw[1]).strip_edges().is_empty()


func _time(value, fallback: float) -> float:
	if value is int or value is float:
		return maxf(0.0, float(value))
	return fallback
