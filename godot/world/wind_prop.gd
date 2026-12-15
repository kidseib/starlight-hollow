class_name WindProp
extends Node3D

## 287: one thing the wind puff can move. The prop belongs to the `wind_props`
## group, so a blast finds it without a scene scan, and it answers
## `puff_hit(dir, strength) -> bool`.
##
## `weight` is the smallest gust that moves it: 1.0 answers every puff, 0.0
## never moves (a stone post). The Falls log is 0.35, so it is heavy enough to
## read as heavy and light enough that a child's puff still nudges it.
##
## It shows what to do without text: while the child is near, a pinwheel turns,
## a gate sways, a bird hops and a leaf flutters. A puff then finishes the move.

signal moved(kind: String)

const PINWHEEL := "pinwheel"
const GATE := "gate"
const LOG := "log"
const BIRD := "bird"
const LEAF := "leaf"
const PENNANT := "pennant"

var kind := LEAF
var weight := 0.9
var solved := false
var hits := 0
var moved_events := 0
var spin := 0.0
var spin_kick := 0.0
var near := 0.0
var open_angle := 1.35
## The part that turns, swings or rises.
var body: Node3D
## 316: the part a child aims at — the bird, the log, the pinwheel head. The
## prop's own origin stands on the ground, and a puff leaves at chest height, so
## reading the origin cost a ground-level prop 20 deg of aim before the child had
## aimed at all. Falls back to `body`, then to the origin.
var aim_node: Node3D
## Where the moving part rests, in this prop's own space. The bird rises from it.
var body_home := Vector3.ZERO
var home := Vector3.ZERO
var _time := 0.0
var _swing := 0.0
var _swing_v := 0.0
var _rise := 0.0


func _ready() -> void:
	add_to_group("wind_props")
	home = position


## 316: where the puff should aim, and how wide that thing is. The widths are
## the moving part's own size — the log is 2.6 m long, the gate leaf 2.4 m tall —
## so a puff that reaches the edge of a thing counts, and the game's answer and
## the rule that decides it are the same shape.
func aim_point() -> Vector3:
	if is_instance_valid(aim_node):
		return aim_node.global_position
	if is_instance_valid(body):
		return body.global_position
	return global_position


func aim_radius() -> float:
	match kind:
		LOG:
			return 1.15
		GATE:
			return 1.20
		PINWHEEL:
			return 0.80
		BIRD:
			return 0.55
		PENNANT:
			return 0.45
		_:
			return 0.40


## One puff. False means nothing moved, which is also the answer for a prop
## too heavy for this gust.
func puff_hit(_dir: Vector3, strength := 1.0) -> bool:
	if weight <= 0.0:
		return false
	if strength + 0.001 < weight:
		return false
	hits += 1
	spin_kick = minf(1.4, spin_kick + 0.7 + strength * 0.4)
	_swing_v += 1.6 * strength
	if not solved and kind in [PINWHEEL, GATE, LOG, BIRD]:
		solved = true
		moved_events += 1
		moved.emit(kind)
	return true


## The world's own answer to a child who is near: the prop stirs, so the child
## can see which thing the wind is for before she uses it.
func puff_near(amount: float) -> void:
	near = clampf(amount, 0.0, 1.0)


func advance(delta: float) -> void:
	_time += delta
	spin += delta * (0.35 + near * 2.6 + spin_kick * 11.0)
	spin_kick = maxf(0.0, spin_kick - delta * 1.5)
	match kind:
		PINWHEEL:
			if is_instance_valid(body):
				body.rotation.z = spin
		GATE, LOG:
			var target := open_angle if solved else (sin(_time * 1.8) * 0.07 * near)
			_swing_v += (target - _swing) * 34.0 * delta
			_swing_v *= 1.0 - minf(0.9, delta * 5.0)
			_swing += _swing_v * delta
			if is_instance_valid(body):
				body.rotation.y = _swing
		BIRD:
			var want := 1.05 if solved else (0.12 + sin(_time * 6.0) * 0.05 * near)
			_rise = move_toward(_rise, want, delta * (2.6 if solved else 1.2))
			if is_instance_valid(body):
				body.position.y = body_home.y + _rise
				body.rotation.z = sin(_time * (14.0 if solved else 4.0)) * (0.30 if solved else 0.10)
		_:
			if is_instance_valid(body):
				body.rotation.z = sin(_time * 6.4 + home.x) * (0.12 + near * 0.20 + spin_kick * 0.35)


func report() -> Dictionary:
	return {"kind": kind, "weight": weight, "solved": solved, "hits": hits, "moved": moved_events}
