# Piece 552 guard (D8): in the default third-person view with the letter S
# carried, the prompt pill is present at 4.0 m from the sleeping letter U (the
# "Place the letter S in the Sun Arch first" line) and within 4.0 m of the Sun
# Arch itself (the "place the letter S in the Sun Arch" line), in both whisk
# states; and R (Listen) at 4.0 m from U captions the D8 line on the HUD.
#   qa.ps1 -Out build/qa/552/d8 -Scenario tools/qa/qa_552_d8_third_person_prompt.gd
# On 33adf62 the pill checks pass and the R caption fails (the Grove Listen
# line is dropped in the opening arc; see qa_552_d28_grove_carry_s.gd).
# After the 552 fix all checks hold.
extends "res://tools/qa/qa_base.gd"

const GROVE_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[],\"quests\":[],\"return_lights\":[],\"revision\":26,\"shards\":[],\"solved\":[],\"stars\":[],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"grove\"}"


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(GROVE_SAVE)
	f.close()


func _stand(at: Vector3, look: Vector3) -> void:
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.05, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	var want := look - (explorer.global_position + Vector3(0, 1.45, 0))
	explorer.rotation.y = atan2(-want.x, -want.z)
	explorer.look_pitch = atan2(want.y, Vector2(want.x, want.z).length())
	explorer._apply_view()


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	await _frames(8)
	var island: IslandRuntime = game.island
	var hud = game.hud
	var quest: IslandQuest = island.quest
	var story: GroveStory = island.grove_story
	quest._take_item("grove-letter-s", true)
	await _frames(4)
	_check(quest.carrying == "grove-letter-s", "D8: the letter S is carried ('%s')" % quest.carrying)
	_check(explorer.third_person, "D8: the guard stands in the default third-person view")
	var u_node: Node3D = story.entries["grove-letter-u"].node
	var arch: Node3D = quest.target_node
	# Third person, 4.0 m south of the sleeping letter U (the next letter).
	for whisk in [false, true]:
		explorer.using_whisk = whisk
		_stand(Vector3(u_node.global_position.x, 0, u_node.global_position.z + 4.0), u_node.global_position + Vector3(0, 0.6, 0))
		await _frames(15)
		var prompt: String = hud.prompt_text
		print("P552_D8 u third_person whisk=%s gap=%.2f prompt='%s'" % [str(whisk), explorer.position.distance_to(u_node.global_position), prompt])
		_check(prompt.contains("Place the letter S in the Sun Arch first"), "D8: third person at 4.0 m from U, whisk=%s: prompt present ('%s')" % [str(whisk), prompt])
	# R (Listen) in third person at 4.0 m from U, S carried: the HUD caption.
	explorer.using_whisk = true
	_stand(Vector3(u_node.global_position.x, 0, u_node.global_position.z + 4.0), u_node.global_position + Vector3(0, 0.6, 0))
	await _frames(15)
	game.hud.captions_enabled = true
	game.hud.caption.text = ""
	game.hud.caption_time = 0.0
	await _tap(KEY_R)
	await _seconds(1.0)
	await _frames(3)
	var listen_caption := str(game.hud.caption.text)
	var listen_card: bool = game.hud.caption_card.visible
	print("P552_D8 listen third_person caption='%s' card=%s time=%.2f active=%s captions=%s hold=%s" % [listen_caption, str(listen_card), float(game.hud.caption_time), str(explorer.active), str(game.hud.captions_enabled), str(game.hud.captions_held())])
	_check(listen_caption.contains("Place the letter S in the Sun Arch first"), "D8: third person at 4.0 m from U, R shows the caption ('%s')" % listen_caption)
	_check(listen_card, "D8: the caption card is on screen after R (caption_time %.2f)" % float(game.hud.caption_time))
	# Third person, 4.0 m south of the Sun Arch with S carried.
	for whisk in [false, true]:
		explorer.using_whisk = whisk
		_stand(Vector3(arch.global_position.x, 0, arch.global_position.z + 4.0), arch.global_position + Vector3(0, 1.2, 0))
		await _frames(15)
		var prompt: String = hud.prompt_text
		print("P552_D8 arch third_person whisk=%s gap=%.2f prompt='%s'" % [str(whisk), explorer.position.distance_to(arch.global_position), prompt])
		_check(prompt.contains("place the letter S") and prompt.contains("Click"), "D8: third person at 4.0 m from the Sun Arch, whisk=%s: prompt present ('%s')" % [str(whisk), prompt])
		if whisk:
			_check(prompt.contains("Q") and prompt.contains("Stow"), "D8: the whisk-out arch prompt says to stow the Leafwhisk first ('%s')" % prompt)
		else:
			_check(prompt.contains("Sun Arch"), "D8: the stowed arch prompt names the Sun Arch ('%s')" % prompt)
	_complete()
