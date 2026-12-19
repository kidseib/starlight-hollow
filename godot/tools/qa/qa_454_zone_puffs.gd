extends "res://tools/qa/qa_base.gd"

## Piece 454 / 456 / 460: the rebuilt zone Puffs in all seven zones. Guards the
## contract of the one-mesh Puffs (one Meadow, four Grove, three Words, four
## Cove, three Falls, three Peaks, two Hollow = 20 Puffs):
##   - GLB: four FriendN roots (Friend0..3), each with one mesh node `Body`,
##     one surface, one material, one 128x128 atlas, 0 animations,
##     1,800-3,200 triangles, 0.9-1.3 m wide, 0.85-1.35 m tall, origin at feet.
##   - extracted atlas PNG per Puff is 128x128.
##   - runtime: one textured Body mesh per friend (blob shadow only besides),
##     the six old runtime primitives are gone, the friend is settled as
##     batched, id/position/fact clip are unchanged, and the zap target box
##     (2 x 1.7 x 2 at y 0.7) and keep-out cylinder (layer 1, r 0.78, h 1.5 at
##     y 0.75) are unchanged.
##   - Grove keeps its Bramble beat tie to Friend3 and Peaks its Snow beat tie
##     to Friend0 (the CharacterBeat table in character_beat.gd).
##   - Words keeps the Page Puff story tied to Friend1.
## Fails loud on the old tree (old friends GLBs in every zone: 15 meshes each,
## no atlas).
##
## Run: qa.ps1 -Scenario tools/qa/qa_454_zone_puffs.gd

const EXPECTED := {
	# Piece 460: the Meadow, Words and Hollow Puffs.
	"meadow": {
		"file": "res://assets/models/meadow-friends.glb",
		"friends": [
			["Friend1", "BumblePuff", 21.0, -0.6268681149598287, 6.0, "creature-intro-d1fe1d55"],
		],
	},
	"grove": {
		"file": "res://assets/models/grove-friends.glb",
		"friends": [
			["Friend0", "LeafPuff", -16.0, -0.1395, 28.0, "creature-intro-df8afb45"],
			["Friend1", "FuzzlePuff", 22.0, -0.0331, 26.0, "creature-intro-afaab6a1"],
			["Friend2", "VioletPuff", 6.0, -0.2895, -30.0, "creature-intro-678e40c5"],
			["Friend3", "BramblePuff", 43.2, -0.2243, 19.4, "creature-intro-7297db9c"],
		],
	},
	"words": {
		"file": "res://assets/models/words-friends.glb",
		"friends": [
			["Friend0", "SongPuff", -38.0, -0.5858648358186995, -20.0, "creature-intro-64c0c53f"],
			["Friend1", "PagePuff", 24.0, 0.09504310313082137, 26.0, "creature-intro-17c5f3c7"],
			["Friend2", "CommaPuff", 6.0, 0.21959608103811998, -20.0, "creature-intro-1c3e2802"],
		],
	},
	"cove": {
		"file": "res://assets/models/cove-friends.glb",
		"friends": [
			["Friend0", "PebblePuff", -26.0, 0.8151, 6.0, "creature-intro-58c3d549"],
			["Friend1", "ShellPuff", 24.0, 1.2119, 26.0, "creature-intro-8ff3cd8d"],
			["Friend2", "BubblePuff", 4.0, 0.9418, -20.0, "creature-intro-6a950aed"],
			["Friend3", "TidepoolPuff", 36.4, 1.3263, 6.4, "creature-intro-de96d91b"],
		],
	},
	# Piece 456: the three Falls and three Peaks Puffs.
	"falls": {
		"file": "res://assets/models/falls-friends.glb",
		"friends": [
			["Friend0", "SplashPuff", -18.0, 0.6117, 30.0, "creature-intro-7b103cac"],
			["Friend1", "PebblePuff", 24.0, 0.29592629042896645, 24.0, "creature-intro-42857801"],
			["Friend2", "MintPuff", 0.0, 0.2825588711216813, -32.0, "creature-intro-468f7289"],
		],
	},
	"peaks": {
		"file": "res://assets/models/peaks-friends.glb",
		"friends": [
			["Friend0", "SnowPuff", -16.0, -0.5989, 29.5, "creature-intro-a214b56f"],
			["Friend1", "StarPuff", 22.0, -0.6382722555850837, 30.0, "creature-intro-9afea539"],
			["Friend2", "DreamPuff", 2.0, -0.8029113660731818, -32.0, "creature-intro-ce806536"],
		],
	},
	"hollow": {
		"file": "res://assets/models/hollow-friends.glb",
		"friends": [
			["Friend0", "LanternMoth", -15.0, -0.5312178479669524, -4.0, "creature-intro-228580c0"],
			["Friend1", "DewdropPuff", 16.0, -1.2116812383115723, 13.0, "creature-intro-23a70c56"],
		],
	},
}
const ZONES := ["meadow", "grove", "words", "cove", "falls", "peaks", "hollow"]
# CharacterBeat ties that must stay unchanged: zone -> [friend, beat page id, story clip].
const BEATS := {
	"grove": ["Friend3", "grove-bramble-nap", "story-grove-bramble-nap"],
	"peaks": ["Friend0", "peaks-warm-inside", "story-peaks-warm-inside"],
}
const TRIS_MIN := 1800
const TRIS_MAX := 3200
const WIDTH_MIN := 0.9
const WIDTH_MAX := 1.3
const HEIGHT_MIN := 0.85
const HEIGHT_MAX := 1.35
const ATLAS := 128

var _glb: Dictionary = {}


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	for zone in ZONES:
		_check_zone_files(zone)
		await _check_zone_runtime(zone)
	_complete()


func _glb_json(path: String) -> Dictionary:
	var bytes := FileAccess.get_file_as_bytes(path)
	if bytes.size() < 20:
		return {}
	var json_len := bytes.decode_u32(12)
	if json_len <= 0 or 20 + json_len > bytes.size():
		return {}
	var parsed = JSON.parse_string(bytes.slice(20, 20 + json_len).get_string_from_utf8())
	return parsed if parsed is Dictionary else {}


func _check_zone_files(zone: String) -> void:
	var spec: Dictionary = EXPECTED[zone]
	var glb: Dictionary = _glb_json(spec["file"])
	var nodes: Array = glb.get("nodes", [])
	var meshes: Array = glb.get("meshes", [])
	var materials: Array = glb.get("materials", [])
	var images: Array = glb.get("images", [])
	var accessors: Array = glb.get("accessors", [])
	print("QA454 %s glb nodes=%d meshes=%d materials=%d images=%d anims=%d" % [
		zone, nodes.size(), meshes.size(), materials.size(), images.size(), (glb.get("animations", []) as Array).size()])
	var count: int = (spec["friends"] as Array).size()
	_check(nodes.size() == count * 2, "%s GLB has %d nodes: %d Friend roots and %d Body meshes (%d)" % [zone, count * 2, count, count, nodes.size()])
	_check(meshes.size() == count and materials.size() == count and images.size() == count, "%s GLB has %d meshes, %d materials and %d atlases" % [zone, count, count, count])
	_check((glb.get("animations", []) as Array).is_empty(), "%s GLB carries no animations" % zone)
	var expected_names: Array = []
	for row: Array in spec["friends"]:
		expected_names.append(row[0])
		var friend_node: Dictionary = {}
		for node: Dictionary in nodes:
			if str(node.get("name", "")) == row[0]:
				friend_node = node
		if friend_node.is_empty():
			_check(false, "%s GLB has node %s" % [zone, row[0]])
			continue
		var kids: Array = friend_node.get("children", [])
		_check(kids.size() == 1, "%s %s has exactly one child mesh node (%d)" % [zone, row[0], kids.size()])
		if kids.size() != 1:
			continue
		var child: Dictionary = nodes[int(kids[0])]
		_check(str(child.get("name", "")) == "Body", "%s %s child is named Body" % [zone, row[0]])
		_check(not friend_node.has("mesh") and child.has("mesh"), "%s %s is a root with one Body mesh, not a loose mesh (%s)" % [zone, row[0], str(row[1])])
		if not child.has("mesh"):
			continue
		var mesh: Dictionary = meshes[int(child["mesh"])]
		var prims: Array = mesh.get("primitives", [])
		_check(prims.size() == 1, "%s %s has one surface (%d)" % [zone, row[0], prims.size()])
		if prims.size() != 1:
			continue
		var prim: Dictionary = prims[0]
		var mat: Dictionary = materials[int(prim.get("material", -1))] if materials.size() > 0 else {}
		var mat_name := str(mat.get("name", ""))
		_check(mat_name == str(row[1]) + " atlas", "%s %s material is %s atlas (%s)" % [zone, row[0], str(row[1]), mat_name])
		var pbr: Dictionary = mat.get("pbrMetallicRoughness", {})
		_check(pbr.has("baseColorTexture"), "%s %s material samples its atlas" % [zone, row[0]])
		var pos_acc: Dictionary = accessors[int(prim["attributes"]["POSITION"])]
		var idx_acc: Dictionary = accessors[int(prim["indices"])]
		var mn: Array = pos_acc.get("min", [0, 0, 0])
		var mx: Array = pos_acc.get("max", [0, 0, 0])
		var tris := int(idx_acc.get("count", 0)) / 3
		var width := float(mx[0]) - float(mn[0])
		var height := float(mx[1]) - float(mn[1])
		print("QA454 %s %s %-12s tris=%d verts=%d size=%.3f x %.3f x %.3f min_y=%.3f" % [
			zone, row[0], row[1], tris, int(pos_acc.get("count", 0)), width, height, float(mx[2]) - float(mn[2]), float(mn[1])])
		_check(tris >= TRIS_MIN and tris <= TRIS_MAX, "%s %s (%s) is %d triangles (range %d-%d)" % [zone, row[0], row[1], tris, TRIS_MIN, TRIS_MAX])
		_check(width >= WIDTH_MIN and width <= WIDTH_MAX and height >= HEIGHT_MIN and height <= HEIGHT_MAX,
			"%s %s (%s) is %.2f wide and %.2f tall (width %.1f-%.1f, height %.2f-%.2f)" % [zone, row[0], row[1], width, height, WIDTH_MIN, WIDTH_MAX, HEIGHT_MIN, HEIGHT_MAX])
		_check(float(mn[1]) >= -0.06 and float(mn[1]) <= 0.02, "%s %s origin is at the feet (min y %.3f, range -0.06..0.02)" % [zone, row[0], float(mn[1])])
		var atlas_path := "res://assets/models/%s-friends_%s.png" % [zone, str(row[1])]
		var atlas = load(atlas_path)
		_check(atlas is Texture2D and (atlas as Texture2D).get_width() == ATLAS and (atlas as Texture2D).get_height() == ATLAS,
			"%s %s extracted atlas is a %dx%d image" % [zone, row[0], ATLAS, ATLAS])
	var names_found: Array = []
	for node: Dictionary in nodes:
		if not node.has("mesh"):
			names_found.append(str(node.get("name", "")))
	names_found.sort()
	expected_names.sort()
	_check(names_found == expected_names, "%s GLB roots are %s (%s)" % [zone, str(expected_names), str(names_found)])


func _check_zone_runtime(zone: String) -> void:
	var spec: Dictionary = EXPECTED[zone]
	if not await _go(zone):
		_check(false, "%s zone opens" % zone)
		return
	await _seconds(0.6)
	var island = game.island
	_check(island != null and island.id == zone, "%s runtime is active" % zone)
	if island == null or island.id != zone:
		return
	var count: int = (spec["friends"] as Array).size()
	_check(island.friends.size() == count, "%s has %d friends (%d)" % [zone, count, island.friends.size()])
	var content_friends: Array = game.catalog.zones[zone].friends
	_check(content_friends.size() == count, "%s content keeps %d friend rows (%d)" % [zone, count, content_friends.size()])
	_check(island.friends_by_id.size() == count, "%s friends_by_id has %d entries (%d)" % [zone, count, island.friends_by_id.size()])
	for row: Array in spec["friends"]:
		var fid: String = row[0]
		var puff_name: String = row[1]
		var friend = island.friends_by_id.get(fid)
		if not is_instance_valid(friend):
			_check(false, "%s %s exists in friends_by_id" % [zone, fid])
			continue
		# content row: same id, at and fact clip
		var content_row: Dictionary = {}
		for item: Dictionary in content_friends:
			if str(item.get("id", "")) == fid:
				content_row = item
		var at: Array = content_row.get("at", [])
		var fact: Array = content_row.get("fact", [])
		_check(at.size() == 3 and absf(float(at[0]) - float(row[2])) <= 0.001 and absf(float(at[1]) - float(row[3])) <= 0.001 and absf(float(at[2]) - float(row[4])) <= 0.001,
			"%s %s content position is unchanged (%s)" % [zone, fid, str(at)])
		_check(str(fact[0]) == str(row[5]) and game.catalog.clip(str(row[5])) != null and FileAccess.file_exists("res://assets/adventure_voice/%s.ogg" % str(row[5])),
			"%s %s fact clip is unchanged and shipped (%s)" % [zone, fid, str(fact[0])])
		# position: x/z exact, y the authored y plus only idle bob / hop
		var pos: Vector3 = friend.position
		_check(absf(pos.x - float(row[2])) <= 0.001 and absf(pos.z - float(row[4])) <= 0.001 and absf(pos.y - float(row[3])) <= 0.78,
			"%s %s stands at its authored spot (%.3f, %.3f, %.3f)" % [zone, fid, pos.x, pos.y, pos.z])
		# model: one textured Body mesh, blob shadow is the only other mesh
		# GLB children are all named Body; Godot's importer renames later
		# duplicates Body2..Body4, so match the direct mesh child by prefix.
		var body: MeshInstance3D = null
		for node in friend.get_children():
			if node is MeshInstance3D and (body == null or String(node.name) == "Body") and String(node.name).begins_with("Body"):
				body = node as MeshInstance3D
		_check(body != null and body.mesh != null, "%s %s carries the Body mesh" % [zone, fid])
		var textured := 0
		var extra_meshes := 0
		var body_tris := 0
		for node in friend.find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			if mi == body:
				continue
			extra_meshes += 1
			if mi.name != "ContactShadow":
				extra_meshes += 10
		if body != null and body.mesh != null:
			for s in body.mesh.get_surface_count():
				var mat: Material = body.mesh.surface_get_material(s)
				if mat is BaseMaterial3D and (mat as BaseMaterial3D).albedo_texture != null:
					var tex: Texture2D = (mat as BaseMaterial3D).albedo_texture
					if tex.get_width() == ATLAS and tex.get_height() == ATLAS:
						textured += 1
			_set_tris(body, body_tris)
			for s in body.mesh.get_surface_count():
				var idx: PackedInt32Array = body.mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX]
				body_tris += idx.size() / 3
			var aabb: AABB = body.mesh.get_aabb()
			_check(body.mesh.get_surface_count() == 1, "%s %s Body is one surface (%d)" % [zone, fid, body.mesh.get_surface_count()])
			_check(aabb.size.y >= HEIGHT_MIN and aabb.size.y <= HEIGHT_MAX and aabb.size.x >= WIDTH_MIN and aabb.size.x <= WIDTH_MAX,
				"%s %s Body is %.2f wide and %.2f tall" % [zone, fid, aabb.size.x, aabb.size.y])
		_check(textured == 1, "%s %s Body has exactly one 128x128 textured surface (%d)" % [zone, fid, textured])
		_check(extra_meshes == 1, "%s %s has only the runtime blob shadow beside Body, no old primitives (%d extra meshes)" % [zone, fid, extra_meshes])
		# batched: the one-mesh group is settled as already batched
		_check(friend.has_meta("static_batch_nodes"), "%s %s is settled as batched (one mesh, no batch node)" % [zone, fid])
		# zap target collider
		var target: ZapTarget = null
		var keep_out: StaticBody3D = null
		for node in friend.get_children():
			if node is ZapTarget:
				target = node as ZapTarget
			elif node is StaticBody3D:
				keep_out = node as StaticBody3D
		var box := Vector3.ZERO
		if target != null:
			for node in target.find_children("*", "CollisionShape3D", true, false):
				var shape := (node as CollisionShape3D).shape
				if shape is BoxShape3D:
					box = (shape as BoxShape3D).size
		_check(target != null and box.is_equal_approx(Vector3(2, 1.7, 2)) and absf(target.position.y - 0.7) <= 0.001 and target.collision_layer == 2,
			"%s %s zap target is unchanged: 2 x 1.7 x 2 box at y 0.7 on layer 2 (%s, y %.2f, layer %d)" % [zone, fid, str(box), target.position.y if target != null else -1.0, target.collision_layer if target != null else -1])
		var cyl_r := 0.0
		var cyl_h := 0.0
		var cyl_y := 0.0
		if keep_out != null:
			for node in keep_out.find_children("*", "CollisionShape3D", true, false):
				var cs := node as CollisionShape3D
				if cs.shape is CylinderShape3D:
					cyl_r = (cs.shape as CylinderShape3D).radius
					cyl_h = (cs.shape as CylinderShape3D).height
					cyl_y = cs.position.y
		_check(keep_out != null and keep_out.collision_layer == 1 and is_equal_approx(cyl_r, 0.78) and is_equal_approx(cyl_h, 1.5) and is_equal_approx(cyl_y, 0.75),
			"%s %s keep-out is unchanged: layer 1, r 0.78, h 1.5 at y 0.75 (layer %d, r %.2f, h %.2f, y %.2f)" % [zone, fid, keep_out.collision_layer if keep_out != null else -1, cyl_r, cyl_h, cyl_y])
		print("QA454 %s %s %-12s tris=%d textures=%d extra_meshes=%d meta=%s" % [zone, fid, puff_name, body_tris, textured, extra_meshes, str(friend.has_meta("static_batch_nodes"))])
	# Words Page Puff story: Words-only, tied to Friend1.
	if zone == "words":
		_check(island.get("page_puff_friend") == island.friends_by_id.get("Friend1"), "words keeps the Page Puff story tied to Friend1")
		var story = island.get("page_story")
		_check(story != null and is_instance_valid(story), "words still builds its PagePuffStory stand")
	# CharacterBeat ties: Grove Bramble on Friend3, Peaks Snow on Friend0.
	if BEATS.has(zone):
		var beat_row: Array = BEATS[zone]
		_check(island.get("character_beat_friend") == island.friends_by_id.get(str(beat_row[0])), "%s keeps its CharacterBeat tied to %s" % [zone, str(beat_row[0])])
		var beat = island.get("character_beat")
		_check(beat != null and is_instance_valid(beat), "%s still builds its CharacterBeat prop" % zone)
		_check(str(beat.get("page_id")) == str(beat_row[1]) and str(beat.get("zone")) == zone,
			"%s CharacterBeat page is unchanged (%s, %s)" % [zone, str(beat_row[1]), zone])
		var beat_src := FileAccess.get_file_as_string("res://world/adventure/character_beat.gd")
		_check(beat_src.contains(str(beat_row[1])) and beat_src.contains(str(beat_row[2])), "%s beat ids are unchanged (%s, %s)" % [zone, str(beat_row[1]), str(beat_row[2])])


func _set_tris(_body: MeshInstance3D, _value: int) -> void:
	pass
