class_name OpeningTimeline
extends RefCounted
## One owner for the opening's clock. The cinematic line times come from
## content, the cold-open start and length come from the ColdOpen model, and the
## final finish is derived from the cold-open end. IntroCinematic only reads this
## schedule, so there is no second copy of 13.4, 4.8 or the line table to drift.

var cinematic_lines: Array = []
var cold_open: ColdOpen
var cold_open_start := 0.0
var finish_at := 0.0


func setup(content: AdventureContent, beat: ColdOpen = null) -> void:
	cinematic_lines.clear()
	cold_open = beat
	var raw_lines: Array = content.cinematic if content.cinematic is Array else []
	var raw_times: Array = content.cinematic_at if content.cinematic_at is Array else []
	for index in raw_lines.size():
		var raw = raw_lines[index]
		if not (raw is Array) or raw.size() < 2:
			continue
		var at := 0.35 + index * 3.0
		if index < raw_times.size() and (raw_times[index] is int or raw_times[index] is float):
			at = maxf(0.0, float(raw_times[index]))
		cinematic_lines.append({"line": [str(raw[0]), str(raw[1])], "at": at})
	if is_instance_valid(cold_open):
		cold_open_start = cold_open.start_at
		finish_at = cold_open.end_at() + 0.4
	else:
		cold_open_start = 0.0
		finish_at = maxf(0.0, _last_cinematic_time() + 0.4)


func _last_cinematic_time() -> float:
	var last := 0.0
	for row: Dictionary in cinematic_lines:
		last = maxf(last, float(row["at"]))
	return last
