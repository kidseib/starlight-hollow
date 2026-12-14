extends "res://tools/qa/qa_base.gd"

## 289: walk to both 288 puff spots, on foot. 288 measured that the ground exists
## there and that a chest sphere hits nothing; nobody travelled to either one.
## This probe walks the child in on the ordinary forward key, in two legs per
## zone, and records three things at each spot:
##
##   she stands on the ground there, not on a prop and not in the air
##   the `✧  Puff the wind here` badge comes up at the authored use
##   one puff, aimed at the prop the way a child looks at it, solves the use
##
##   qa.ps1 -Out build/qa/289/walk -Scenario tools/qa/qa_289_walk.gd
##
## The HUD stays visible: the badge is the HUD's own, and a hidden HUD would make
## the second proof impossible to see.

const SPOTS := {
	"falls": Vector3(-27.0, 0.0, 3.0),
	"words": Vector3(-27.0, 0.0, 4.0),
}
## The near leg stops outside the 6.0 m badge radius, so the badge's arrival can
## be told apart from the walk itself.
const FAR_LEG := 7.0
## The near stand: close enough for one puff to reach the prop, and outside the
## 2.6 m ring the loose props stand on.
const NEAR_LEG := 3.8


func _leg(anchor: Vector3, out: float, label: String, max_seconds: float) -> Dictionary:
	var centre := AdventureContent.vec(game.island.definition.center)
	var toward := Vector3(centre.x - anchor.x, 0.0, centre.z - anchor.z).normalized()
	var target := anchor + toward * out
	target.y = float(game.island._ground_at(target.x, target.z)) + 0.12
	var from: Vector3 = explorer.global_position
	var started := Time.get_ticks_msec()
	var ok := await _walk_to(target, 0.9, max_seconds)
	var seconds := (Time.get_ticks_msec() - started) / 1000.0
	var gap: float = explorer.global_position.distance_to(target)
	var walked := Vector2(from.x - explorer.global_position.x, from.z - explorer.global_position.z).length()
	print("WALK289 leg=%s from=%s to=%s target=%s gap=%.2f walked=%.2f s=%.1f ok=%s" % [
		label, str(from.round()), str(explorer.global_position.round()), str(target.round()),
		gap, walked, seconds, str(ok),
	])
	_check(ok and gap <= 0.9, "%s: she walks to %s, %.1f m from where she started (gap %.2f m, %.1f s)" % [
		label, str(target.round()), walked, gap, seconds,
	])
	return {"target": target, "gap": gap, "ok": ok, "seconds": seconds}


func _zone(id: String) -> void:
	var ok := await _go(id)
	_check(ok, "travel to %s" % id)
	await _seconds(0.8)
	if not ok:
		return
	var uses = game.wind_uses
	_check(is_instance_valid(uses) and str(uses.zone_id) == id, "%s has its wind use" % id)
	if not is_instance_valid(uses):
		return
	var anchor: Vector3 = SPOTS[id]
	var ground := float(game.island._ground_at(anchor.x, anchor.z))
	print("WALK289 zone=%s anchor=%s ground=%.2f authored=%s loose=%d" % [
		id, str(anchor.round()), ground,
		str(uses.authored.global_position.round()) if is_instance_valid(uses.authored) else "none",
		uses.loose,
	])
	# The authored prop must stand on the 288 anchor, not somewhere else.
	if is_instance_valid(uses.authored):
		var off: float = Vector2(uses.authored.global_position.x - anchor.x, uses.authored.global_position.z - anchor.z).length()
		_check(off <= 0.10, "%s: the authored prop stands on the 288 anchor (%.2f m off)" % [id, off])
	# Leg 1: the walk in, from wherever she arrived, stopping outside the badge.
	explorer.third_person = true
	await _frames(6)
	await _leg(anchor, FAR_LEG, id + "-approach", 60.0)
	await _frames(20)
	print("WALK289 zone=%s far_hint=%s hint_text=%s" % [id, str(uses.hinted), str(game.hud.hint_text)])
	_check(not uses.hinted, "%s: the badge is still down outside 6 m (hinted=%s)" % [id, str(uses.hinted)])
	await _capture("289-%s-walk-in" % id)
	# Leg 2: the last few metres, the badge, the stand.
	await _leg(anchor, NEAR_LEG, id + "-stand", 20.0)
	await _frames(30)
	var at: Vector3 = explorer.global_position
	# The ray at her own feet can land on a loose prop (it stood 1.5 m tall beside
	# her stand), so the ground she is measured against is the anchor's own ground
	# — the shelf the authored use stands on. The ray's answer is printed beside
	# it so the difference is visible, not hidden.
	var ray_here := float(game.island._ground_at(at.x, at.z))
	var over := at.y - ground
	var on_floor: bool = explorer.is_on_floor()
	print("WALK289 zone=%s stand=%s ground=%.2f ray_here=%.2f feet_over_ground=%.2f on_floor=%s vel=%.2f gap_to_anchor=%.2f hinted=%s hint_text=%s" % [
		id, str(at.round()), ground, ray_here, over, str(on_floor), explorer.velocity.length(),
		Vector2(at.x - anchor.x, at.z - anchor.z).length(), str(uses.hinted), str(game.hud.hint_text),
	])
	_check(on_floor and absf(over) <= 0.50, "%s: she stands on the ground there (feet %.2f m over the anchor's ground %.2f, on_floor=%s)" % [
		id, over, ground, str(on_floor),
	])
	_check(uses.hinted, "%s: the puff badge came up as she walked in" % id)
	_check(str(game.hud.hint_text).contains("Puff"), "%s: the badge reads 'Puff the wind here' (%s)" % [id, str(game.hud.hint_text)])
	await _capture("289-%s-arrived" % id)
	# She looks at the thing she walked to, then puffs. The turn is injected input
	# through the game's own look chain, the same as any child's hand.
	var prop_at: Vector3 = uses.authored.global_position
	await _turn_to(prop_at, 0.08)
	await _pitch_to(prop_at + Vector3(0, 0.40, 0))
	await _frames(4)
	var flat := Vector3(prop_at.x - explorer.global_position.x, 0.0, prop_at.z - explorer.global_position.z)
	var fwd := Vector3(-sin(explorer.rotation.y), 0.0, -cos(explorer.rotation.y))
	print("WALK289 aim zone=%s yaw=%.3f want=%.3f err=%.3f pitch=%.3f dist=%.2f yaw_off_deg=%.1f" % [
		id, explorer.rotation.y, _yaw_to(prop_at), wrapf(_yaw_to(prop_at) - explorer.rotation.y, -PI, PI),
		explorer.look_pitch, flat.length(), rad_to_deg(flat.normalized().angle_to(fwd)),
	])
	_check(flat.normalized().angle_to(fwd) <= 0.10, "%s: she turns to face the prop (%.1f deg off)" % [id, rad_to_deg(flat.normalized().angle_to(fwd))])
	await _frames(2)
	# One puff, one solve.
	var solved_before: bool = uses.authored.solved
	var puffs_before: int = explorer.wind_puffs
	var hits_before: int = uses.authored.hits
	explorer.pending_puff = true
	await _frames(34)
	var solved: bool = uses.authored.solved
	print("WALK289 zone=%s puff before=%s after=%s wind_puffs=%d prop_hits=%d lifts=%d stand_gap=%.2f" % [
		id, str(solved_before), str(solved), explorer.wind_puffs - puffs_before,
		uses.authored.hits - hits_before, explorer.puff_lifts,
		Vector2(explorer.global_position.x - anchor.x, explorer.global_position.z - anchor.z).length(),
	])
	_check(not solved_before, "%s: the use was not already solved before the puff" % id)
	_check(solved, "%s: one puff from the walked stand solves the use" % id)
	_check(explorer.wind_puffs - puffs_before == 1, "%s: exactly one puff went out (%d)" % [id, explorer.wind_puffs - puffs_before])
	await _seconds(0.9)
	await _capture("289-%s-after-puff" % id)


func _scenario() -> void:
	await _wait_control()
	_check(is_instance_valid(explorer) and explorer.active, "control arrives before the walks")
	await _seconds(1.2)
	await _zone("falls")
	await _zone("words")
