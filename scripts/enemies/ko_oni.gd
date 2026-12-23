class_name KoOni
extends CharacterBody2D
## Musuh bawahan Bos 1 di Desa Terbakar: Oni kecil dengan patroli, pengejaran, dan serangan telegraf warna.

enum EnemyState {
	PATROL,
	CHASE,
	TELEGRAPH,
	ATTACK,
	STAGGER,
	DEAD,
}

@export var max_hp: int = 35
@export var attack_damage: int = 10
@export var patrol_speed: float = 115.0
@export var chase_speed: float = 190.0
@export var patrol_distance: float = 160.0
@export var detect_range: float = 340.0
@export var attack_range: float = 84.0
@export var telegraph_duration: float = 0.55
@export var attack_duration: float = 0.18
@export var attack_cooldown: float = 1.35
@export var gravity: float = 1550.0
@export var knockback_friction: float = 1600.0

@onready var body_collision: CollisionShape2D = $CollisionShape2D
@onready var visual_root: Node2D = $VisualRoot
@onready var sprite: Sprite2D = $VisualRoot/Sprite2D
@onready var telegraph_badge: ColorRect = $VisualRoot/TelegraphBadge
@onready var slash_sprite: Sprite2D = $VisualRoot/SlashSprite
@onready var hurtbox: HurtboxComponent = $HurtboxComponent
@onready var attack_hitbox: HitboxComponent = $VisualRoot/AttackHitbox

var current_hp: int = 35
var _state: EnemyState = EnemyState.PATROL
var _state_timer: float = 0.0
var _cooldown_timer: float = 0.4
var _facing_dir: int = -1
var _spawn_x: float = 0.0
var _next_is_gold: bool = true
var _anim_time: float = 0.0
var _player_ref: Node2D = null
var _base_sprite_scale: Vector2 = Vector2(0.19, 0.19)
var _squash_scale: Vector2 = Vector2.ONE
var _base_slash_scale: Vector2 = Vector2(0.16, 0.18)
var _anim_sprite: AnimatedSprite2D = null
var _anim_base_scale: Vector2 = Vector2(0.32, 0.32)
var _use_frame_anim: bool = false
var _feet_offset_local: float = 206.0
var _body_half_h: float = 36.0
var _hp_bar_root: Node2D = null
var _hp_bar_prog: TextureProgressBar = null
var _hp_bar_label: Label = null
var _hp_bar_max_w: float = 90.0


## Menyiapkan HP, referensi Player, serta sinyal hurtbox dan parry.
func _ready() -> void:
	current_hp = max_hp
	_spawn_x = global_position.x
	if sprite != null:
		_base_sprite_scale = sprite.scale
	if slash_sprite != null:
		_base_slash_scale = slash_sprite.scale
	if hurtbox != null:
		hurtbox.damage_received.connect(_on_damage_received)
	if attack_hitbox != null:
		attack_hitbox.hit_parried.connect(_on_attack_parried)
		attack_hitbox.deactivate()
	if telegraph_badge != null:
		telegraph_badge.visible = false
	if slash_sprite != null:
		slash_sprite.visible = false
	_player_ref = get_tree().get_first_node_in_group("player") as Node2D
	_setup_frame_animation()
	_setup_overhead_hp_bar()
	_apply_facing()


## Membangun bar HP goresan kuas sumi-e tipis di atas kepala musuh (berlaku untuk semua bawahan).
func _setup_overhead_hp_bar() -> void:
	var root: Node2D = Node2D.new()
	root.name = "OverheadHPBar"
	root.position = Vector2(0.0, -_body_half_h - 54.0)
	root.z_index = 12
	root.visible = false

	var prog: TextureProgressBar = TextureProgressBar.new()
	prog.size = Vector2(_hp_bar_max_w, 15.0)
	prog.position = Vector2(-_hp_bar_max_w * 0.5, -7.5)
	prog.nine_patch_stretch = true
	prog.max_value = float(maxi(1, max_hp))
	prog.value = float(current_hp)
	var bg_path: String = "res://assets/art/ui/hud_brush/enemy_brush_bg.png"
	var fill_path: String = "res://assets/art/ui/hud_brush/enemy_brush_fill.png"
	if ResourceLoader.exists(bg_path):
		prog.texture_under = load(bg_path) as Texture2D
	if ResourceLoader.exists(fill_path):
		prog.texture_progress = load(fill_path) as Texture2D
	root.add_child(prog)

	var lbl: Label = Label.new()
	lbl.position = Vector2(-46.0, -25.0)
	lbl.size = Vector2(92.0, 18.0)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 14)
	lbl.add_theme_color_override("font_color", Color(0.99, 0.96, 0.88, 1.0))
	lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.03, 1.0))
	lbl.add_theme_constant_override("outline_size", 4)
	root.add_child(lbl)

	add_child(root)
	_hp_bar_root = root
	_hp_bar_prog = prog
	_hp_bar_label = lbl
	_refresh_overhead_hp_bar()


## Memperbarui lebar bar kuas HP dan teks angka di atas kepala musuh.
func _refresh_overhead_hp_bar() -> void:
	if _hp_bar_root == null or _hp_bar_prog == null or _hp_bar_label == null:
		return
	_hp_bar_prog.max_value = float(maxi(1, max_hp))
	_hp_bar_prog.value = float(clampi(current_hp, 0, maxi(1, max_hp)))
	_hp_bar_label.text = "%d/%d" % [current_hp, max_hp]
	_hp_bar_root.visible = current_hp > 0 and (current_hp < max_hp or _state in [EnemyState.CHASE, EnemyState.TELEGRAPH, EnemyState.ATTACK, EnemyState.STAGGER])


## Membangun AnimatedSprite2D (walk 4-frame, run 4-frame saat mengejar bila tersedia, windup, attack).
func _setup_frame_animation() -> void:
	var is_skel: bool = sprite != null and sprite.texture != null and sprite.texture.resource_path.contains("skeleton")
	var prefix: String = "skel" if is_skel else "ko_oni"
	var frames_dir: String = "res://assets/art/enemies/desa_terbakar/frames/"
	if not ResourceLoader.exists("%s%s_0.png" % [frames_dir, prefix]):
		return

	var sf: SpriteFrames = SpriteFrames.new()
	sf.remove_animation("default")

	# Gunakan strip 4-frame walk asli bila tersedia, jika belum pakai fallback 2-frame lama
	sf.add_animation("walk")
	sf.set_animation_loop("walk", true)
	if ResourceLoader.exists("%s%s_walk_0.png" % [frames_dir, prefix]):
		sf.set_animation_speed("walk", 6.5)
		for i: int in range(4):
			var tex_w: Texture2D = load("%s%s_walk_%d.png" % [frames_dir, prefix, i]) as Texture2D
			if tex_w != null:
				sf.add_frame("walk", tex_w)
	else:
		sf.set_animation_speed("walk", 5.5)
		for i: int in [0, 1]:
			var tex_fb: Texture2D = load("%s%s_%d.png" % [frames_dir, prefix, i]) as Texture2D
			if tex_fb != null:
				sf.add_frame("walk", tex_fb)

	# Gunakan strip 4-frame run/chase asli bila tersedia
	if ResourceLoader.exists("%s%s_run_0.png" % [frames_dir, prefix]):
		sf.add_animation("run")
		sf.set_animation_speed("run", 9.5)
		sf.set_animation_loop("run", true)
		for i: int in range(4):
			var tex_r: Texture2D = load("%s%s_run_%d.png" % [frames_dir, prefix, i]) as Texture2D
			if tex_r != null:
				sf.add_frame("run", tex_r)

	sf.add_animation("windup")
	sf.set_animation_loop("windup", false)
	var w_tex: Texture2D = load("%s%s_2.png" % [frames_dir, prefix]) as Texture2D
	if w_tex != null:
		sf.add_frame("windup", w_tex)
	sf.add_animation("attack")
	sf.set_animation_loop("attack", false)
	var a_tex: Texture2D = load("%s%s_3.png" % [frames_dir, prefix]) as Texture2D
	if a_tex != null:
		sf.add_frame("attack", a_tex)

	_feet_offset_local = 216.0 if is_skel else 203.0
	_body_half_h = 41.0 if is_skel else 36.0
	_anim_base_scale = Vector2(0.325, 0.325) if is_skel else Vector2(0.32, 0.32)

	var anim: AnimatedSprite2D = AnimatedSprite2D.new()
	anim.name = "EnemyAnim"
	anim.sprite_frames = sf
	anim.scale = _anim_base_scale
	anim.position = Vector2(0.0, _body_half_h - _feet_offset_local * _anim_base_scale.y)
	anim.play("walk")
	if visual_root != null:
		visual_root.add_child(anim)
	else:
		add_child(anim)
	_anim_sprite = anim
	_use_frame_anim = true

	if sprite != null:
		sprite.visible = false
	if telegraph_badge != null:
		telegraph_badge.visible = false
	VfxSpawner.add_ground_shadow(self, 86.0, _body_half_h)


## Memproses fisika, AI gerak/serang, dan animasi goyang ringan tiap frame fisika.
func _physics_process(delta: float) -> void:
	if _state == EnemyState.DEAD:
		return

	_anim_time += delta
	if not is_on_floor():
		velocity.y += gravity * delta
	if _cooldown_timer > 0.0:
		_cooldown_timer = maxf(0.0, _cooldown_timer - delta)
	if _player_ref == null:
		_player_ref = get_tree().get_first_node_in_group("player") as Node2D

	match _state:
		EnemyState.PATROL:
			_process_patrol()
		EnemyState.CHASE:
			_process_chase()
		EnemyState.TELEGRAPH:
			velocity.x = move_toward(velocity.x, 0.0, knockback_friction * delta)
			_state_timer -= delta
			if _state_timer <= 0.0:
				_enter_attack()
		EnemyState.ATTACK:
			velocity.x = move_toward(velocity.x, 0.0, knockback_friction * delta)
			_state_timer -= delta
			if _state_timer <= 0.0:
				_exit_attack()
		EnemyState.STAGGER:
			velocity.x = move_toward(velocity.x, 0.0, knockback_friction * delta)
			_state_timer -= delta
			if _state_timer <= 0.0:
				_state = EnemyState.CHASE
				if sprite != null:
					sprite.modulate = Color.WHITE

	move_and_slide()
	_update_sprite_bob()


## Berpatroli bolak-balik di sekitar titik awal hingga melihat Player.
func _process_patrol() -> void:
	velocity.x = float(_facing_dir) * patrol_speed
	if global_position.x <= _spawn_x - patrol_distance:
		_facing_dir = 1
		_apply_facing()
	elif global_position.x >= _spawn_x + patrol_distance:
		_facing_dir = -1
		_apply_facing()
	elif is_on_wall():
		_facing_dir = -_facing_dir
		_apply_facing()

	if _can_see_player():
		_state = EnemyState.CHASE


## Mengejar Player hingga masuk jarak tebasan gada.
func _process_chase() -> void:
	if not _can_see_player():
		_state = EnemyState.PATROL
		return
	var dx: float = _player_ref.global_position.x - global_position.x
	_facing_dir = 1 if dx >= 0.0 else -1
	_apply_facing()
	if absf(dx) <= attack_range and _cooldown_timer <= 0.0:
		_enter_telegraph()
		return
	velocity.x = float(_facing_dir) * chase_speed


## Memulai jeda ancang-ancang ber-telegraf merah/emas sebelum memukul.
func _enter_telegraph() -> void:
	_state = EnemyState.TELEGRAPH
	_state_timer = telegraph_duration
	velocity.x = 0.0
	var tele_color: Color = Color(1.0, 0.85, 0.22, 1.0) if _next_is_gold else Color(0.95, 0.22, 0.22, 1.0)
	if telegraph_badge != null:
		telegraph_badge.color = tele_color
		telegraph_badge.visible = not _use_frame_anim
	if sprite != null:
		sprite.modulate = Color.WHITE.lerp(tele_color, 0.4)


## Mengaktifkan hitbox serangan Ko-Oni sesuai kode warna telegraf.
func _enter_attack() -> void:
	_state = EnemyState.ATTACK
	_state_timer = attack_duration
	if telegraph_badge != null:
		telegraph_badge.visible = false
	if sprite != null:
		sprite.modulate = Color.WHITE
	if slash_sprite != null and not _use_frame_anim:
		var s_tint: Color = Color(1.0, 0.88, 0.35, 1.0) if _next_is_gold else Color(0.95, 0.3, 0.25, 1.0)
		VfxSpawner.animate_slash_sweep(self, slash_sprite, _base_slash_scale, -0.5, 0.45, s_tint, attack_duration + 0.08)
	_squash_scale = Vector2(1.26, 0.8)
	VfxSpawner.spawn_dust_puff(self, global_position + Vector2(-float(_facing_dir) * 10.0, 32.0), 5, 110.0)

	var a_type: DamageInfo.AttackType = DamageInfo.AttackType.GOLD if _next_is_gold else DamageInfo.AttackType.RED
	var info: DamageInfo = DamageInfo.create(
		attack_damage,
		a_type,
		self,
		Vector2(float(_facing_dir) * 240.0, -180.0),
		_next_is_gold,
		not _next_is_gold,
		0.0,
		0.06,
		false,
		&"blade",
		1.0
	)
	if attack_hitbox != null:
		attack_hitbox.activate(info)
	velocity.x = float(_facing_dir) * 140.0
	_next_is_gold = not _next_is_gold


## Menutup jendela serangan dan memulai cooldown serangan berikutnya.
func _exit_attack() -> void:
	if attack_hitbox != null:
		attack_hitbox.deactivate()
	if slash_sprite != null:
		slash_sprite.visible = false
	_cooldown_timer = attack_cooldown
	_state = EnemyState.CHASE


## Menerima serangan Player, menampilkan angka damage, stagger atau mati.
func _on_damage_received(damage_info: DamageInfo) -> void:
	if _state == EnemyState.DEAD:
		return
	current_hp = maxi(0, current_hp - damage_info.amount)
	_refresh_overhead_hp_bar()
	velocity = damage_info.knockback * 0.7
	_squash_scale = Vector2(0.76, 1.24)
	EventBus.damage_number_requested.emit(global_position + Vector2(0.0, -48.0), damage_info.amount, Color(1.0, 0.92, 0.85, 1.0))

	if current_hp <= 0:
		_die()
		return

	if damage_info.stagger_duration > 0.0:
		apply_stagger(damage_info.stagger_duration)
	elif sprite != null:
		sprite.modulate = Color(1.0, 0.45, 0.45, 1.0)
		await get_tree().create_timer(0.1).timeout
		if is_instance_valid(self) and _state != EnemyState.DEAD and sprite != null:
			sprite.modulate = Color.WHITE


## Memasuki state stagger ketika serangan emasnya di-parry atau terkena serangan berat.
func _on_attack_parried(_hurtbox: HurtboxComponent, _info: DamageInfo) -> void:
	apply_stagger(1.1)


## Menghentikan serangan aktif dan memberi kondisi stagger sementara.
func apply_stagger(duration: float) -> void:
	if _state == EnemyState.DEAD or duration <= 0.0:
		return
	if attack_hitbox != null:
		attack_hitbox.deactivate()
	if telegraph_badge != null:
		telegraph_badge.visible = false
	if slash_sprite != null:
		slash_sprite.visible = false
	_state = EnemyState.STAGGER
	_state_timer = duration
	if sprite != null:
		sprite.modulate = Color(0.65, 0.72, 1.0, 1.0)


## Menjalankan animasi pudar singkat lalu menghapus Ko-Oni yang kalah.
func _die() -> void:
	_state = EnemyState.DEAD
	if _hp_bar_root != null:
		_hp_bar_root.visible = false
	if attack_hitbox != null:
		attack_hitbox.deactivate()
	if hurtbox != null:
		hurtbox.is_invincible = true
	if body_collision != null:
		body_collision.set_deferred("disabled", true)
	if telegraph_badge != null:
		telegraph_badge.visible = false
	if slash_sprite != null:
		slash_sprite.visible = false
	VfxSpawner.spawn_hit_burst(self, global_position, Color(0.14, 0.11, 0.12, 1.0), 16)
	VfxSpawner.spawn_hit_burst(self, global_position, Color(0.95, 0.36, 0.22, 1.0), 10)
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.35)
	tween.tween_callback(queue_free)


## Mengecek apakah Player berada di dalam radius deteksi vertikal & horizontal.
func _can_see_player() -> bool:
	if _player_ref == null:
		return false
	var diff: Vector2 = _player_ref.global_position - global_position
	return absf(diff.x) <= detect_range and absf(diff.y) <= 180.0


## Membalik hadap visual dan area serangan sesuai arah gerak.
func _apply_facing() -> void:
	if visual_root != null:
		visual_root.scale.x = float(_facing_dir)


## Memberikan animasi langkah, ancang-ancang telegraf, serangan, dan squash-stretch halus.
func _update_sprite_bob() -> void:
	if _hp_bar_root != null:
		_hp_bar_root.visible = current_hp > 0 and (current_hp < max_hp or _state in [EnemyState.CHASE, EnemyState.TELEGRAPH, EnemyState.ATTACK, EnemyState.STAGGER])
	if _use_frame_anim and _anim_sprite != null:
		var dt_f: float = get_physics_process_delta_time()
		_squash_scale = _squash_scale.lerp(Vector2.ONE, clampf(dt_f * 13.0, 0.0, 1.0))
		if _state == EnemyState.TELEGRAPH:
			_anim_sprite.animation = &"windup"
			_anim_sprite.pause()
			_anim_sprite.frame = 0
			var tele_col: Color = Color(1.0, 0.85, 0.25, 1.0) if _next_is_gold else Color(0.96, 0.28, 0.22, 1.0)
			_anim_sprite.modulate = Color.WHITE.lerp(tele_col, 0.35 + 0.2 * sin(_anim_time * 28.0))
		elif _state == EnemyState.ATTACK:
			_anim_sprite.animation = &"attack"
			_anim_sprite.pause()
			_anim_sprite.frame = 0
			_anim_sprite.modulate = Color.WHITE
		elif _state == EnemyState.STAGGER:
			_anim_sprite.animation = &"walk"
			_anim_sprite.pause()
			_anim_sprite.modulate = Color(0.68, 0.78, 1.0, 1.0)
		else:
			if sprite != null and sprite.modulate != Color.WHITE:
				_anim_sprite.modulate = sprite.modulate
			else:
				_anim_sprite.modulate = Color(0.95, 0.89, 0.83, 1.0)
			if _state == EnemyState.CHASE and _anim_sprite.sprite_frames.has_animation(&"run"):
				_anim_sprite.speed_scale = 1.0
				if _anim_sprite.animation != &"run" or not _anim_sprite.is_playing():
					_anim_sprite.play(&"run")
			else:
				_anim_sprite.speed_scale = 1.45 if _state == EnemyState.CHASE else 0.95
				if _anim_sprite.animation != &"walk" or not _anim_sprite.is_playing():
					_anim_sprite.play(&"walk")
		_anim_sprite.scale = Vector2(_anim_base_scale.x * _squash_scale.x, _anim_base_scale.y * _squash_scale.y)
		_anim_sprite.position.y = _body_half_h - _feet_offset_local * _anim_sprite.scale.y
		return
	if sprite == null:
		return
	var dt: float = get_physics_process_delta_time()
	_squash_scale = _squash_scale.lerp(Vector2.ONE, clampf(dt * 12.0, 0.0, 1.0))
	var target_rot: float = 0.0
	var target_y: float = -3.0
	if _state == EnemyState.TELEGRAPH:
		_squash_scale = _squash_scale.lerp(Vector2(1.18, 0.84), clampf(dt * 10.0, 0.0, 1.0))
		target_rot = -0.18 + sin(_anim_time * 38.0) * 0.04
		target_y = 4.0
	elif _state == EnemyState.ATTACK:
		target_rot = 0.24
		target_y = -2.0
	elif _state == EnemyState.STAGGER:
		target_rot = -0.22 + sin(_anim_time * 14.0) * 0.08
		target_y = 2.0
	elif _state in [EnemyState.PATROL, EnemyState.CHASE]:
		var spd: float = 13.0 if _state == EnemyState.CHASE else 8.5
		var s: float = sin(_anim_time * spd)
		target_y = -3.0 - absf(s) * 6.0
		target_rot = (0.12 if _state == EnemyState.CHASE else 0.05) + s * 0.07
		var step_sq: float = 1.0 + absf(s) * 0.06
		sprite.scale = Vector2(_base_sprite_scale.x * _squash_scale.x * (2.0 - step_sq), _base_sprite_scale.y * _squash_scale.y * step_sq)
		sprite.position.y = lerpf(sprite.position.y, target_y, clampf(dt * 16.0, 0.0, 1.0))
		sprite.rotation = lerpf(sprite.rotation, target_rot, clampf(dt * 14.0, 0.0, 1.0))
		return
	sprite.scale = Vector2(_base_sprite_scale.x * _squash_scale.x, _base_sprite_scale.y * _squash_scale.y)
	sprite.position.y = lerpf(sprite.position.y, target_y, clampf(dt * 16.0, 0.0, 1.0))
	sprite.rotation = lerpf(sprite.rotation, target_rot, clampf(dt * 14.0, 0.0, 1.0))
