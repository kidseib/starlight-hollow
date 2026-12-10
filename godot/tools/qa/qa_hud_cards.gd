extends "res://tools/qa/qa_base.gd"

## The card that covers the lower half at the spawn cannot be seen by a 3D ray: it
## is a 2D CanvasItem drawn over the camera. This probe lists every CanvasItem
## whose screen rect meets the lower middle of the frame, prints its class, layer,
## z index, rect, modulate and texture, then hides each one in turn and reads the
## near-ground mean. The owner is the line whose mean falls toward 0.23.

const LOOK := Vector3(-5.0, -1.0, 21.0)
const RECT := Rect2(0.20, 0.88, 0.60, 0.10)
## The lower middle of the frame, in 0-1 screen coordinates.
const CARD_AREA := Rect2(0.10, 0.45, 0.80, 0.55)


func _scenario() -> void:
	var waited := 0
	while waited < 3600:
		var veil_up: bool = is_instance_valid(game.hud) and game.hud.get_node_or_null("FirstViewWarmupVeil") != null
		if is_instance_valid(explorer) and explorer.active and not veil_up:
			break
		await physics_frame
		waited += 1
	await _seconds(2.0)
	_check(explorer.active, "The world is playing (waited %d frames)" % waited)
	await _place()
	var baseline := await _read("cards-00-all")
	print("CARD baseline near=%.3f" % baseline)
	var view := root.get_visible_rect().size
	var cards: Array[CanvasItem] = []
	for node: Node in root.find_children("*", "CanvasItem", true, false):
		var item := node as CanvasItem
		if item == null or not item.is_visible_in_tree():
			continue
		var rect := _rect_of(item, view)
		if rect.size.x * rect.size.y < 0.10:
			continue
		var area := Rect2(rect.position / view, rect.size / view)
		if not area.intersects(CARD_AREA):
			continue
		cards.append(item)
		var layer := item.get_parent() as CanvasLayer
		print("CARD node path=%s class=%s layer=%d z=%d rect=%s area=%.2f modulate=%s self=%s texture=%s material=%s" % [
			str(item.get_path()), item.get_class(), layer.layer if layer != null else -1, item.z_index,
			str(rect), area.size.x * area.size.y, str(item.modulate), str(item.self_modulate),
			_texture_of(item), _material_of(item)])
	print("CARD candidates=%d" % cards.size())
	# A 3D node that is not a MeshInstance3D is invisible to the mesh rays too:
	# MultiMesh, particles, decals, labels, CSG. List and hide those as well.
	var others: Array[Node3D] = []
	for node: Node in root.find_children("*", "GeometryInstance3D", true, false):
		if node is MeshInstance3D:
			continue
		var item := node as GeometryInstance3D
		if item == null or not item.is_visible_in_tree():
			continue
		var at := item.global_position
		if at.distance_to(explorer.camera.global_position) > 40.0:
			continue
		others.append(item)
		print("CARD_3D path=%s class=%s aabb=%s distance=%.2f material=%s" % [
			str(item.get_path()), item.get_class(), str(item.get_aabb()), at.distance_to(explorer.camera.global_position), "-"])
	print("CARD_3D count=%d" % others.size())
	# The class the sweep above skips: a mesh drawn with no depth test paints over
	# the ground and is still a MeshInstance3D. List those, and Ground itself.
	var overdraw: Array[MeshInstance3D] = []
	for node: Node in root.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item == null or not item.is_visible_in_tree():
			continue
		var mat := item.material_override
		if mat == null and item.mesh != null and item.mesh.get_surface_count() > 0:
			mat = item.mesh.surface_get_material(0)
		var no_depth := false
		var priority := 0
		if mat is BaseMaterial3D:
			no_depth = (mat as BaseMaterial3D).no_depth_test
			priority = (mat as BaseMaterial3D).render_priority
		if not no_depth and priority <= 0 and not str(item.name).contains("Ground"):
			continue
		overdraw.append(item)
		print("CARD_OVERDRAW path=%s no_depth=%s priority=%d distance=%.2f material=%s" % [
			str(item.get_path()), str(no_depth), priority,
			item.global_position.distance_to(explorer.camera.global_position),
			"-" if mat == null else (mat.resource_path if mat.resource_path != "" else mat.get_class())])
	print("CARD_OVERDRAW count=%d" % overdraw.size())
	for i in overdraw.size():
		var was := overdraw[i].visible
		overdraw[i].visible = false
		await _frames(4)
		var value := await _read("overdraw-%02d" % i)
		overdraw[i].visible = was
		print("CARD_OVERDRAW_HIDE %d %s near=%.3f fall=%+.3f" % [i, overdraw[i].name, value, baseline - value])
	for i in others.size():
		var was := others[i].visible
		others[i].visible = false
		await _frames(4)
		var value := await _read("card3d-%02d" % i)
		others[i].visible = was
		print("CARD_3D_HIDE %d %s %s near=%.3f fall=%+.3f" % [i, others[i].get_class(), others[i].name, value, baseline - value])
	for i in cards.size():
		var card := cards[i]
		var was := card.visible
		card.visible = false
		await _frames(4)
		var value := await _read("cards-%02d" % i)
		card.visible = was
		print("CARD_HIDE %d %s %s near=%.3f fall=%+.3f" % [i, card.get_class(), card.name, value, baseline - value])


func _place() -> void:
	var at: Vector3 = explorer.global_position
	var ground: float = game.island._ground_at(at.x, at.z)
	explorer.global_position = Vector3(at.x, ground + 0.05, at.z)
	explorer.camera.global_position = Vector3(at.x, ground + 1.45, at.z)
	explorer.camera.look_at(LOOK, Vector3.UP)
	explorer.camera.make_current()
	await _frames(20)


func _rect_of(item: CanvasItem, view: Vector2) -> Rect2:
	if item is Control:
		return (item as Control).get_global_rect()
	if item is Node2D:
		var at := (item as Node2D).global_position
		return Rect2(at - view * 0.5, view)
	return Rect2(0, 0, view.x, view.y)


func _texture_of(item: CanvasItem) -> String:
	if item is TextureRect:
		var tex := (item as TextureRect).texture
		return "-" if tex == null else tex.resource_path
	if item is Sprite2D:
		var tex := (item as Sprite2D).texture
		return "-" if tex == null else tex.resource_path
	if item is ColorRect:
		return "color=" + str((item as ColorRect).color)
	return "-"


func _material_of(item: CanvasItem) -> String:
	var mat := item.material
	if mat == null:
		return "-"
	return mat.resource_path if mat.resource_path != "" else mat.get_class()


func _read(name: String) -> float:
	_ensure_playing()
	await _frames(10)
	for i in 10:
		await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	image.save_png(out_dir.path_join(name + ".png"))
	var w := image.get_width()
	var h := image.get_height()
	var total := 0.0
	var count := 0
	for y in 10:
		for x in 12:
			var u := RECT.position.x + RECT.size.x * (float(x) + 0.5) / 12.0
			var v := RECT.position.y + RECT.size.y * (float(y) + 0.5) / 10.0
			var c := image.get_pixel(int(u * w) % w, int(v * h) % h)
			total += 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			count += 1
	return total / maxf(count, 1)
