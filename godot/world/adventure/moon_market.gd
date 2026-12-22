class_name MoonMarket
extends Node3D

signal narrated(line: Array)
signal purchased(confirmation: Array)
signal chimed

const COINS := [10, 20, 50]
var catalog: AdventureContent
var save: AdventureSave
var definition: Dictionary
var quote := -1
var order := -1
var paid := 0
var coins: Array[ZapTarget] = []
var jars: Array[ZapTarget] = []
var tray: Node3D
var balance: Label3D
var owned: Array[Label3D] = []


func setup(data: AdventureContent, progress: AdventureSave) -> void:
	catalog = data
	save = progress
	definition = data.hub.market
	position = AdventureContent.vec(definition.at)
	rotation.y = atan2(-11.0, 8.0)


func _ready() -> void:
	var wood := Scenery.material(Color("#694867"))
	var gold := Scenery.material(Color("#ffd59a"), 0.35)
	var plum := Scenery.material(Color("#a75070"))
	Scenery.box(self, Vector3(6.7, 0.25, 1.63), Vector3(0, 1.11, 0), wood)
	for side in [-2.97, 2.97]:
		Scenery.column(self, 0.13, 3.67, Vector3(side, 1.80, -0.55), wood, 8)
		Scenery.column(self, 0.20, 1.0, Vector3(side, 0.50, 0.55), wood, 8)
	for i in 11:
		var stripe := Scenery.box(self, Vector3(0.60, 0.13, 1.87), Vector3((i - 5) * 0.60, 3.53, 0.05), plum if i % 2 == 0 else gold)
		stripe.rotation.x = -0.21
	_label(self, "Momo’s Wisp Market", Vector3(0, 3.03, 0.99), 0.012)
	for i in definition.items.size():
		var item: Dictionary = definition.items[i]
		var jar := ZapTarget.new(Vector3(1.35, 1.44, 1.03))
		add_child(jar)
		jar.position = Vector3((i - 1.5) * 1.53, 1.82, 0.15)
		jar.set_meta("whisk", true)  # 534: a Leafwhisk click picks the jar too.
		jar.zapped.connect(choose.bind(i))
		jars.append(jar)
		var colors := ["#6ce9db", "#ffc477", "#d0aaff", "#ffa0c8"]
		var glass := Scenery.material(Color(colors[i]), 0.22)
		Scenery.orb(jar, 0.56, Vector3.ZERO, glass).scale = Vector3(1.0, 1.04, 0.75)
		Scenery.column(jar, 0.31, 0.14, Vector3(0, 0.57, 0), gold, 10)
		Scenery.picture(jar, catalog.glyph(item.glyph), 0.74, Vector3(0, 0, 0.49))
		owned.append(_label(jar, "", Vector3(0, -0.42, 0.63), 0.009))
	tray = Node3D.new()
	add_child(tray)
	tray.position = Vector3(0, 0.99, 1.63)
	Scenery.column(tray, 1.39, 0.15, Vector3.ZERO, wood)
	Scenery.ring(tray, 1.32, 0.10, Vector3(0, 0.11, 0), gold)
	balance = _label(tray, "", Vector3(0, -0.28, 0.59), 0.009)
	for i in COINS.size():
		var coin := ZapTarget.new(Vector3(0.78, 0.73, 0.67))
		tray.add_child(coin)
		coin.position = Vector3((i - 1) * 0.88, 0.52, 0.13)
		coin.set_meta("whisk", true)  # 534: a Leafwhisk click adds the coin too.
		coin.zapped.connect(add_coin.bind(i))
		var disc := Scenery.column(coin, 0.34, 0.14, Vector3.ZERO, gold, 18)
		disc.rotation.x = PI / 2
		_label(coin, str(COINS[i]), Vector3(0, 0, 0.13), 0.008)
		coins.append(coin)
	_refresh()


func choose(index: int) -> void:
	var item: Dictionary = definition.items[index]
	if save.upgrades.has(item.id):
		narrated.emit(item.confirmation)
		return
	if quote != index or order == index:
		quote = index
		order = -1
		paid = 0
		narrated.emit(item.quote)
	elif save.sparkles() < int(item.price):
		var short := int(item.price) - save.sparkles()
		narrated.emit(definition.short[short - 1])
	else:
		order = index
		paid = 0
		narrated.emit(item.pay)
	_refresh()


func add_coin(index: int) -> void:
	if order < 0 or COINS[index] + paid > save.sparkles():
		return
	var item: Dictionary = definition.items[order]
	paid += COINS[index]
	chimed.emit()
	if paid >= int(item.price) and save.purchase(item):
		var change := paid - int(item.price)
		order = -1
		quote = -1
		narrated.emit(definition.change[int(change * 0.1)])
		purchased.emit(item.confirmation)
	else:
		narrated.emit(definition.coin[index])
	_refresh()


func _refresh() -> void:
	tray.visible = order >= 0
	for i in coins.size():
		var available: bool = order >= 0 and COINS[i] <= save.sparkles() - paid
		coins[i].visible = available
		coins[i].set_deferred("collision_layer", 2 if available else 0)
	if order >= 0:
		balance.text = "%d / %d     •     ✦ %d" % [paid, definition.items[order].price, save.sparkles()]
	for i in owned.size():
		var item: Dictionary = definition.items[i]
		owned[i].text = "✓" if save.upgrades.has(item.id) else str(int(item.price))


func _label(root: Node3D, label: String, at: Vector3, scale: float) -> Label3D:
	var sign := Label3D.new()
	sign.text = label
	sign.font_size = 42
	sign.pixel_size = scale
	sign.outline_size = 10
	sign.modulate = Color("#fff2c9")
	sign.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	root.add_child(sign)
	sign.position = at
	return sign


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera:
		for jar in jars:
			var offset: Vector3 = camera.global_position - jar.global_position
			jar.global_rotation = Vector3(0, atan2(offset.x, offset.z), 0)
		if is_instance_valid(tray):
			var tray_offset: Vector3 = camera.global_position - tray.global_position
			tray.global_rotation = Vector3(0, atan2(tray_offset.x, tray_offset.z), 0)
	if quote < 0:
		return
	if camera and camera.global_position.distance_to(global_position) > 13.0:
		quote = -1
		order = -1
		paid = 0
		_refresh()
