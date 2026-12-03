# Alpha 9.1 release evidence: the opening, the Star Tree before and after the
# restoration, and the Grove arrival. Captures are taken from a real rendered
# scene with the normal HUD; the later beats use the same dev helpers the other
# scenarios use to reach a mid-campaign state without replaying ten minutes.
extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	await _frames(8)
	await _capture("a91-01-title")
	await _press_play()
	await _frames(24)
	await _capture("a91-02-cinematic")
	await _skip_cinematic()
	await _frames(12)
	await _capture("a91-03-meadow-opening")
	await _hold(KEY_W, 1.4)
	await _frames(6)
	await _capture("a91-04-meadow-path")
	_aim_at(Vector3(0, 4.5, 4.0))
	await _frames(6)
	await _capture("a91-05-star-tree-before")

	# Mid-campaign state: the Grove Star shard is in hand, so the tree can be
	# restored in front of the camera.
	game.progress.story["star-shard"] = true
	game.progress.story["mossy-home"] = true
	game.progress.write()
	game._load_island("meadow")
	await _frames(18)
	_aim_at(Vector3(0, 2.0, 9.6))
	await _frames(8)
	await _capture("a91-06-star-waiting")
	game._plant_star()
	await _frames(10)
	await _capture("a91-07-star-restoring")
	await _frames(150)
	explorer.position = Vector3(0, 0.2, 22)
	_aim_at(Vector3(0, 8.6, 4.0))
	await _frames(12)
	await _capture("a91-08-star-restored")

	_cross_arch("grove")
	await _frames(34)
	await _capture("a91-09-grove-arrival")
	var story: Node = game.island.grove_story
	if story and story.get("guardian"):
		var guardian: Node3D = story.guardian
		explorer.position = guardian.global_position + Vector3(2.4, 0.2, 7.0)
		_aim_at(guardian.global_position + Vector3.UP * 1.6)
		await _frames(12)
		await _capture("a91-10-grove-guardian")
	var s_spot := Vector3(-19, 0, 9)
	explorer.position = s_spot + Vector3(2.2, 0.3, 4.4)
	_aim_at(s_spot + Vector3.UP * 1.1)
	await _frames(12)
	await _capture("a91-11-grove-rescue")
