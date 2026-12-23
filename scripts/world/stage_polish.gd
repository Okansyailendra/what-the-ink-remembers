class_name StagePolish
extends Node2D
## Memoles grounding & kedalaman visual Desa Terbakar: tiang jembatan, bayangan kontak prop, dan vignette washi.

@export var floor_surface_y: float = 816.0
@export var add_vignette: bool = true

var _prop_shadow_tex: GradientTexture2D = null


## Menambahkan tiang penyangga jembatan, bayangan dasar seluruh prop, dan vignette tinta halus.
func _ready() -> void:
	_prop_shadow_tex = _create_ellipse_shadow_tex()
	var root: Node = get_parent()
	if root == null:
		return

	_add_bridge_supports(root)
	_add_prop_shadows(root)
	_add_ground_edge_blend(root)
	if add_vignette:
		_add_washi_vignette(root)


## Menambahkan tiang kayu arang Edo di bawah semua platform jembatan agar tidak tampak melayang.
func _add_bridge_supports(root: Node) -> void:
	var platform_names: Array[String] = [
		"ApproachPlatform1",
		"ApproachPlatform2",
		"ArenaPlatformLeft",
		"ArenaPlatformRight",
	]
	for p_name: String in platform_names:
		var plat: Node2D = root.get_node_or_null(p_name) as Node2D
		if plat == null:
			continue
		var post_height: float = maxf(20.0, floor_surface_y - plat.global_position.y)
		var holder: Node2D = Node2D.new()
		holder.name = "SupportPosts"
		holder.z_index = -1

		for x_off: float in [-82.0, 82.0]:
			# Tiang utama kayu hangus dengan outline tinta
			var post: Polygon2D = Polygon2D.new()
			post.polygon = PackedVector2Array([
				Vector2(x_off - 7.0, 6.0),
				Vector2(x_off + 7.0, 6.0),
				Vector2(x_off + 9.0, post_height + 4.0),
				Vector2(x_off - 9.0, post_height + 4.0),
			])
			post.color = Color(0.16, 0.12, 0.10, 0.96)
			holder.add_child(post)

			# Palang penguat diagonal kecil di bawah papan jembatan
			var brace: Polygon2D = Polygon2D.new()
			var dir: float = 1.0 if x_off < 0.0 else -1.0
			brace.polygon = PackedVector2Array([
				Vector2(x_off, 10.0),
				Vector2(x_off + dir * 28.0, 10.0),
				Vector2(x_off + dir * 22.0, 16.0),
				Vector2(x_off, 34.0),
			])
			brace.color = Color(0.13, 0.10, 0.09, 0.92)
			holder.add_child(brace)

			# Bayangan kontak pangkal tiang tepat di jalan batu
			var sh: Sprite2D = Sprite2D.new()
			sh.texture = _prop_shadow_tex
			sh.position = Vector2(x_off, post_height + 2.0)
			sh.scale = Vector2(0.42, 0.55)
			sh.modulate = Color(1.0, 1.0, 1.0, 0.85)
			holder.add_child(sh)

		plat.add_child(holder)


## Menambahkan bayangan kontak elips lembut di dasar rumah, lentera, Kuil, dan pilar arena.
func _add_prop_shadows(root: Node) -> void:
	var targets: Array[Dictionary] = [
		{"path": "SceneryProps/BurnedHouse1", "w": 460.0, "y": 118.0, "a": 0.62},
		{"path": "SceneryProps/StoneLantern1", "w": 118.0, "y": 82.0, "a": 0.68},
		{"path": "SceneryProps/StoneLantern2", "w": 118.0, "y": 82.0, "a": 0.68},
		{"path": "ShrineCheckpoint", "w": 135.0, "y": 76.0, "a": 0.72},
		{"path": "ArenaPillar", "w": 100.0, "y": 60.0, "a": 0.78},
	]
	for item: Dictionary in targets:
		var node: Node2D = root.get_node_or_null(String(item["path"])) as Node2D
		if node == null:
			continue
		var sh: Sprite2D = Sprite2D.new()
		sh.name = "ContactShadow"
		sh.texture = _prop_shadow_tex
		sh.position = Vector2(0.0, float(item["y"]))
		sh.scale = Vector2(float(item["w"]) / 128.0, 0.78)
		sh.modulate = Color(1.0, 1.0, 1.0, float(item["a"]))
		sh.z_index = -1
		node.add_child(sh)


## Menambahkan bayangan gelap tipis di bagian bawah jalan batu agar latar belakang menyatu alami dengan tanah.
func _add_ground_edge_blend(root: Node) -> void:
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(0.08, 0.06, 0.05, 0.0))
	grad.set_color(1, Color(0.08, 0.06, 0.05, 0.36))
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.width = 64
	tex.height = 128
	tex.fill_from = Vector2(0.5, 0.0)
	tex.fill_to = Vector2(0.5, 1.0)
	tex.gradient = grad

	var strip: Sprite2D = Sprite2D.new()
	strip.name = "GroundBackBlend"
	strip.texture = tex
	strip.position = Vector2(1920.0, floor_surface_y - 34.0)
	strip.scale = Vector2(68.0, 0.62)
	strip.z_index = -2
	root.add_child.call_deferred(strip)


## Menambahkan vignette tepi halus bergaya cetak kayu Edo di belakang UI agar komposisi fokus ke tengah.
func _add_washi_vignette(root: Node) -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.name = "WashiVignetteLayer"
	layer.layer = 0

	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(0.12, 0.08, 0.06, 0.0))
	grad.add_point(0.66, Color(0.12, 0.08, 0.06, 0.04))
	grad.set_color(grad.get_point_count() - 1, Color(0.08, 0.05, 0.04, 0.42))

	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.width = 512
	tex.height = 288
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.48)
	tex.fill_to = Vector2(1.0, 0.48)
	tex.gradient = grad

	var rect: TextureRect = TextureRect.new()
	rect.texture = tex
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(rect)
	root.add_child.call_deferred(layer)


## Membuat tekstur bayangan kontak elips hitam tinta yang lembut.
func _create_ellipse_shadow_tex() -> GradientTexture2D:
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.width = 128
	tex.height = 36
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(0.05, 0.03, 0.03, 0.72))
	grad.add_point(0.55, Color(0.05, 0.03, 0.03, 0.34))
	grad.set_color(grad.get_point_count() - 1, Color(0.05, 0.03, 0.03, 0.0))
	tex.gradient = grad
	return tex
