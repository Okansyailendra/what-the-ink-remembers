class_name AmbientEffects
extends Node2D
## Menghidupkan atmosfer Desa Terbakar: bara/abu beterbangan, asap, kabut tipis, kedip cahaya, dan animasi api.

const FLAME_TEXTURES: Array[Texture2D] = [
	preload("res://assets/art/environments/desa_terbakar/flame_1.png"),
	preload("res://assets/art/environments/desa_terbakar/flame_2.png"),
	preload("res://assets/art/environments/desa_terbakar/flame_3.png"),
]

@export var stage_width: float = 3800.0
@export var floor_y: float = 780.0

var _flame_sprites: Array[Sprite2D] = []
var _flame_base_scales: Array[Vector2] = []
var _glow_sprites: Array[Sprite2D] = []
var _mist_layers: Array[Sprite2D] = []
var _anim_time: float = 0.0
var _frame_timer: float = 0.0
var _frame_idx: int = 0


## Membangun lapisan partikel atmosfer, kabut bergerak, dan mengumpulkan seluruh sprite api scene.
func _ready() -> void:
	_collect_flame_sprites(get_parent())
	_spawn_embers()
	_spawn_ash()
	_spawn_smoke_plumes()
	_spawn_glow_halos()
	_spawn_drifting_mist()


## Menganimasikan pergantian frame api, goyang lidah api, kedip cahaya hangat, dan kabut pelan.
func _process(delta: float) -> void:
	_anim_time += delta
	_frame_timer += delta
	if _frame_timer >= 0.11:
		_frame_timer = 0.0
		_frame_idx = (_frame_idx + 1) % FLAME_TEXTURES.size()
		for i: int in range(_flame_sprites.size()):
			var spr: Sprite2D = _flame_sprites[i]
			if is_instance_valid(spr):
				spr.texture = FLAME_TEXTURES[(_frame_idx + i) % FLAME_TEXTURES.size()]

	for i: int in range(_flame_sprites.size()):
		var spr: Sprite2D = _flame_sprites[i]
		if is_instance_valid(spr):
			var base_s: Vector2 = _flame_base_scales[i]
			var pulse: float = 1.0 + sin(_anim_time * 9.5 + float(i) * 1.9) * 0.08
			var sway: float = sin(_anim_time * 6.0 + float(i) * 2.7) * 0.05
			spr.scale = Vector2(base_s.x * (2.0 - pulse) * 0.5 + base_s.x * 0.5, base_s.y * pulse)
			spr.rotation = sway

	for i: int in range(_glow_sprites.size()):
		var g: Sprite2D = _glow_sprites[i]
		if is_instance_valid(g):
			var flicker: float = 0.16 + sin(_anim_time * 7.2 + float(i) * 2.3) * 0.04 + sin(_anim_time * 15.0 + float(i)) * 0.02
			g.modulate.a = clampf(flicker, 0.08, 0.28)

	for i: int in range(_mist_layers.size()):
		var m: Sprite2D = _mist_layers[i]
		if is_instance_valid(m):
			m.position.x -= (16.0 + float(i) * 9.0) * delta
			if m.position.x < -760.0:
				m.position.x = stage_width + 260.0


## Mengumpulkan sprite api dekorasi dan api bahaya arena agar semuanya hidup.
func _collect_flame_sprites(root: Node) -> void:
	if root == null:
		return
	for node: Node in root.find_children("*Flame*", "Sprite2D", true, false):
		var spr: Sprite2D = node as Sprite2D
		if spr != null:
			_flame_sprites.append(spr)
			_flame_base_scales.append(spr.scale)


## Menambahkan partikel bara api oranye yang melayang naik tertiup angin melintasi layar.
func _spawn_embers() -> void:
	var p: CPUParticles2D = CPUParticles2D.new()
	p.name = "EmberParticles"
	p.position = Vector2(stage_width * 0.5, floor_y - 20.0)
	p.amount = 70
	p.lifetime = 5.5
	p.preprocess = 3.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(stage_width * 0.55, 80.0)
	p.direction = Vector2(-0.55, -1.0).normalized()
	p.spread = 28.0
	p.initial_velocity_min = 45.0
	p.initial_velocity_max = 125.0
	p.gravity = Vector2(-18.0, -24.0)
	p.scale_amount_min = 2.5
	p.scale_amount_max = 6.5
	p.z_index = 4
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(1.0, 0.72, 0.28, 0.92))
	grad.add_point(0.55, Color(0.95, 0.36, 0.14, 0.78))
	grad.set_color(1, Color(0.45, 0.14, 0.08, 0.0))
	p.color_ramp = grad
	add_child(p)


## Menambahkan abu tinta kelabu lembut yang melayang pelan di udara.
func _spawn_ash() -> void:
	var p: CPUParticles2D = CPUParticles2D.new()
	p.name = "AshParticles"
	p.position = Vector2(stage_width * 0.5, 220.0)
	p.amount = 55
	p.lifetime = 8.0
	p.preprocess = 4.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(stage_width * 0.55, 240.0)
	p.direction = Vector2(-0.85, 0.35).normalized()
	p.spread = 22.0
	p.initial_velocity_min = 24.0
	p.initial_velocity_max = 62.0
	p.gravity = Vector2(-8.0, 12.0)
	p.scale_amount_min = 2.0
	p.scale_amount_max = 5.0
	p.z_index = 2
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(0.22, 0.19, 0.18, 0.55))
	grad.set_color(1, Color(0.18, 0.16, 0.16, 0.0))
	p.color_ramp = grad
	add_child(p)


## Membuat tekstur gradien radial lembut untuk asap, kabut, dan bara tanpa sudut kotak.
func _create_radial_tex(size: int, center_col: Color, edge_col: Color) -> GradientTexture2D:
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.width = size
	tex.height = size
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	var grad: Gradient = Gradient.new()
	grad.set_color(0, center_col)
	grad.set_color(1, edge_col)
	tex.gradient = grad
	return tex


## Menambahkan kepulan asap tinta lembut berbentuk radial (bukan kotak) dari desa terbakar.
func _spawn_smoke_plumes() -> void:
	var smoke_tex: GradientTexture2D = _create_radial_tex(64, Color(1.0, 1.0, 1.0, 0.85), Color(1.0, 1.0, 1.0, 0.0))
	var smoke_positions: Array[float] = [360.0, 560.0, 1580.0, 2600.0, 3480.0]
	for x_pos: float in smoke_positions:
		var p: CPUParticles2D = CPUParticles2D.new()
		p.position = Vector2(x_pos, floor_y - 140.0)
		p.texture = smoke_tex
		p.amount = 14
		p.lifetime = 5.5
		p.preprocess = 2.5
		p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		p.emission_rect_extents = Vector2(55.0, 14.0)
		p.direction = Vector2(-0.35, -1.0).normalized()
		p.spread = 20.0
		p.initial_velocity_min = 24.0
		p.initial_velocity_max = 52.0
		p.gravity = Vector2(-12.0, -8.0)
		p.scale_amount_min = 0.7
		p.scale_amount_max = 1.65
		p.z_index = -3
		var grad: Gradient = Gradient.new()
		grad.set_color(0, Color(0.14, 0.11, 0.11, 0.22))
		grad.set_color(1, Color(0.2, 0.17, 0.16, 0.0))
		p.color_ramp = grad
		add_child(p)


## Membuat halo cahaya radial hangat berkedip tepat di posisi lentera, api, dan Kuil.
func _spawn_glow_halos() -> void:
	var img: GradientTexture2D = _create_radial_tex(160, Color(1.0, 0.68, 0.28, 1.0), Color(1.0, 0.4, 0.12, 0.0))

	var glow_points: Array[Vector2] = [
		Vector2(140.0, 712.0),
		Vector2(560.0, 778.0),
		Vector2(1580.0, 778.0),
		Vector2(1830.0, 712.0),
		Vector2(2110.0, 720.0),
	]
	for pt: Vector2 in glow_points:
		var spr: Sprite2D = Sprite2D.new()
		spr.texture = img
		spr.position = pt
		spr.scale = Vector2(1.5, 1.5)
		spr.modulate = Color(1.0, 0.72, 0.35, 0.18)
		spr.z_index = -1
		var mat: CanvasItemMaterial = CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		spr.material = mat
		add_child(spr)
		_glow_sprites.append(spr)


## Menambahkan lembaran kabut radial lembut yang bergeser lambat untuk kesan kedalaman parallax.
func _spawn_drifting_mist() -> void:
	var mist_tex: GradientTexture2D = _create_radial_tex(256, Color(0.94, 0.86, 0.75, 0.12), Color(0.94, 0.86, 0.75, 0.0))
	for i: int in range(6):
		var m: Sprite2D = Sprite2D.new()
		m.texture = mist_tex
		m.scale = Vector2(3.6, 0.95)
		m.position = Vector2(float(i) * 740.0, 635.0 + float(i % 2) * 45.0)
		m.z_index = -1
		add_child(m)
		_mist_layers.append(m)
