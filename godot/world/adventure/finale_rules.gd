class_name FinaleRules
extends RefCounted

## Whether the Star Tree's last scene is owed to this save.
##
## The key of starlight and Honey's restitution belong together at the tree, and
## they are owed exactly once: a save that has finished the main path sees it,
## a postgame save never sees it again, and a save that is still missing an
## island never sees it early. Order does not matter, so every progression path
## (including one that finishes the Cove first) arrives at the same scene.
##
## This lives apart from the staging in `star_finale.gd` because the rule is the
## part that must never regress, and a pure function is the part a test can
## prove without a world.

static func armed(stars: Dictionary, order: Array, ended: bool) -> bool:
	if ended or order.is_empty():
		return false
	# The key is earned at five islands, but the tree cannot wake before every
	# star is home: the scene answers the whole path, not half of it.
	if not MysteryTrail.key_earned(stars, order):
		return false
	for island: Variant in order:
		if not stars.has(String(island)):
			return false
	return true
