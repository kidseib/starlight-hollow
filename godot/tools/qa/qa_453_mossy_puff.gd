extends "res://tools/qa/qa_base.gd"

## Piece 453: the rebuilt Mossy Puff friend. Guards the painted-atlas contract:
## one mesh node `Body`, one surface, one material, one 256x256 atlas,
## 4,000-5,000 triangles, 0.95-1.15 m tall with soles at y = 0, the runtime
## face rig (eyes with aqua iris ring, pupils, glints, brows, cheeks, five-part
## mouth) and glow values intact, the FunPass BonkBuddy share, the Meadow
## placement, collider and voice clip unchanged, and the old mossy_alpha8.glb
## node and tools/build_mossy.py retired.
##
## Run: qa.ps1 -Scenario tools/qa/qa_453_mossy_puff.gd

const GLB_PATH := "res://assets/models/mossy_alpha10.glb"
const ATLAS_PATH := "res://assets/models/mossy_alpha10_atlas.png"
const TRIS_MIN := 4000
const TRIS_MAX := 5000
const HEIGHT_MIN := 0.95
const HEIGHT_MAX := 1.15

var _glb: Dictionary = {}


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	_check_files()
	await _check_rig()
	await _check_meadow()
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


func _check_files() -> void:
	_glb = _glb_json(GLB_PATH)
	var nodes: Array = _glb.get("nodes", [])
	var meshes: Array = _glb.get("meshes", [])
	var materials: Array = _glb.get("materials", [])
	var images: Array = _glb.get("images", [])
	var textures: Array = _glb.get("textures", [])
	print("QA453 glb nodes=%d meshes=%d materials=%d images=%d textures=%d" % [
		nodes.size(), meshes.size(), materials.size(), images.size(), textures.size()])
	_check(nodes.size() == 1 and str(nodes[0].get("name", "")) == "Body" and int(nodes[0].get("mesh", -1)) == 0,
		"the GLB is one mesh node named Body")
	_check(meshes.size() == 1 and (meshes[0].get("primitives", []) as Array).size() == 1,
		"the Body mesh has one surface")
	_check(materials.size() == 1 and str(materials[0].get("name", "")) == "MossyPuff atlas",
		"the GLB has one material (MossyPuff atlas)")
	_check(images.size() == 1 and textures.size() == 1 and str(images[0].get("name", "")) == "atlas",
		"the GLB embeds one atlas image named atlas")
	var mat0: Dictionary = materials[0] if materials.size() > 0 else {}
	var pbr: Dictionary = mat0.get("pbrMetallicRoughness", {})
	_check(pbr.has("baseColorTexture"), "the body material samples the atlas")
	var prims: Array = meshes[0].get("primitives", []) if meshes.size() > 0 else []
	var accessors: Array = _glb.get("accessors", [])
	if prims.size() == 1:
		var prim: Dictionary = prims[0]
		var pos_acc: Dictionary = accessors[int(prim["attributes"]["POSITION"])]
		var idx_acc: Dictionary = accessors[int(prim["indices"])]
		var mn: Array = pos_acc.get("min", [0, 0, 0])
		var mx: Array = pos_acc.get("max", [0, 0, 0])
		var tris := int(idx_acc.get("count", 0)) / 3
		var height := float(mx[1]) - float(mn[1])
		print("QA453 glb tris=%d verts=%d bounds=[%.3f..%.3f, %.3f..%.3f, %.3f..%.3f]" % [
			tris, int(pos_acc.get("count", 0)), float(mn[0]), float(mx[0]),
			float(mn[1]), float(mx[1]), float(mn[2]), float(mx[2])])
		_check(tris >= TRIS_MIN and tris <= TRIS_MAX, "the GLB is %d triangles (range %d-%d)" % [tris, TRIS_MIN, TRIS_MAX])
		_check(height >= HEIGHT_MIN and height <= HEIGHT_MAX, "the GLB is %.3f m tall (range %.2f-%.2f)" % [height, HEIGHT_MIN, HEIGHT_MAX])
		_check(absf(float(mn[1])) <= 0.01, "the GLB soles sit at y = 0 (min y %.4f)" % float(mn[1]))
		_check(absf(float(mn[0]) + float(mx[0])) <= 0.01, "the GLB is centred on x")
	else:
		_check(false, "the GLB primitive is readable")
	var atlas = load(ATLAS_PATH)
	_check(atlas is Texture2D and (atlas as Texture2D).get_width() == 256 and (atlas as Texture2D).get_height() == 256,
		"the extracted atlas is 256x256")
	# The hidden old node and its script are retired, with their allowlist and credit lines.
	_check(not FileAccess.file_exists("res://assets/models/mossy_alpha8.glb"), "the old mossy_alpha8.glb model is gone")
	_check(not FileAccess.file_exists("res://tools/build_mossy.py"), "the old tools/build_mossy.py builder is gone")
	var scene_text := FileAccess.get_file_as_string("res://world/meadow.tscn")
	_check(not scene_text.contains("mossy_alpha8") and not scene_text.contains("res://assets/models/mossy.glb"),
		"meadow.tscn no longer references mossy_alpha8.glb")
	var allow := FileAccess.get_file_as_string("res://tools/qa/windows/pack_allowlist.txt")
	_check(not allow.contains("mossy_alpha8"), "pack_allowlist.txt no longer names mossy_alpha8")
	_check(allow.contains("mossy_alpha10_atlas.png") and allow.contains("mossy_alpha10.glb"),
		"pack_allowlist.txt carries the mossy_alpha10 GLB and its atlas")
	var credits := FileAccess.get_file_as_string("res://ASSET_CREDITS.md")
	_check(credits.contains("Hero friend (piece 453)") and credits.contains("Mushroom_Common") and credits.contains("Plant_7") and credits.contains("Bush_Common_Flowers"),
		"ASSET_CREDITS.md logs the piece 453 bases and edits")


func _body_tris(body: MeshInstance3D) -> int:
	var total := 0
	if body == null or body.mesh == null:
		return 0
	for s in body.mesh.get_surface_count():
		var arrays := body.mesh.surface_get_arrays(s)
		var indices = arrays[Mesh.ARRAY_INDEX]
		if indices != null and indices.size() > 0:
			total += int(indices.size()) / 3
		else:
			total += (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	return total


func _check_rig() -> void:
	var c := StorybookCreature.new()
	root.add_child(c)
	c.setup("mossy")
	await _frames(4)
	_check(c.kind == "mossy" and c.sculpted and c.body != null and c.body.name == "Body",
		"the mossy rig binds the new Body mesh")
	if c.body == null:
		c.queue_free()
		return
	var mesh: Mesh = c.body.mesh
	var mats := {}
	var textured := 0
	for s in mesh.get_surface_count():
		var mat: Material = mesh.surface_get_material(s)
		if mat != null:
			mats[mat.get_instance_id()] = true
			if mat is BaseMaterial3D and (mat as BaseMaterial3D).albedo_texture != null:
				var tex: Texture2D = (mat as BaseMaterial3D).albedo_texture
				if tex.get_width() == 256 and tex.get_height() == 256:
					textured += 1
	var tris := _body_tris(c.body)
	var aabb := mesh.get_aabb()
	print("QA453 rig tris=%d surfaces=%d materials=%d textured=%d aabb=%.3f x %.3f x %.3f at y=%.3f override=%s eyes=%d pupils=%d brows=%d mouth=%d" % [
		tris, mesh.get_surface_count(), mats.size(), textured, aabb.size.x, aabb.size.y, aabb.size.z,
		aabb.position.y, str(c.body.material_override), c.eyes.size(), c.pupils.size(), c.brows.size(), c.mouth.size()])
	_check(mesh.get_surface_count() == 1, "the baked body has one surface")
	_check(mats.size() == 1 and textured == 1, "the baked body has one material with one 256x256 albedo atlas")
	_check(c.body.material_override == null, "the runtime keeps the baked atlas instead of a flat tint")
	_check(tris >= TRIS_MIN and tris <= TRIS_MAX, "the live Body mesh is %d triangles (range %d-%d)" % [tris, TRIS_MIN, TRIS_MAX])
	_check(aabb.size.y >= HEIGHT_MIN and aabb.size.y <= HEIGHT_MAX and absf(aabb.position.y) <= 0.02,
		"the live Body mesh is %.3f m tall with soles at y = 0" % aabb.size.y)
	# The existing runtime face rig and its face parts stay intact.
	_check(c.eyes.size() == 2 and c.pupils.size() == 2 and c.brows.size() == 2 and c.mouth.size() == 5,
		"the face rig keeps two eyes, two pupils, two brows and a five-segment mouth")
	_check(c.face != null and c.face.position.is_equal_approx(Vector3(0, 0.90, 0.02)),
		"the face rig anchor is unchanged")
	_check(c.eyes.size() == 2 and c.eyes[0].get_child_count() == 4,
		"each eye carries sclera, aqua iris, pupil and glint (4 parts)")
	_check(c.head == null and c.arms.is_empty(), "the one-mesh sculpt builds no extra body-part nodes")
	# Glow: colour, range, position and the three mood energies.
	_check(c.glow != null and c.glow.light_color.is_equal_approx(Color("#fff0c2")) and is_equal_approx(c.glow.omni_range, 1.9) and c.glow.position.is_equal_approx(Vector3(0, 0.52, 0.24)),
		"the glow keeps #fff0c2, range 1.9 at (0, 0.52, 0.24)")
	if c.glow != null:
		c.set_mood(StorybookCreature.Mood.CALM)
		c._process(0.016)
		var calm: float = c.glow.light_energy
		c.set_mood(StorybookCreature.Mood.HAPPY)
		c._process(0.016)
		var happy: float = c.glow.light_energy
		c.set_mood(StorybookCreature.Mood.SCARED)
		c._process(0.016)
		var scared: float = c.glow.light_energy
		print("QA453 glow calm=%.2f happy=%.2f scared=%.2f" % [calm, happy, scared])
		_check(is_equal_approx(calm, 0.12) and is_equal_approx(happy, 0.34) and is_zero_approx(scared),
			"glow energy is 0.12 calm / 0.34 happy / 0 scared")
		# Moods still drive the face: happy opens the mouth, scared widens an eye.
		c.set_mood(StorybookCreature.Mood.HAPPY)
		c._process(0.016)
		var happy_mouth: float = c.mouth[0].scale.y
		_check(happy_mouth > 1.15, "a happy mood still opens the mouth (%.2f)" % happy_mouth)
	# BonkBuddy share: the same rig kind at 0.72 fits inside the 1.25 m target.
	var bonk := StorybookCreature.new()
	root.add_child(bonk)
	bonk.setup("mossy")
	bonk.scale = Vector3.ONE * 0.72
	await _frames(2)
	var bonk_size := Vector3.ZERO
	if bonk.body != null and bonk.body.mesh != null:
		bonk_size = bonk.body.mesh.get_aabb().size * 0.72
	print("QA453 bonk size=%.3f x %.3f x %.3f" % [bonk_size.x, bonk_size.y, bonk_size.z])
	_check(bonk.body != null and bonk.body.mesh == c.body.mesh,
		"BonkBuddy shares the same mossy_alpha10.glb body mesh")
	_check(bonk_size.x <= 1.25 and bonk_size.y <= 1.25 and bonk_size.z <= 1.25 and bonk_size.y >= 0.6,
		"the shared BonkBuddy at 0.72 fits its 1.25 m target (%.2f x %.2f x %.2f)" % [bonk_size.x, bonk_size.y, bonk_size.z])
	var fun_text := FileAccess.get_file_as_string("res://world/fun_pass.gd")
	_check(fun_text.contains("StorybookCreature.new()") and fun_text.contains("setup(\"mossy\")") and fun_text.contains("Vector3.ONE * 0.72"),
		"fun_pass.gd still builds BonkBuddy from the mossy kind at 0.72")
	bonk.queue_free()
	c.queue_free()
	await _frames(2)


func _check_meadow() -> void:
	var mossy_creature = game.get("mossy_creature")
	_check(mossy_creature != null and mossy_creature.kind == "mossy" and mossy_creature.sculpted and mossy_creature.body != null,
		"Meadow still has the visible Mossy Puff StorybookCreature on the rebuilt Body")
	if mossy_creature == null:
		return
	var at: Vector3 = mossy_creature.global_position
	print("QA453 meadow at=(%.2f,%.2f,%.2f) rot_y=%.2f mood=%d home=(%.2f,%.2f)" % [
		at.x, at.y, at.z, mossy_creature.rotation.y, mossy_creature.mood, game.mossy_home.x, game.mossy_home.z])
	_check(absf(at.x + 7.8) <= 0.06 and absf(at.z - 18.0) <= 0.06,
		"Mossy Puff still stands at the first sunbeam spot (-7.8, 18.0) on a fresh save")
	_check(absf(mossy_creature.rotation.y - PI) <= 0.01, "Mossy Puff keeps its PI facing")
	_check(mossy_creature.mood == StorybookCreature.Mood.SCARED, "Mossy Puff starts SCARED (held by the three vines)")
	_check(is_instance_valid(game.mossy) and not (game.mossy is MeshInstance3D),
		"the old hidden Mossy scene node is replaced by a plain marker")
	var old_meshes: int = 0
	if is_instance_valid(game.mossy):
		for node in (game.mossy as Node).find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			if mi.mesh != null and mi.mesh.resource_path.contains("mossy"):
				old_meshes += 1
		_check(game.mossy.name == "MossySpot" and game.mossy.get_class() == "Node3D",
			"the retired Mossy scene node is now a plain Node3D marker named MossySpot")
	_check(old_meshes == 0, "the retired Mossy marker carries no old mossy mesh (found %d)" % old_meshes)
	var box_size := Vector3.ZERO
	if game.puff_target != null:
		for node in (game.puff_target as Node).find_children("*", "CollisionShape3D", true, false):
			var shape := (node as CollisionShape3D).shape
			if shape is BoxShape3D:
				box_size = (shape as BoxShape3D).size
	print("QA453 puff_target box=%.2f x %.2f x %.2f layer=%d" % [box_size.x, box_size.y, box_size.z, game.puff_target.collision_layer if game.puff_target != null else -1])
	_check(game.puff_target != null and box_size.is_equal_approx(Vector3(2, 1.65, 2)),
		"Mossy Puff's zap target box is unchanged (2 x 1.65 x 2)")
	_check(game.puff_target != null and game.puff_target.get_parent() == mossy_creature and is_equal_approx(game.puff_target.position.y, 0.68),
		"the zap target stays on the creature at y 0.68")
	var first_beam: Dictionary = game.catalog.zones["meadow"].opening.sunbeams[0]
	var spec_at: Array = first_beam.get("at", [])
	_check(str(first_beam.get("id", "")) == "meadow-sunbeam-mossy" and spec_at.size() == 3 and absf(float(spec_at[0]) + 7.8) <= 0.01 and absf(float(spec_at[2]) - 15.2) <= 0.01,
		"the first sunbeam content row is unchanged at (-7.8, 15.2)")
	_check(FileAccess.file_exists("res://assets/adventure_voice/creature-intro-44a7651a.ogg"), "the Mossy fact voice clip is still shipped")
	_check(game.catalog.clip("creature-intro-44a7651a") != null, "the catalog still loads the Mossy fact clip")
	var meadow_text := FileAccess.get_file_as_string("res://world/meadow.gd")
	_check(meadow_text.contains("This is a Mossy Puff. A Mossy Puff eats sunbeams for breakfast. Munch munch!"),
		"the Mossy caption string is unchanged")
