class_name VfxSpawner
extends RefCounted
## Kumpulan efek visual ringan bergaya tinta sumi-e (percikan hit, debu, gelombang kejut, jejak dash, dan sapuan slash).

static var _hit_spark_tex: GradientTexture2D = null


## Mengembalikan tekstur percikan bulat lembut yang di-cache agar tidak alokasi ulang tiap hit.
static func _get_hit_spark_texture() -> GradientTexture2D:
	if _hit_spark_tex != null:
		return _hit_spark_tex
	var g: Gradient = Gradient.new()
	g.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
	g.add_point(0.45, Color(1.0, 1.0, 1.0, 0.72))
	g.set_color(g.get_point_count() - 1, Color(1.0, 1.0, 1.0, 0.0))
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.width = 24
	tex.height = 24
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.gradient = g
	_hit_spark_tex = tex
	return tex


## Memunculkan percikan tinta/bara bulat lembut singkat pada titik benturan serangan.
static func spawn_hit_burst(parent: Node, world_pos: Vector2, color: Color, amount: int = 12) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var host: Node = parent.get_tree().current_scene
	if host == null:
		return
	var p: CPUParticles2D = CPUParticles2D.new()
	p.top_level = true
	p.global_position = world_pos
	p.texture = _get_hit_spark_texture()
	p.emitting = false
	p.one_shot = true
	p.amount = amount
	p.lifetime = 0.36
	p.explosiveness = 0.92
	p.direction = Vector2(0.0, -0.3)
	p.spread = 180.0
	p.initial_velocity_min = 120.0
	p.initial_velocity_max = 320.0
	p.gravity = Vector2(0.0, 560.0)
	p.scale_amount_min = 0.32
	p.scale_amount_max = 0.68
	p.color = color
	var grad: Gradient = Gradient.new()
	grad.set_color(0, color)
	grad.set_color(1, Color(color.r, color.g, color.b, 0.0))
	p.color_ramp = grad
	host.add_child(p)
	p.emitting = true
	host.get_tree().create_timer(0.55).timeout.connect(p.queue_free)


## Memunculkan kepulan debu halus saat lari, melompat, mendarat, atau berbalik arah.
static func spawn_dust_puff(parent: Node, world_pos: Vector2, count: int = 6, spread_x: float = 130.0) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var host: Node = parent.get_tree().current_scene
	if host == null:
		return
	var p: CPUParticles2D = CPUParticles2D.new()
	p.top_level = true
	p.global_position = world_pos
	p.one_shot = true
	p.amount = count
	p.lifetime = 0.34
	p.explosiveness = 0.88
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(18.0, 4.0)
	p.direction = Vector2(0.0, -1.0)
	p.spread = 78.0
	p.initial_velocity_min = 45.0
	p.initial_velocity_max = spread_x
	p.gravity = Vector2(0.0, -40.0)
	p.scale_amount_min = 5.0
	p.scale_amount_max = 11.0
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(0.86, 0.8, 0.72, 0.58))
	grad.set_color(1, Color(0.76, 0.7, 0.62, 0.0))
	p.color_ramp = grad
	host.add_child(p)
	p.emitting = true
	host.get_tree().create_timer(0.5).timeout.connect(p.queue_free)


## Memunculkan gelombang kejut debu dan bara lebar saat bos mendarat keras (LEAP_SLAM).
static func spawn_slam_shockwave(parent: Node, world_pos: Vector2) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var host: Node = parent.get_tree().current_scene
	if host == null:
		return
	for dir_x: float in [-1.0, 1.0]:
		var p: CPUParticles2D = CPUParticles2D.new()
		p.top_level = true
		p.global_position = world_pos + Vector2(dir_x * 24.0, 0.0)
		p.one_shot = true
		p.amount = 14
		p.lifetime = 0.5
		p.explosiveness = 0.94
		p.direction = Vector2(dir_x, -0.35).normalized()
		p.spread = 28.0
		p.initial_velocity_min = 180.0
		p.initial_velocity_max = 420.0
		p.gravity = Vector2(0.0, 420.0)
		p.scale_amount_min = 6.0
		p.scale_amount_max = 14.0
		var grad: Gradient = Gradient.new()
		grad.set_color(0, Color(0.95, 0.56, 0.25, 0.85))
		grad.set_color(1, Color(0.28, 0.22, 0.2, 0.0))
		p.color_ramp = grad
		host.add_child(p)
		p.emitting = true
		host.get_tree().create_timer(0.7).timeout.connect(p.queue_free)


## Menganimasikan sapuan tebasan Sprite2D (skala melebar, putaran, dan fade-out cepat).
static func animate_slash_sweep(
		owner_node: Node,
		slash_sprite: Sprite2D,
		base_scale: Vector2,
		start_rot: float,
		end_rot: float,
		tint: Color = Color.WHITE,
		duration: float = 0.16
) -> void:
	if owner_node == null or slash_sprite == null:
		return
	slash_sprite.visible = true
	slash_sprite.scale = base_scale * Vector2(0.65, 0.55)
	slash_sprite.rotation = start_rot
	slash_sprite.modulate = Color(tint.r, tint.g, tint.b, 0.98)
	var tw: Tween = owner_node.create_tween()
	tw.set_parallel(true)
	tw.tween_property(slash_sprite, "scale", base_scale * Vector2(1.18, 1.08), duration * 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(slash_sprite, "rotation", end_rot, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(slash_sprite, "modulate:a", 0.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(func() -> void:
		if is_instance_valid(slash_sprite):
			slash_sprite.visible = false
	)


## Memunculkan sapuan tebasan Sprite2D terlepas (top_level) agar tween fade tidak pernah terpotong saat state berakhir.
static func spawn_slash_arc(
		parent: Node,
		world_pos: Vector2,
		facing_dir: int,
		tex: Texture2D,
		base_scale: Vector2,
		start_rot: float,
		end_rot: float,
		tint: Color = Color.WHITE,
		duration: float = 0.22
) -> void:
	if parent == null or tex == null or not parent.is_inside_tree():
		return
	var host: Node = parent.get_tree().current_scene
	if host == null:
		return
	var spr: Sprite2D = Sprite2D.new()
	spr.top_level = true
	spr.texture = tex
	spr.global_position = world_pos
	spr.z_index = 6
	var start_scale: Vector2 = Vector2(base_scale.x * float(facing_dir) * 0.62, base_scale.y * 0.58)
	var end_scale: Vector2 = Vector2(base_scale.x * float(facing_dir) * 1.24, base_scale.y * 1.1)
	spr.scale = start_scale
	spr.rotation = start_rot * float(facing_dir)
	spr.modulate = Color(tint.r, tint.g, tint.b, 0.96)
	host.add_child(spr)
	var tw: Tween = spr.create_tween()
	tw.set_parallel(true)
	tw.tween_property(spr, "scale", end_scale, duration * 0.45).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(spr, "rotation", end_rot * float(facing_dir), duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(spr, "modulate:a", 0.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(spr.queue_free)


## Menambahkan bayangan kontak elips lembut tepat di bawah kaki karakter agar tidak terlihat melayang.
static func add_ground_shadow(parent: Node2D, width_px: float, y_offset: float) -> Sprite2D:
	if parent == null:
		return null
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.width = 128
	tex.height = 32
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(0.06, 0.04, 0.04, 0.52))
	grad.set_color(1, Color(0.06, 0.04, 0.04, 0.0))
	tex.gradient = grad
	var shadow: Sprite2D = Sprite2D.new()
	shadow.name = "GroundShadow"
	shadow.texture = tex
	shadow.position = Vector2(0.0, y_offset)
	shadow.scale = Vector2(width_px / 128.0, 0.65)
	shadow.z_index = -1
	parent.add_child(shadow)
	return shadow


## Memunculkan 3 cakaran raksasa tinta merah-bara khusus jurus Cakar Oni (jauh berbeda dari tebasan biasa).
static func spawn_oni_claw_rend(parent: Node, world_pos: Vector2, facing_dir: int) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var host: Node = parent.get_tree().current_scene
	if host == null:
		return
	var holder: Node2D = Node2D.new()
	holder.top_level = true
	holder.global_position = world_pos
	holder.scale.x = float(facing_dir)
	holder.z_index = 8
	host.add_child(holder)

	# 3 goresan cakar melengkung bertingkat dengan outline tinta hitam & inti bara merah-emas
	var offsets: Array[Vector2] = [Vector2(-12.0, -34.0), Vector2(4.0, -8.0), Vector2(-6.0, 20.0)]
	var lengths: Array[float] = [108.0, 132.0, 102.0]
	for i: int in range(3):
		var y_base: float = offsets[i].y
		var x_base: float = offsets[i].x
		var ln: float = lengths[i]
		# Lapisan luar hitam-merah gelap
		var outer: Polygon2D = Polygon2D.new()
		outer.polygon = PackedVector2Array([
			Vector2(x_base - 18.0, y_base - 12.0),
			Vector2(x_base + ln * 0.45, y_base - 16.0),
			Vector2(x_base + ln, y_base + 22.0),
			Vector2(x_base + ln * 0.42, y_base + 4.0),
		])
		outer.color = Color(0.14, 0.04, 0.04, 0.96)
		holder.add_child(outer)

		# Lapisan dalam merah bara menyala
		var inner: Polygon2D = Polygon2D.new()
		inner.polygon = PackedVector2Array([
			Vector2(x_base - 6.0, y_base - 7.0),
			Vector2(x_base + ln * 0.46, y_base - 9.0),
			Vector2(x_base + ln * 0.94, y_base + 18.0),
			Vector2(x_base + ln * 0.42, y_base + 1.0),
		])
		inner.color = Color(1.0, 0.34 if i != 1 else 0.52, 0.16, 0.98)
		holder.add_child(inner)

	holder.scale = Vector2(float(facing_dir) * 0.45, 0.65)
	var tw: Tween = holder.create_tween()
	tw.set_parallel(true)
	tw.tween_property(holder, "scale", Vector2(float(facing_dir) * 1.18, 1.12), 0.14).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(holder, "global_position:x", world_pos.x + float(facing_dir) * 42.0, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(holder, "modulate:a", 0.0, 0.34).set_delay(0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(holder.queue_free)

	spawn_hit_burst(parent, world_pos + Vector2(float(facing_dir) * 52.0, 0.0), Color(1.0, 0.38, 0.16, 1.0), 18)
	spawn_hit_burst(parent, world_pos + Vector2(float(facing_dir) * 40.0, 8.0), Color(0.14, 0.06, 0.08, 0.95), 10)
	spawn_slam_shockwave(parent, world_pos + Vector2(float(facing_dir) * 26.0, 38.0))


## Memunculkan cincin segel emas berputar saat Player melempar jimat Ofuda Segel.
static func spawn_ofuda_cast_seal(parent: Node, world_pos: Vector2) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var host: Node = parent.get_tree().current_scene
	if host == null:
		return
	var ring: Node2D = Node2D.new()
	ring.top_level = true
	ring.global_position = world_pos
	ring.z_index = 7
	host.add_child(ring)

	var circle: Line2D = Line2D.new()
	circle.width = 4.0
	circle.default_color = Color(1.0, 0.84, 0.38, 0.96)
	circle.closed = true
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in range(16):
		var ang: float = TAU * float(i) / 16.0
		pts.append(Vector2(cos(ang) * 28.0, sin(ang) * 28.0))
	circle.points = pts
	ring.add_child(circle)

	var rune: Line2D = Line2D.new()
	rune.width = 3.0
	rune.default_color = Color(0.86, 0.24, 0.2, 0.92)
	rune.closed = true
	rune.points = PackedVector2Array([Vector2(0, -24), Vector2(24, 0), Vector2(0, 24), Vector2(-24, 0)])
	ring.add_child(rune)

	ring.scale = Vector2(0.35, 0.35)
	var tw: Tween = ring.create_tween()
	tw.set_parallel(true)
	tw.tween_property(ring, "scale", Vector2(1.45, 1.45), 0.26).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(ring, "rotation", 1.15, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(ring, "modulate:a", 0.0, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(ring.queue_free)


## Memunculkan ledakan segel kertas emas & merah saat proyektil Ofuda mengenai target.
static func spawn_ofuda_impact(parent: Node, world_pos: Vector2) -> void:
	spawn_ofuda_cast_seal(parent, world_pos)
	spawn_hit_burst(parent, world_pos, Color(1.0, 0.86, 0.36, 1.0), 16)
	spawn_hit_burst(parent, world_pos, Color(0.85, 0.22, 0.18, 0.96), 10)


## Memunculkan kilau kesiapan tangkis tepat di bilah pedang (menggantikan garis lengkung kuning polos).
static func spawn_parry_shield_arc(parent: Node, world_pos: Vector2, facing_dir: int, duration: float = 0.22) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var host: Node = parent.get_tree().current_scene
	if host == null:
		return
	var fx: Node2D = Node2D.new()
	fx.top_level = true
	fx.global_position = world_pos
	fx.scale.x = float(facing_dir)
	fx.z_index = 9
	host.add_child(fx)

	# Kilau bintang kecil di pangkal pedang + semburat lembut siap tangkis
	var glint_h: Polygon2D = Polygon2D.new()
	glint_h.polygon = PackedVector2Array([Vector2(-24, 0), Vector2(0, -4), Vector2(24, 0), Vector2(0, 4)])
	glint_h.color = Color(1.0, 0.96, 0.72, 0.95)
	fx.add_child(glint_h)

	var glint_v: Polygon2D = Polygon2D.new()
	glint_v.polygon = PackedVector2Array([Vector2(0, -28), Vector2(4, 0), Vector2(0, 28), Vector2(-4, 0)])
	glint_v.color = Color(1.0, 0.88, 0.42, 0.92)
	fx.add_child(glint_v)

	var tw: Tween = fx.create_tween()
	tw.set_parallel(true)
	tw.tween_property(fx, "scale", Vector2(float(facing_dir) * 1.25, 1.25), 0.08).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(fx, "modulate:a", 0.0, maxf(0.12, duration)).set_delay(0.05).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(fx.queue_free)


## Memunculkan benturan tangkis adaptif sesuai jenis senjata (wood, blade, heavy_club, magic) & bobot serangan.
static func spawn_parry_clash_burst(parent: Node, world_pos: Vector2, weapon_kind: StringName = &"blade", impact_weight: float = 1.0) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var host: Node = parent.get_tree().current_scene
	if host == null:
		return
	var fx: Node2D = Node2D.new()
	fx.top_level = true
	fx.global_position = world_pos
	fx.z_index = 10
	host.add_child(fx)

	var c_core: Color = Color(1.0, 0.96, 0.72, 1.0)
	var c_ring: Color = Color(1.0, 0.86, 0.34, 0.96)
	var c_spark: Color = Color(1.0, 0.72, 0.28, 0.96)
	var end_scale: float = clampf(1.0 + impact_weight * 0.75, 1.25, 2.35)
	var spark_count: int = 16

	match weapon_kind:
		&"wood":
			c_core = Color(1.0, 0.94, 0.76, 0.98)
			c_ring = Color(0.92, 0.78, 0.44, 0.9)
			c_spark = Color(0.84, 0.64, 0.36, 0.92)
			spark_count = 10
		&"heavy_club":
			c_core = Color(1.0, 0.94, 0.56, 1.0)
			c_ring = Color(1.0, 0.48, 0.22, 0.98)
			c_spark = Color(1.0, 0.68, 0.2, 1.0)
			spark_count = 26
			spawn_slam_shockwave(parent, world_pos + Vector2(0.0, 42.0))
		&"magic":
			c_core = Color(0.82, 0.96, 1.0, 1.0)
			c_ring = Color(0.45, 0.82, 1.0, 0.95)
			c_spark = Color(0.55, 0.72, 1.0, 0.95)
			spark_count = 14

	var cross_h: Polygon2D = Polygon2D.new()
	cross_h.polygon = PackedVector2Array([Vector2(-68, 0), Vector2(0, -8), Vector2(68, 0), Vector2(0, 8)])
	cross_h.color = c_core
	fx.add_child(cross_h)

	var cross_v: Polygon2D = Polygon2D.new()
	cross_v.polygon = PackedVector2Array([Vector2(0, -56), Vector2(7, 0), Vector2(0, 56), Vector2(-7, 0)])
	cross_v.color = c_ring
	fx.add_child(cross_v)

	var ring: Line2D = Line2D.new()
	ring.width = 4.0 + impact_weight * 1.8
	ring.default_color = c_ring
	ring.closed = true
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in range(18):
		var ang: float = TAU * float(i) / 18.0
		pts.append(Vector2(cos(ang) * 26.0, sin(ang) * 26.0))
	ring.points = pts
	fx.add_child(ring)

	fx.scale = Vector2(0.4, 0.4)
	var tw: Tween = fx.create_tween()
	tw.set_parallel(true)
	tw.tween_property(fx, "scale", Vector2(end_scale, end_scale), 0.22 + impact_weight * 0.04).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(fx, "rotation", 0.36, 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(fx, "modulate:a", 0.0, 0.26 + impact_weight * 0.05).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(fx.queue_free)

	spawn_hit_burst(parent, world_pos, c_core, spark_count)
	spawn_hit_burst(parent, world_pos, c_spark, maxi(6, spark_count / 2))


## Memunculkan teks pendek mengambang di dunia (seperti "TANGKIS!", "PARRY!", "TANGKIS BERAT!").
static func spawn_floating_label(parent: Node, world_pos: Vector2, text: String, color: Color, font_size: int = 19) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var host: Node = parent.get_tree().current_scene
	if host == null:
		return
	var lbl: Label = Label.new()
	lbl.text = text
	lbl.global_position = world_pos + Vector2(-90.0, -14.0)
	lbl.size = Vector2(180.0, 30.0)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.z_index = 22
	var f: SystemFont = SystemFont.new()
	f.font_names = PackedStringArray(["Liberation Serif", "FreeSerif", "Noto Serif", "Georgia", "serif"])
	f.font_weight = 700
	lbl.add_theme_font_override("font", f)
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.03, 0.98))
	lbl.add_theme_constant_override("outline_size", 5)
	host.add_child(lbl)
	var tw: Tween = lbl.create_tween()
	tw.tween_property(lbl, "global_position:y", lbl.global_position.y - 36.0, 0.56).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(lbl, "modulate:a", 0.0, 0.56).set_delay(0.16)
	tw.tween_callback(lbl.queue_free)


## Memunculkan bayangan jejak singkat saat Player melakukan Dash.
static func spawn_afterimage(parent: Node, world_pos: Vector2, scale_vec: Vector2, tex: Texture2D, tint: Color) -> void:
	if parent == null or tex == null or not parent.is_inside_tree():
		return
	var host: Node = parent.get_tree().current_scene
	if host == null:
		return
	var ghost: Sprite2D = Sprite2D.new()
	ghost.top_level = true
	ghost.texture = tex
	ghost.global_position = world_pos
	ghost.scale = scale_vec
	ghost.modulate = Color(tint.r, tint.g, tint.b, 0.42)
	ghost.z_index = -1
	host.add_child(ghost)
	var tw: Tween = ghost.create_tween()
	tw.tween_property(ghost, "modulate:a", 0.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(ghost.queue_free)
