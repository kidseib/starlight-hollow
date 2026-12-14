class_name QaClock
extends Node
## 281: every one-shot timed event in the first 45 s, with its wall time.
##
## The 280 runs showed the two stalls stay at ~35 s and ~40 s while the child's
## walk swings by 30 s, so the stall rides a clock, not an approach. This node
## prints what starts and when, so an event can be put beside a stall:
##
##   CLOCK281 node_added class=AudioStreamPlayer3D name=... at=35.02
##   CLOCK281 say "...the line..." at=35.03
##   CLOCK281 opening signal=found at=40.01
##
## It listens to `SceneTree.node_added` (anything created once), to the HUD's
## caption line and to the opening quest's signals. Switch:
## `STARLIGHT_QA_CLOCK=1`. Off in play: nothing is connected unless it is set.

const WINDOW_SEC := 45.0

var t0_msec := 0
var running := false
var seen := 0
## 281: events are buffered, not printed as they happen. Printing 1,870 lines to a
## piped stdout while the game runs costs frames — the first version of this probe
## turned a 1,000 ms stall into a 2,365 ms one and raised the veil from 1,981 to
## 3,159 ms. The buffer goes out in one print at the end of the window.
var rows: Array[String] = []


func _ready() -> void:
	if OS.get_environment("STARLIGHT_QA_CLOCK") != "1":
		set_process(false)
		return
	t0_msec = Time.get_ticks_msec()
	running = true
	print("CLOCK281 on window=%.0fs" % WINDOW_SEC)
	get_tree().node_added.connect(_on_node_added)
	_watch.call_deferred()


func now() -> float:
	return float(Time.get_ticks_msec() - t0_msec) / 1000.0


func _process(_delta: float) -> void:
	if running and now() > WINDOW_SEC + 10.0:
		_stop()


func _stop() -> void:
	running = false
	set_process(false)
	for row in rows:
		print(row)
	print("CLOCK281 done events=%d" % seen)


func _on_node_added(node: Node) -> void:
	if not running:
		return
	var at := now()
	if at > WINDOW_SEC:
		return
	seen += 1
	rows.append("CLOCK281 node_added class=%s name=%s at=%.2f" % [node.get_class(), String(node.name), at])


func _watch() -> void:
	# Wait for the meadow to exist, then watch the two things a clock-driven
	# stall could plausibly be: a spoken line with its caption, and an opening
	# quest step.
	var guard := 0
	while guard < 600 and get_tree().current_scene == null:
		await get_tree().process_frame
		guard += 1
	var scene := get_tree().current_scene
	if scene == null:
		return
	# The caption line is printed from `hud.say` itself, so it is not wired here.
	var opening := scene.find_child("OpeningQuest", true, false)
	if opening != null:
		for sig in ["found", "completed", "starling_found", "rescue_cleared", "rescue_hint", "spark_hint"]:
			if opening.has_signal(sig):
				opening.connect(sig, func(_a = null, _b = null) -> void:
					rows.append("CLOCK281 opening signal=%s at=%.2f" % [sig, now()]))
	else:
		print("CLOCK281 opening=missing")
